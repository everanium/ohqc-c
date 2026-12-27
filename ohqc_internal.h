/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#ifndef OHQC_INTERNAL_H
#define OHQC_INTERNAL_H

#include "ohqc.h"
#include <string.h>

#ifndef __has_attribute
#define __has_attribute(x) 0
#endif

#ifndef __has_feature
#define __has_feature(x) 0
#endif

#if __has_feature(memory_sanitizer)
#include <sanitizer/msan_interface.h>
#define OHQC_MSAN_UNPOISON(p, n) __msan_unpoison((p), (n))
#else
#define OHQC_MSAN_UNPOISON(p, n) ((void)(p), (void)(n))
#endif

#if defined(_MSC_VER)
#include <intrin.h>
#ifndef InterlockedCompareExchange
#define InterlockedCompareExchange _InterlockedCompareExchange
#endif
#define OHQC_ALIGN64 __declspec(align(64))
#define OHQC_NOINLINE __declspec(noinline)
#define OHQC_ALWAYS_INLINE __forceinline
#define OHQC_NO_STACK_PROTECTOR __declspec(safebuffers)
#define OHQC_INTERNAL
#elif defined(__clang__)
#define OHQC_ALIGN64 __attribute__((aligned(64)))
#define OHQC_ALWAYS_INLINE inline __attribute__((always_inline))
#if __has_attribute(noipa)
#define OHQC_NOINLINE __attribute__((noinline, noipa))
#else
#define OHQC_NOINLINE __attribute__((noinline))
#endif
#if __has_attribute(no_stack_protector)
#define OHQC_NO_STACK_PROTECTOR __attribute__((no_stack_protector))
#else
#define OHQC_NO_STACK_PROTECTOR
#endif
#if defined(__ELF__)
#define OHQC_INTERNAL __attribute__((visibility("hidden")))
#else
#define OHQC_INTERNAL
#endif
#elif defined(__GNUC__)
#define OHQC_ALIGN64 __attribute__((aligned(64)))
#define OHQC_ALWAYS_INLINE inline __attribute__((always_inline))
#if __has_attribute(noipa) || (__GNUC__ >= 8)
#define OHQC_NOINLINE __attribute__((noinline, noipa))
#else
#define OHQC_NOINLINE __attribute__((noinline, noclone))
#endif
#if __has_attribute(no_stack_protector)
#define OHQC_NO_STACK_PROTECTOR __attribute__((no_stack_protector))
#elif __GNUC__ >= 11
#define OHQC_NO_STACK_PROTECTOR __attribute__((no_stack_protector))
#else
#define OHQC_NO_STACK_PROTECTOR
#endif
#if defined(__ELF__)
#define OHQC_INTERNAL __attribute__((visibility("hidden")))
#else
#define OHQC_INTERNAL
#endif
#else
#define OHQC_ALIGN64
#define OHQC_NOINLINE
#define OHQC_ALWAYS_INLINE inline
#define OHQC_NO_STACK_PROTECTOR
#define OHQC_INTERNAL
#endif

/* Prevents interprocedural argument promotion of const pointer parameters. */
#if defined(__GNUC__) || defined(__clang__)
#define OHQC_OPAQUE_PTR(p) __asm__ __volatile__("" : : "r"(p) : "memory")
#else
#define OHQC_OPAQUE_PTR(p) ((void)(p))
#endif

/* Compiler memory barrier to prevent dead-store elimination and reordering. */
static inline void ohqc_compiler_barrier(void) {
#if defined(__GNUC__) || defined(__clang__)
    __asm__ __volatile__("" : : : "memory");
#elif defined(_MSC_VER)
    _ReadWriteBarrier();
#endif
}

/* DSE-resistant buffer zeroization. */
static inline void ohqc_secure_wipe(void *ptr, size_t len) {
    if (ptr == NULL || len == 0U) {
        return;
    }
#if defined(__GNUC__) || defined(__clang__)
    memset(ptr, 0, len);
    __asm__ __volatile__("" : : "r"(ptr) : "memory");
#else
    {
        volatile uint8_t *p = (volatile uint8_t *)ptr;
        size_t i;
        for (i = 0U; i < len; i++) {
            p[i] = 0U;
        }
    }
#if defined(_MSC_VER)
    _ReadWriteBarrier();
#endif
#endif
}

/* Constant-time byte copy preventing lazy-PLT memcpy calls and wide SIMD register loads. */
static OHQC_ALWAYS_INLINE void ohqc_copy_bytes_ct(uint8_t *dst, const uint8_t *src, size_t len) {
    uint32_t v = 0U;
    size_t i;
    for (i = 0U; i < len; i++) {
        v = (uint32_t)src[i];
#if defined(__GNUC__) || defined(__clang__)
        __asm__ __volatile__("" : "+r"(v));
#else
        {
            volatile uint32_t czero = 0U;
            v ^= czero;
        }
#endif
        dst[i] = (uint8_t)v;
    }
    v = 0U;
#if defined(__GNUC__) || defined(__clang__)
    __asm__ __volatile__("" : "+r"(v));
#else
    {
        volatile uint32_t csink = v;
        (void)csink;
    }
#endif
}

/* =========================================================================
 * Endianness & Constant-Time Bit Helpers
 * ========================================================================= */

#ifndef OHQC_IS_LITTLE_ENDIAN
#if defined(__BYTE_ORDER__) && defined(__ORDER_BIG_ENDIAN__) && (__BYTE_ORDER__ == __ORDER_BIG_ENDIAN__)
#define OHQC_IS_LITTLE_ENDIAN 0
#elif defined(__BYTE_ORDER__) && defined(__ORDER_LITTLE_ENDIAN__) && (__BYTE_ORDER__ == __ORDER_LITTLE_ENDIAN__)
#define OHQC_IS_LITTLE_ENDIAN 1
#elif defined(__s390__) || defined(__s390x__) || defined(__MIPSEB__) || defined(__ARMEB__)
#define OHQC_IS_LITTLE_ENDIAN 0
#elif defined(__x86_64__) || defined(_M_X64) || defined(__i386__) || defined(_M_IX86) || \
      defined(__aarch64__) || defined(_M_ARM64) || defined(__ARMEL__) || defined(__MIPSEL__) || defined(__riscv)
#define OHQC_IS_LITTLE_ENDIAN 1
#else
#define OHQC_IS_LITTLE_ENDIAN 0
#endif
#endif

static inline uint32_t ohqc_load_le32(const uint8_t *p) {
#if OHQC_IS_LITTLE_ENDIAN
    uint32_t v;
#if defined(__GNUC__) || defined(__clang__)
    __builtin_memcpy(&v, p, sizeof(v));
#else
    memcpy(&v, p, sizeof(v));
#endif
    return v;
#else
    return ((uint32_t)p[0]) |
           ((uint32_t)p[1] << 8U) |
           ((uint32_t)p[2] << 16U) |
           ((uint32_t)p[3] << 24U);
#endif
}

static inline void ohqc_store_le32(uint8_t *p, uint32_t v) {
#if OHQC_IS_LITTLE_ENDIAN
#if defined(__GNUC__) || defined(__clang__)
    __builtin_memcpy(p, &v, sizeof(v));
#else
    memcpy(p, &v, sizeof(v));
#endif
#else
    p[0] = (uint8_t)(v);
    p[1] = (uint8_t)(v >> 8U);
    p[2] = (uint8_t)(v >> 16U);
    p[3] = (uint8_t)(v >> 24U);
#endif
}

static inline uint64_t ohqc_load_le64(const uint8_t *p) {
#if OHQC_IS_LITTLE_ENDIAN
    uint64_t v;
#if defined(__GNUC__) || defined(__clang__)
    __builtin_memcpy(&v, p, sizeof(v));
#else
    memcpy(&v, p, sizeof(v));
#endif
    return v;
#else
    return ((uint64_t)p[0]) |
           ((uint64_t)p[1] << 8U) |
           ((uint64_t)p[2] << 16U) |
           ((uint64_t)p[3] << 24U) |
           ((uint64_t)p[4] << 32U) |
           ((uint64_t)p[5] << 40U) |
           ((uint64_t)p[6] << 48U) |
           ((uint64_t)p[7] << 56U);
#endif
}

static inline void ohqc_store_le64(uint8_t *p, uint64_t v) {
#if OHQC_IS_LITTLE_ENDIAN
#if defined(__GNUC__) || defined(__clang__)
    __builtin_memcpy(p, &v, sizeof(v));
#else
    memcpy(p, &v, sizeof(v));
#endif
#else
    p[0] = (uint8_t)(v);
    p[1] = (uint8_t)(v >> 8U);
    p[2] = (uint8_t)(v >> 16U);
    p[3] = (uint8_t)(v >> 24U);
    p[4] = (uint8_t)(v >> 32U);
    p[5] = (uint8_t)(v >> 40U);
    p[6] = (uint8_t)(v >> 48U);
    p[7] = (uint8_t)(v >> 56U);
#endif
}

static inline uint64_t ohqc_rotl64(uint64_t x, unsigned int r) {
    r &= 63U;
    if (r == 0U) {
        return x;
    }
    return (x << r) | (x >> (64U - r));
}

static inline uint64_t ohqc_rotr64(uint64_t x, unsigned int r) {
    r &= 63U;
    if (r == 0U) {
        return x;
    }
    return (x >> r) | (x << (64U - r));
}

static inline uint64_t ohqc_bitrev64(uint64_t x) {
    x = ((x & 0x5555555555555555ULL) << 1U) | ((x >> 1U) & 0x5555555555555555ULL);
    x = ((x & 0x3333333333333333ULL) << 2U) | ((x >> 2U) & 0x3333333333333333ULL);
    x = ((x & 0x0F0F0F0F0F0F0F0FULL) << 4U) | ((x >> 4U) & 0x0F0F0F0F0F0F0F0FULL);
    x = ((x & 0x00FF00FF00FF00FFULL) << 8U) | ((x >> 8U) & 0x00FF00FF00FF00FFULL);
    x = ((x & 0x0000FFFF0000FFFFULL) << 16U) | ((x >> 16U) & 0x0000FFFF0000FFFFULL);
    return (x << 32U) | (x >> 32U);
}

/* Constant-time unsigned 64-bit comparison: returns 1ULL if a < b, else 0ULL. */
static inline uint64_t ohqc_ct_lt64(uint64_t a, uint64_t b) {
    return ((~a & b) | ((~(a ^ b)) & (a - b))) >> 63U;
}

#define OHQC_BF_INVALID UINT32_C(0x80000000)

/* Opaque 32-bit value barrier preventing branch/select lowering on constant-time arithmetic. */
static inline uint32_t ohqc_ct_barrier_u32(uint32_t x) {
#if defined(__GNUC__) || defined(__clang__)
    __asm__ __volatile__("" : "+r"(x));
#else
    {
        volatile uint32_t czero = 0U;
        x ^= czero;
    }
#endif
    return x;
}

/* Pure-unsigned 64-bit all-ones/all-zeros mask barrier (m32 derived via (uint32_t)m64). */
static inline uint64_t ohqc_ct_mask_u64(uint32_t bit) {
    uint64_t m = 0ULL - (uint64_t)(bit & 1U);
#if defined(__GNUC__) || defined(__clang__)
    __asm__ __volatile__("" : "+r"(m));
#else
    {
        volatile uint64_t czero = 0ULL;
        m ^= czero;
    }
#endif
    return m;
}

static inline uint32_t ohqc_ct_eq_u32(uint32_t a, uint32_t b) {
    uint32_t diff = a ^ b;
    uint32_t neg_d = ohqc_ct_barrier_u32(0U - diff);
    return 1U ^ ((diff | neg_d) >> 31U);
}

/* Constant-time 1D Origami reflection: (x < tau) ? (tau - 1 - x) : x. */
static inline uint64_t ohqc_fold1d(uint64_t x, uint64_t tau) {
    uint64_t mask = 0ULL - ohqc_ct_lt64(x, tau);
    uint64_t folded = tau - 1ULL - x;
    return x ^ (mask & (x ^ folded));
}

/* Constant-time byte array equality check (returns 1U if equal, 0U otherwise). */
static inline uint32_t ohqc_ct_eq(const uint8_t *a, const uint8_t *b, size_t len) {
    uint64_t diff = 0ULL;
    size_t i = 0U;
    for (; i + 8U <= len; i += 8U) {
        diff |= ohqc_load_le64(&a[i]) ^ ohqc_load_le64(&b[i]);
    }
    for (; i < len; i++) {
        diff |= (uint64_t)(a[i] ^ b[i]);
    }
    return (uint32_t)(1ULL & (~(diff | (0ULL - diff)) >> 63U));
}

/* =========================================================================
 * Internal Constants (constants.c)
 * ========================================================================= */

extern OHQC_ALIGN64 const uint64_t ohqc_round_const[128] OHQC_INTERNAL;
extern OHQC_ALIGN64 const uint64_t ohqc_tstep_const[128] OHQC_INTERNAL;
extern OHQC_ALIGN64 const uint64_t ohqc_tau_1d[128] OHQC_INTERNAL;
extern OHQC_ALIGN64 const uint64_t ohqc_tau_pair[16] OHQC_INTERNAL;
extern OHQC_ALIGN64 const uint64_t ohqc_aont_tau[4] OHQC_INTERNAL;
extern OHQC_ALIGN64 const uint8_t ohqc_rs_gen15[31] OHQC_INTERNAL;
extern OHQC_ALIGN64 const uint8_t ohqc_rs_gen16[33] OHQC_INTERNAL;
extern OHQC_ALIGN64 const uint8_t ohqc_rs_gen29[59] OHQC_INTERNAL;
extern OHQC_ALIGN64 const uint64_t ohqc_keccak_rc[24] OHQC_INTERNAL;

/* =========================================================================
 * CPU Detection (cpu.c, cpu_amd64.c, cpu_arm64.c, cpu_other.c)
 * ========================================================================= */

OHQC_INTERNAL ohqc_tier_t ohqc_detect_hardware_tier(void);
OHQC_INTERNAL bool ohqc_check_tier_supported(ohqc_tier_t tier);
OHQC_INTERNAL bool ohqc_cpu_has_pclmul(void);
OHQC_INTERNAL bool ohqc_cpu_has_avx2(void);
OHQC_INTERNAL bool ohqc_cpu_has_avx512(void);
OHQC_INTERNAL bool ohqc_cpu_has_arm64_pmull(void);

#if defined(_MSC_VER)
extern volatile long ohqc_g_active_tier;
#elif defined(__GNUC__) || defined(__clang__)
extern int ohqc_g_active_tier OHQC_INTERNAL;
#else
extern volatile int ohqc_g_active_tier;
#endif

static inline ohqc_tier_t ohqc_active_tier(void) {
#if defined(_MSC_VER)
    long v = InterlockedCompareExchange((volatile long *)&ohqc_g_active_tier, 0, 0);
    return (v == 0) ? ohqc_tier_code() : (ohqc_tier_t)v;
#elif defined(__GNUC__) || defined(__clang__)
    int v = __atomic_load_n(&ohqc_g_active_tier, __ATOMIC_ACQUIRE);
    return (v == 0) ? ohqc_tier_code() : (ohqc_tier_t)v;
#else
    return ohqc_tier_code();
#endif
}

/* =========================================================================
 * Scratch Register Scrubbing Helper
 * ========================================================================= */

static inline void ohqc_clobber_scratch_regs(void) {
#if (defined(__GNUC__) || defined(__clang__)) && (defined(__x86_64__) || defined(_M_X64))
#if !defined(OHQC_FORCE_PORTABLE) && !defined(OHQC_PUREC_ONLY)
    if (ohqc_tier_supported(OHQC_TIER_AVX512)) {
        __asm__ __volatile__(
            "vpxor %%xmm0, %%xmm0, %%xmm0\n\t"
            "vpxor %%xmm1, %%xmm1, %%xmm1\n\t"
            "vpxor %%xmm2, %%xmm2, %%xmm2\n\t"
            "vpxor %%xmm3, %%xmm3, %%xmm3\n\t"
            "vpxor %%xmm4, %%xmm4, %%xmm4\n\t"
            "vpxor %%xmm5, %%xmm5, %%xmm5\n\t"
#if !defined(_WIN32) && !defined(__CYGWIN__)
            "vpxor %%xmm6, %%xmm6, %%xmm6\n\t"
            "vpxor %%xmm7, %%xmm7, %%xmm7\n\t"
            "vpxor %%xmm8, %%xmm8, %%xmm8\n\t"
            "vpxor %%xmm9, %%xmm9, %%xmm9\n\t"
            "vpxor %%xmm10, %%xmm10, %%xmm10\n\t"
            "vpxor %%xmm11, %%xmm11, %%xmm11\n\t"
            "vpxor %%xmm12, %%xmm12, %%xmm12\n\t"
            "vpxor %%xmm13, %%xmm13, %%xmm13\n\t"
            "vpxor %%xmm14, %%xmm14, %%xmm14\n\t"
            "vpxor %%xmm15, %%xmm15, %%xmm15\n\t"
#endif
            "vpxord %%zmm16, %%zmm16, %%zmm16\n\t"
            "vpxord %%zmm17, %%zmm17, %%zmm17\n\t"
            "vpxord %%zmm18, %%zmm18, %%zmm18\n\t"
            "vpxord %%zmm19, %%zmm19, %%zmm19\n\t"
            "vpxord %%zmm20, %%zmm20, %%zmm20\n\t"
            "vpxord %%zmm21, %%zmm21, %%zmm21\n\t"
            "vpxord %%zmm22, %%zmm22, %%zmm22\n\t"
            "vpxord %%zmm23, %%zmm23, %%zmm23\n\t"
            "vpxord %%zmm24, %%zmm24, %%zmm24\n\t"
            "vpxord %%zmm25, %%zmm25, %%zmm25\n\t"
            "vpxord %%zmm26, %%zmm26, %%zmm26\n\t"
            "vpxord %%zmm27, %%zmm27, %%zmm27\n\t"
            "vpxord %%zmm28, %%zmm28, %%zmm28\n\t"
            "vpxord %%zmm29, %%zmm29, %%zmm29\n\t"
            "vpxord %%zmm30, %%zmm30, %%zmm30\n\t"
            "vpxord %%zmm31, %%zmm31, %%zmm31\n\t"
            "kxorw %%k1, %%k1, %%k1\n\t"
            "kxorw %%k2, %%k2, %%k2\n\t"
            "kxorw %%k3, %%k3, %%k3\n\t"
            "kxorw %%k4, %%k4, %%k4\n\t"
            "kxorw %%k5, %%k5, %%k5\n\t"
            "kxorw %%k6, %%k6, %%k6\n\t"
            "kxorw %%k7, %%k7, %%k7\n\t"
            "vzeroupper\n\t"
#if !defined(_WIN32) && !defined(__CYGWIN__)
            "xorl %%esi, %%esi\n\t"
            "xorl %%edi, %%edi\n\t"
#endif
            "xorl %%eax, %%eax\n\t"
            "xorl %%ecx, %%ecx\n\t"
            "xorl %%edx, %%edx\n\t"
            "xorl %%r8d, %%r8d\n\t"
            "xorl %%r9d, %%r9d\n\t"
            "xorl %%r10d, %%r10d\n\t"
            "xorl %%r11d, %%r11d"
            :
            :
            : "rax", "rcx", "rdx", "r8", "r9", "r10", "r11",
              "xmm0", "xmm1", "xmm2", "xmm3", "xmm4", "xmm5",
#if !defined(_WIN32) && !defined(__CYGWIN__)
              "rsi", "rdi",
              "xmm6", "xmm7", "xmm8", "xmm9", "xmm10",
              "xmm11", "xmm12", "xmm13", "xmm14", "xmm15",
#endif
              "cc", "memory");
        return;
    }
    if (ohqc_tier_supported(OHQC_TIER_AVX2)) {
        __asm__ __volatile__(
            "vpxor %%xmm0, %%xmm0, %%xmm0\n\t"
            "vpxor %%xmm1, %%xmm1, %%xmm1\n\t"
            "vpxor %%xmm2, %%xmm2, %%xmm2\n\t"
            "vpxor %%xmm3, %%xmm3, %%xmm3\n\t"
            "vpxor %%xmm4, %%xmm4, %%xmm4\n\t"
            "vpxor %%xmm5, %%xmm5, %%xmm5\n\t"
#if !defined(_WIN32) && !defined(__CYGWIN__)
            "vpxor %%xmm6, %%xmm6, %%xmm6\n\t"
            "vpxor %%xmm7, %%xmm7, %%xmm7\n\t"
            "vpxor %%xmm8, %%xmm8, %%xmm8\n\t"
            "vpxor %%xmm9, %%xmm9, %%xmm9\n\t"
            "vpxor %%xmm10, %%xmm10, %%xmm10\n\t"
            "vpxor %%xmm11, %%xmm11, %%xmm11\n\t"
            "vpxor %%xmm12, %%xmm12, %%xmm12\n\t"
            "vpxor %%xmm13, %%xmm13, %%xmm13\n\t"
            "vpxor %%xmm14, %%xmm14, %%xmm14\n\t"
            "vpxor %%xmm15, %%xmm15, %%xmm15\n\t"
#endif
            "vzeroupper\n\t"
#if !defined(_WIN32) && !defined(__CYGWIN__)
            "xorl %%esi, %%esi\n\t"
            "xorl %%edi, %%edi\n\t"
#endif
            "xorl %%eax, %%eax\n\t"
            "xorl %%ecx, %%ecx\n\t"
            "xorl %%edx, %%edx\n\t"
            "xorl %%r8d, %%r8d\n\t"
            "xorl %%r9d, %%r9d\n\t"
            "xorl %%r10d, %%r10d\n\t"
            "xorl %%r11d, %%r11d"
            :
            :
            : "rax", "rcx", "rdx", "r8", "r9", "r10", "r11",
              "xmm0", "xmm1", "xmm2", "xmm3", "xmm4", "xmm5",
#if !defined(_WIN32) && !defined(__CYGWIN__)
              "rsi", "rdi",
              "xmm6", "xmm7", "xmm8", "xmm9", "xmm10",
              "xmm11", "xmm12", "xmm13", "xmm14", "xmm15",
#endif
              "cc", "memory");
        return;
    }
#endif
    __asm__ __volatile__(
        "pxor %%xmm0, %%xmm0\n\t"
        "pxor %%xmm1, %%xmm1\n\t"
        "pxor %%xmm2, %%xmm2\n\t"
        "pxor %%xmm3, %%xmm3\n\t"
        "pxor %%xmm4, %%xmm4\n\t"
        "pxor %%xmm5, %%xmm5\n\t"
#if !defined(_WIN32) && !defined(__CYGWIN__)
        "pxor %%xmm6, %%xmm6\n\t"
        "pxor %%xmm7, %%xmm7\n\t"
        "pxor %%xmm8, %%xmm8\n\t"
        "pxor %%xmm9, %%xmm9\n\t"
        "pxor %%xmm10, %%xmm10\n\t"
        "pxor %%xmm11, %%xmm11\n\t"
        "pxor %%xmm12, %%xmm12\n\t"
        "pxor %%xmm13, %%xmm13\n\t"
        "pxor %%xmm14, %%xmm14\n\t"
        "pxor %%xmm15, %%xmm15\n\t"
#endif
#if !defined(_WIN32) && !defined(__CYGWIN__)
        "xorl %%esi, %%esi\n\t"
        "xorl %%edi, %%edi\n\t"
#endif
        "xorl %%eax, %%eax\n\t"
        "xorl %%ecx, %%ecx\n\t"
        "xorl %%edx, %%edx\n\t"
        "xorl %%r8d, %%r8d\n\t"
        "xorl %%r9d, %%r9d\n\t"
        "xorl %%r10d, %%r10d\n\t"
        "xorl %%r11d, %%r11d"
        :
        :
        : "rax", "rcx", "rdx", "r8", "r9", "r10", "r11",
          "xmm0", "xmm1", "xmm2", "xmm3", "xmm4", "xmm5",
#if !defined(_WIN32) && !defined(__CYGWIN__)
          "rsi", "rdi",
          "xmm6", "xmm7", "xmm8", "xmm9", "xmm10",
          "xmm11", "xmm12", "xmm13", "xmm14", "xmm15",
#endif
          "cc", "memory");
#elif (defined(__GNUC__) || defined(__clang__)) && (defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64))
    __asm__ __volatile__(
        "eor v0.16b, v0.16b, v0.16b\n\t"
        "eor v1.16b, v1.16b, v1.16b\n\t"
        "eor v2.16b, v2.16b, v2.16b\n\t"
        "eor v3.16b, v3.16b, v3.16b\n\t"
        "eor v4.16b, v4.16b, v4.16b\n\t"
        "eor v5.16b, v5.16b, v5.16b\n\t"
        "eor v6.16b, v6.16b, v6.16b\n\t"
        "eor v7.16b, v7.16b, v7.16b\n\t"
        "ins v8.d[1], xzr\n\t"
        "ins v9.d[1], xzr\n\t"
        "ins v10.d[1], xzr\n\t"
        "ins v11.d[1], xzr\n\t"
        "ins v12.d[1], xzr\n\t"
        "ins v13.d[1], xzr\n\t"
        "ins v14.d[1], xzr\n\t"
        "ins v15.d[1], xzr\n\t"
        "eor v16.16b, v16.16b, v16.16b\n\t"
        "eor v17.16b, v17.16b, v17.16b\n\t"
        "eor v18.16b, v18.16b, v18.16b\n\t"
        "eor v19.16b, v19.16b, v19.16b\n\t"
        "eor v20.16b, v20.16b, v20.16b\n\t"
        "eor v21.16b, v21.16b, v21.16b\n\t"
        "eor v22.16b, v22.16b, v22.16b\n\t"
        "eor v23.16b, v23.16b, v23.16b\n\t"
        "eor v24.16b, v24.16b, v24.16b\n\t"
        "eor v25.16b, v25.16b, v25.16b\n\t"
        "eor v26.16b, v26.16b, v26.16b\n\t"
        "eor v27.16b, v27.16b, v27.16b\n\t"
        "eor v28.16b, v28.16b, v28.16b\n\t"
        "eor v29.16b, v29.16b, v29.16b\n\t"
        "eor v30.16b, v30.16b, v30.16b\n\t"
        "eor v31.16b, v31.16b, v31.16b\n\t"
        "mov x0, xzr\n\t"
        "mov x1, xzr\n\t"
        "mov x2, xzr\n\t"
        "mov x3, xzr\n\t"
        "mov x4, xzr\n\t"
        "mov x5, xzr\n\t"
        "mov x6, xzr\n\t"
        "mov x7, xzr\n\t"
        "mov x8, xzr\n\t"
        "mov x9, xzr\n\t"
        "mov x10, xzr\n\t"
        "mov x11, xzr\n\t"
        "mov x12, xzr\n\t"
        "mov x13, xzr\n\t"
        "mov x14, xzr\n\t"
        "mov x15, xzr\n\t"
        "mov x16, xzr\n\t"
        "mov x17, xzr"
#if !defined(__APPLE__) && !defined(_WIN32) && !defined(__ANDROID__) && !defined(__Fuchsia__)
        "\n\tmov x18, xzr"
#endif
        :
        :
        : "x0", "x1", "x2", "x3", "x4", "x5", "x6", "x7", "x8",
          "x9", "x10", "x11", "x12", "x13", "x14", "x15", "x16", "x17",
#if !defined(__APPLE__) && !defined(_WIN32) && !defined(__ANDROID__) && !defined(__Fuchsia__)
          "x18",
#endif
          "v0", "v1", "v2", "v3", "v4", "v5", "v6", "v7",
          "v16", "v17", "v18", "v19", "v20", "v21", "v22", "v23",
          "v24", "v25", "v26", "v27", "v28", "v29", "v30", "v31",
          "memory");
#else
    ohqc_compiler_barrier();
#endif
}

/* =========================================================================
 * Incremental SHAKE256 Sponge (ohqc_purec.c)
 * ========================================================================= */

#define OHQC_SHAKE256_RATE 136U

typedef struct {
    uint64_t state[25];
    uint8_t buf[OHQC_SHAKE256_RATE];
    size_t pos;
    int finalized;
} ohqc_shake256_ctx_t;

OHQC_INTERNAL void ohqc_shake256_init(ohqc_shake256_ctx_t *ctx);
OHQC_INTERNAL void ohqc_shake256_absorb(ohqc_shake256_ctx_t *ctx, const uint8_t *in, size_t in_len);
OHQC_INTERNAL void ohqc_shake256_finalize(ohqc_shake256_ctx_t *ctx);
OHQC_INTERNAL void ohqc_shake256_squeeze(ohqc_shake256_ctx_t *ctx, uint8_t *out, size_t out_len);
OHQC_INTERNAL void ohqc_shake256_zeroize(ohqc_shake256_ctx_t *ctx);
OHQC_INTERNAL void ohqc_shake256(uint8_t *out, size_t out_len, const uint8_t *in, size_t in_len);

/* =========================================================================
 * Cyclic Reduction mod (X^n - 1) Helper
 * ========================================================================= */

static inline void ohqc_poly_reduce_cyclic(
    uint64_t *out, const uint64_t *prod, size_t prod_words, size_t w_count, size_t n_bits) {
    size_t v_words = w_count - 1U;
    unsigned int r = (unsigned int)(n_bits & 63U);
    uint64_t top_mask = (r == 0U) ? 0xFFFFFFFFFFFFFFFFULL : ((1ULL << r) - 1ULL);
    size_t i;

    for (i = 0U; i < w_count; i++) {
        uint64_t lo = (i < prod_words) ? prod[i] : 0ULL;
        uint64_t hi0 = (i + v_words < prod_words) ? prod[i + v_words] : 0ULL;
        uint64_t hi1 = (i + v_words + 1U < prod_words) ? prod[i + v_words + 1U] : 0ULL;
        uint64_t folded = (r == 0U) ? hi0 : ((hi0 >> r) | (hi1 << (64U - r)));
        out[i] = lo ^ folded;
    }
    out[w_count - 1U] &= top_mask;
}

/* =========================================================================
 * Portable Reference Implementations (ohqc_purec.c)
 * ========================================================================= */

OHQC_INTERNAL void ohqc_origami_permute512_purec(uint64_t state[8]);
OHQC_INTERNAL void ohqc_origami_absorb_blocks_purec(
    uint64_t state[8], const uint8_t *blocks, size_t n_blocks);
OHQC_INTERNAL void ohqc_origami_counter_xor_purec(
    const uint64_t base_state[8], uint8_t *dst, uint64_t start_ctr, size_t n_blocks);
OHQC_INTERNAL void ohqc_scatter_coalesce_compact_ct(
    uint64_t *bf_mask, uint32_t *bf_tag, uint32_t *dist,
    const uint32_t *w_idx, const uint64_t *bit_masks,
    size_t omega, size_t net_n);
OHQC_INTERNAL void ohqc_wipe_scatter_spill_stack_noinline(void);
static OHQC_ALWAYS_INLINE void ohqc_wipe_scatter_spill_stack(void) {
    ohqc_clobber_scratch_regs();
    ohqc_wipe_scatter_spill_stack_noinline();
    ohqc_compiler_barrier();
}
OHQC_INTERNAL void ohqc_scatter_support_purec(
    uint64_t *words_out, size_t w_start, size_t w_count,
    const uint32_t *w_idx, const uint64_t *bit_masks, size_t omega);
OHQC_INTERNAL void ohqc_origami_acc_eval(
    uint64_t tag_out[8],
    const uint8_t *u_bytes, size_t u_len,
    const uint8_t *v_bytes, size_t v_len,
    const uint64_t rho_orig[8]);
OHQC_INTERNAL void ohqc_poly_mul_mod_purec(
    uint64_t *out, const uint64_t *a, const uint64_t *b, size_t w_count, size_t n_bits);
OHQC_INTERNAL void ohqc_batcher_sort_u32_ct(uint32_t *a, size_t len);
OHQC_INTERNAL void ohqc_fht128_decode_purec(
    uint8_t *rx_out, uint16_t *margins_out, const uint64_t *v_words, size_t n1, size_t m_dup);
OHQC_INTERNAL void ohqc_rs_encode_purec(
    uint8_t *cw_out, const uint8_t *msg, size_t n1, size_t k, size_t delta, const uint8_t *gen_poly);
OHQC_INTERNAL uint32_t ohqc_rs_decode_ct_purec(
    uint8_t *msg_out, const uint8_t *rx, size_t n1, size_t k, size_t delta);
OHQC_INTERNAL uint32_t ohqc_gmd_rs_decode_ct_purec(
    uint8_t *mp_out, const uint8_t *rx, const uint16_t *margins,
    const uint64_t *w_words, size_t n1, size_t k, size_t delta,
    size_t m_dup, const uint8_t *gen_poly);
OHQC_INTERNAL void ohqc_keccak_f1600_purec(uint64_t state[25]);

/* =========================================================================
 * Architecture Dispatch Entrypoints (ohqc_amd64.c, ohqc_arm64.c, ohqc_other.c)
 * ========================================================================= */

OHQC_INTERNAL void ohqc_dispatch_origami_permute512(uint64_t state[8]);
OHQC_INTERNAL void ohqc_dispatch_origami_absorb_blocks(
    uint64_t state[8], const uint8_t *blocks, size_t n_blocks);
OHQC_INTERNAL void ohqc_dispatch_origami_counter_xor(
    const uint64_t base_state[8], uint8_t *dst, uint64_t start_ctr, size_t n_blocks);
OHQC_INTERNAL void ohqc_dispatch_scatter_support(
    uint64_t *words_out, size_t w_count,
    const uint32_t *w_idx, const uint64_t *bit_masks, size_t omega);
OHQC_INTERNAL void ohqc_dispatch_poly_mul_mod(
    uint64_t *out, const uint64_t *a, const uint64_t *b, size_t w_count, size_t n_bits);
OHQC_INTERNAL void ohqc_dispatch_fht128_decode(
    uint8_t *rx_out, uint16_t *margins_out, const uint64_t *v_words, size_t n1, size_t m_dup);
OHQC_INTERNAL void ohqc_dispatch_rs_encode(
    uint8_t *cw_out, const uint8_t *msg, size_t n1, size_t k, size_t delta, const uint8_t *gen_poly);
OHQC_INTERNAL uint32_t ohqc_dispatch_rs_decode_ct(
    uint8_t *msg_out, const uint8_t *rx, size_t n1, size_t k, size_t delta);
OHQC_INTERNAL uint32_t ohqc_dispatch_gmd_rs_decode_ct(
    uint8_t *mp_out, const uint8_t *rx, const uint16_t *margins,
    const uint64_t *w_words, size_t n1, size_t k, size_t delta,
    size_t m_dup, const uint8_t *gen_poly);
OHQC_INTERNAL void ohqc_dispatch_keccak_f1600(uint64_t state[25]);

#endif /* OHQC_INTERNAL_H */
