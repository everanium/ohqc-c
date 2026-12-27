/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 *
 * Zeroization, stack-frame, full SIMD (XMM/YMM/ZMM/NEON) + scratch GPR
 * register-hygiene, and non-vacuous selftest KAT #0 verification suite
 * for ohqc-c.
 */

#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "ohqc.h"
#include "ohqc_internal.h"

#define OHQC_RESIDUE_PAD_WORDS 256U
#define OHQC_RESIDUE_WINDOW    (32UL * 1024UL)
#define OHQC_STACK_WORDS       (OHQC_RESIDUE_WINDOW / 8UL)
#define OHQC_SIMD_WORDS        288U
#define OHQC_TOTAL_WORDS       (OHQC_STACK_WORDS + OHQC_SIMD_WORDS)
#define OHQC_RESIDUE_SENTINEL  0x5A5A5A5A5A5A5A5AULL
#define OHQC_MAX_TARGETS       2048U

#if defined(__SANITIZE_ADDRESS__) || __has_feature(address_sanitizer) || __has_feature(memory_sanitizer)
#define OHQC_SANITIZER_NO_STACK_PROBE 1
#else
#define OHQC_SANITIZER_NO_STACK_PROBE 0
#endif

static int g_zeroize_failures = 0;
static volatile uint64_t g_ohqc_sink = 0ULL;

typedef void (*ohqc_probe_cb_t)(const void *ctx);

#if defined(__clang__)
#define OHQC_NOSAN __attribute__((no_sanitize("address", "memory", "undefined")))
#elif defined(__GNUC__)
#define OHQC_NOSAN __attribute__((no_sanitize_address, no_sanitize_undefined))
#else
#define OHQC_NOSAN
#endif

/* =========================================================================
 * Full SIMD (XMM / YMM0..15 / ZMM0..31 / NEON) + Scratch GPR Capture
 * ========================================================================= */

#if (defined(__GNUC__) || defined(__clang__)) && \
    (defined(__x86_64__) || defined(_M_X64) || defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64))
#define OHQC_HAS_REG_TEST_HELPERS 1

typedef struct {
    ohqc_probe_cb_t fn;              /* offset 0 */
    const void *ctx;                 /* offset 8 */
    uint64_t saved_rsp;              /* offset 16 */
    uint32_t simd_mode;              /* offset 24: 0=XMM, 1=YMM0..15, 2=ZMM0..31 */
    uint32_t pad32;                  /* offset 28 */
    uint64_t pad64[4];               /* offset 32..63 */
    uint64_t regs[OHQC_SIMD_WORDS];  /* offset 64: [0..31]=GPRs, [32..287]=SIMD (offset 320) */
} ohqc_reg_probe_t;

typedef char check_probe_fn_off[(offsetof(ohqc_reg_probe_t, fn) == 0U) ? 1 : -1];
typedef char check_probe_ctx_off[(offsetof(ohqc_reg_probe_t, ctx) == 8U) ? 1 : -1];
typedef char check_probe_rsp_off[(offsetof(ohqc_reg_probe_t, saved_rsp) == 16U) ? 1 : -1];
typedef char check_probe_mode_off[(offsetof(ohqc_reg_probe_t, simd_mode) == 24U) ? 1 : -1];
typedef char check_probe_regs_off[(offsetof(ohqc_reg_probe_t, regs) == 64U) ? 1 : -1];

static OHQC_ALIGN64 ohqc_reg_probe_t g_reg_probe;

static uint32_t ohqc_active_simd_dump_mode(void) {
#if defined(__x86_64__) || defined(_M_X64)
    ohqc_tier_t tier = ohqc_tier_code();
    if (tier == OHQC_TIER_AVX512 && ohqc_tier_supported(OHQC_TIER_AVX512)) {
        return 2U;
    }
    if (tier == OHQC_TIER_AVX2 && ohqc_tier_supported(OHQC_TIER_AVX2)) {
        return 1U;
    }
#endif
    return 0U;
}

#if defined(__x86_64__) || defined(_M_X64)
#if !defined(_WIN32) && !defined(__CYGWIN__)
#define OHQC_X86_DUMP_BODY \
    "movq %%rax,  64(%%rbx)\n\t" \
    "movq %%rcx,  72(%%rbx)\n\t" \
    "movq %%rdx,  80(%%rbx)\n\t" \
    "movq %%rsi,  88(%%rbx)\n\t" \
    "movq %%rdi,  96(%%rbx)\n\t" \
    "movq %%r8,  104(%%rbx)\n\t" \
    "movq %%r9,  112(%%rbx)\n\t" \
    "movq %%r10, 120(%%rbx)\n\t" \
    "movq %%r11, 128(%%rbx)\n\t" \
    "cmpl $2, 24(%%rbx)\n\t" \
    "je 2f\n\t" \
    "cmpl $1, 24(%%rbx)\n\t" \
    "je 1f\n\t" \
    "movdqu %%xmm0,  320(%%rbx)\n\t" \
    "movdqu %%xmm1,  336(%%rbx)\n\t" \
    "movdqu %%xmm2,  352(%%rbx)\n\t" \
    "movdqu %%xmm3,  368(%%rbx)\n\t" \
    "movdqu %%xmm4,  384(%%rbx)\n\t" \
    "movdqu %%xmm5,  400(%%rbx)\n\t" \
    "movdqu %%xmm6,  416(%%rbx)\n\t" \
    "movdqu %%xmm7,  432(%%rbx)\n\t" \
    "movdqu %%xmm8,  448(%%rbx)\n\t" \
    "movdqu %%xmm9,  464(%%rbx)\n\t" \
    "movdqu %%xmm10, 480(%%rbx)\n\t" \
    "movdqu %%xmm11, 496(%%rbx)\n\t" \
    "movdqu %%xmm12, 512(%%rbx)\n\t" \
    "movdqu %%xmm13, 528(%%rbx)\n\t" \
    "movdqu %%xmm14, 544(%%rbx)\n\t" \
    "movdqu %%xmm15, 560(%%rbx)\n\t" \
    "jmp 3f\n\t" \
    "1:\n\t" \
    "vmovdqu %%ymm0,  320(%%rbx)\n\t" \
    "vmovdqu %%ymm1,  352(%%rbx)\n\t" \
    "vmovdqu %%ymm2,  384(%%rbx)\n\t" \
    "vmovdqu %%ymm3,  416(%%rbx)\n\t" \
    "vmovdqu %%ymm4,  448(%%rbx)\n\t" \
    "vmovdqu %%ymm5,  480(%%rbx)\n\t" \
    "vmovdqu %%ymm6,  512(%%rbx)\n\t" \
    "vmovdqu %%ymm7,  544(%%rbx)\n\t" \
    "vmovdqu %%ymm8,  576(%%rbx)\n\t" \
    "vmovdqu %%ymm9,  608(%%rbx)\n\t" \
    "vmovdqu %%ymm10, 640(%%rbx)\n\t" \
    "vmovdqu %%ymm11, 672(%%rbx)\n\t" \
    "vmovdqu %%ymm12, 704(%%rbx)\n\t" \
    "vmovdqu %%ymm13, 736(%%rbx)\n\t" \
    "vmovdqu %%ymm14, 768(%%rbx)\n\t" \
    "vmovdqu %%ymm15, 800(%%rbx)\n\t" \
    "vzeroupper\n\t" \
    "jmp 3f\n\t" \
    "2:\n\t" \
    "vmovdqu64 %%zmm0,   320(%%rbx)\n\t" \
    "vmovdqu64 %%zmm1,   384(%%rbx)\n\t" \
    "vmovdqu64 %%zmm2,   448(%%rbx)\n\t" \
    "vmovdqu64 %%zmm3,   512(%%rbx)\n\t" \
    "vmovdqu64 %%zmm4,   576(%%rbx)\n\t" \
    "vmovdqu64 %%zmm5,   640(%%rbx)\n\t" \
    "vmovdqu64 %%zmm6,   704(%%rbx)\n\t" \
    "vmovdqu64 %%zmm7,   768(%%rbx)\n\t" \
    "vmovdqu64 %%zmm8,   832(%%rbx)\n\t" \
    "vmovdqu64 %%zmm9,   896(%%rbx)\n\t" \
    "vmovdqu64 %%zmm10,  960(%%rbx)\n\t" \
    "vmovdqu64 %%zmm11, 1024(%%rbx)\n\t" \
    "vmovdqu64 %%zmm12, 1088(%%rbx)\n\t" \
    "vmovdqu64 %%zmm13, 1152(%%rbx)\n\t" \
    "vmovdqu64 %%zmm14, 1216(%%rbx)\n\t" \
    "vmovdqu64 %%zmm15, 1280(%%rbx)\n\t" \
    "vmovdqu64 %%zmm16, 1344(%%rbx)\n\t" \
    "vmovdqu64 %%zmm17, 1408(%%rbx)\n\t" \
    "vmovdqu64 %%zmm18, 1472(%%rbx)\n\t" \
    "vmovdqu64 %%zmm19, 1536(%%rbx)\n\t" \
    "vmovdqu64 %%zmm20, 1600(%%rbx)\n\t" \
    "vmovdqu64 %%zmm21, 1664(%%rbx)\n\t" \
    "vmovdqu64 %%zmm22, 1728(%%rbx)\n\t" \
    "vmovdqu64 %%zmm23, 1792(%%rbx)\n\t" \
    "vmovdqu64 %%zmm24, 1856(%%rbx)\n\t" \
    "vmovdqu64 %%zmm25, 1920(%%rbx)\n\t" \
    "vmovdqu64 %%zmm26, 1984(%%rbx)\n\t" \
    "vmovdqu64 %%zmm27, 2048(%%rbx)\n\t" \
    "vmovdqu64 %%zmm28, 2112(%%rbx)\n\t" \
    "vmovdqu64 %%zmm29, 2176(%%rbx)\n\t" \
    "vmovdqu64 %%zmm30, 2240(%%rbx)\n\t" \
    "vmovdqu64 %%zmm31, 2304(%%rbx)\n\t" \
    "vzeroupper\n\t" \
    "3:"
#else
/* Windows x64 ABI: XMM6..XMM15 low 128b and RSI/RDI are callee-saved; upper YMM/ZMM lanes and ZMM16..31 are volatile. */
#define OHQC_X86_DUMP_BODY \
    "movq %%rax,  64(%%rbx)\n\t" \
    "movq %%rcx,  72(%%rbx)\n\t" \
    "movq %%rdx,  80(%%rbx)\n\t" \
    "movq %%r8,   88(%%rbx)\n\t" \
    "movq %%r9,   96(%%rbx)\n\t" \
    "movq %%r10, 104(%%rbx)\n\t" \
    "movq %%r11, 112(%%rbx)\n\t" \
    "cmpl $2, 24(%%rbx)\n\t" \
    "je 2f\n\t" \
    "cmpl $1, 24(%%rbx)\n\t" \
    "je 1f\n\t" \
    "movdqu %%xmm0, 320(%%rbx)\n\t" \
    "movdqu %%xmm1, 336(%%rbx)\n\t" \
    "movdqu %%xmm2, 352(%%rbx)\n\t" \
    "movdqu %%xmm3, 368(%%rbx)\n\t" \
    "movdqu %%xmm4, 384(%%rbx)\n\t" \
    "movdqu %%xmm5, 400(%%rbx)\n\t" \
    "jmp 3f\n\t" \
    "1:\n\t" \
    "vmovdqu %%ymm0, 320(%%rbx)\n\t" \
    "vmovdqu %%ymm1, 352(%%rbx)\n\t" \
    "vmovdqu %%ymm2, 384(%%rbx)\n\t" \
    "vmovdqu %%ymm3, 416(%%rbx)\n\t" \
    "vmovdqu %%ymm4, 448(%%rbx)\n\t" \
    "vmovdqu %%ymm5, 480(%%rbx)\n\t" \
    "vextracti128 $1, %%ymm6,  512(%%rbx)\n\t" \
    "vextracti128 $1, %%ymm7,  528(%%rbx)\n\t" \
    "vextracti128 $1, %%ymm8,  544(%%rbx)\n\t" \
    "vextracti128 $1, %%ymm9,  560(%%rbx)\n\t" \
    "vextracti128 $1, %%ymm10, 576(%%rbx)\n\t" \
    "vextracti128 $1, %%ymm11, 592(%%rbx)\n\t" \
    "vextracti128 $1, %%ymm12, 608(%%rbx)\n\t" \
    "vextracti128 $1, %%ymm13, 624(%%rbx)\n\t" \
    "vextracti128 $1, %%ymm14, 640(%%rbx)\n\t" \
    "vextracti128 $1, %%ymm15, 656(%%rbx)\n\t" \
    "vzeroupper\n\t" \
    "jmp 3f\n\t" \
    "2:\n\t" \
    "vmovdqu64 %%zmm0,   320(%%rbx)\n\t" \
    "vmovdqu64 %%zmm1,   384(%%rbx)\n\t" \
    "vmovdqu64 %%zmm2,   448(%%rbx)\n\t" \
    "vmovdqu64 %%zmm3,   512(%%rbx)\n\t" \
    "vmovdqu64 %%zmm4,   576(%%rbx)\n\t" \
    "vmovdqu64 %%zmm5,   640(%%rbx)\n\t" \
    "vextracti32x4 $1, %%zmm6,   704(%%rbx)\n\t" \
    "vextracti64x4 $1, %%zmm6,   720(%%rbx)\n\t" \
    "vextracti32x4 $1, %%zmm7,   752(%%rbx)\n\t" \
    "vextracti64x4 $1, %%zmm7,   768(%%rbx)\n\t" \
    "vextracti32x4 $1, %%zmm8,   800(%%rbx)\n\t" \
    "vextracti64x4 $1, %%zmm8,   816(%%rbx)\n\t" \
    "vextracti32x4 $1, %%zmm9,   848(%%rbx)\n\t" \
    "vextracti64x4 $1, %%zmm9,   864(%%rbx)\n\t" \
    "vextracti32x4 $1, %%zmm10,  896(%%rbx)\n\t" \
    "vextracti64x4 $1, %%zmm10,  912(%%rbx)\n\t" \
    "vextracti32x4 $1, %%zmm11,  944(%%rbx)\n\t" \
    "vextracti64x4 $1, %%zmm11,  960(%%rbx)\n\t" \
    "vextracti32x4 $1, %%zmm12,  992(%%rbx)\n\t" \
    "vextracti64x4 $1, %%zmm12, 1008(%%rbx)\n\t" \
    "vextracti32x4 $1, %%zmm13, 1040(%%rbx)\n\t" \
    "vextracti64x4 $1, %%zmm13, 1056(%%rbx)\n\t" \
    "vextracti32x4 $1, %%zmm14, 1088(%%rbx)\n\t" \
    "vextracti64x4 $1, %%zmm14, 1104(%%rbx)\n\t" \
    "vextracti32x4 $1, %%zmm15, 1136(%%rbx)\n\t" \
    "vextracti64x4 $1, %%zmm15, 1152(%%rbx)\n\t" \
    "vmovdqu64 %%zmm16, 1344(%%rbx)\n\t" \
    "vmovdqu64 %%zmm17, 1408(%%rbx)\n\t" \
    "vmovdqu64 %%zmm18, 1472(%%rbx)\n\t" \
    "vmovdqu64 %%zmm19, 1536(%%rbx)\n\t" \
    "vmovdqu64 %%zmm20, 1600(%%rbx)\n\t" \
    "vmovdqu64 %%zmm21, 1664(%%rbx)\n\t" \
    "vmovdqu64 %%zmm22, 1728(%%rbx)\n\t" \
    "vmovdqu64 %%zmm23, 1792(%%rbx)\n\t" \
    "vmovdqu64 %%zmm24, 1856(%%rbx)\n\t" \
    "vmovdqu64 %%zmm25, 1920(%%rbx)\n\t" \
    "vmovdqu64 %%zmm26, 1984(%%rbx)\n\t" \
    "vmovdqu64 %%zmm27, 2048(%%rbx)\n\t" \
    "vmovdqu64 %%zmm28, 2112(%%rbx)\n\t" \
    "vmovdqu64 %%zmm29, 2176(%%rbx)\n\t" \
    "vmovdqu64 %%zmm30, 2240(%%rbx)\n\t" \
    "vmovdqu64 %%zmm31, 2304(%%rbx)\n\t" \
    "vzeroupper\n\t" \
    "3:"
#endif
#elif defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64)
#if !defined(__APPLE__) && !defined(_WIN32) && !defined(__ANDROID__) && !defined(__Fuchsia__)
#define OHQC_ARM64_DUMP_X18 "str x18,      [x19, #272]\n\t"
#else
#define OHQC_ARM64_DUMP_X18 ""
#endif
#define OHQC_ARM64_DUMP_BODY \
    "stp x0,  x1,  [x19, #64]\n\t" \
    "stp x2,  x3,  [x19, #80]\n\t" \
    "stp x4,  x5,  [x19, #96]\n\t" \
    "stp x6,  x7,  [x19, #112]\n\t" \
    "stp x8,  x9,  [x19, #128]\n\t" \
    "stp x10, x11, [x19, #144]\n\t" \
    "stp x12, x13, [x19, #160]\n\t" \
    "stp x14, x15, [x19, #176]\n\t" \
    "stp x16, x17, [x19, #192]\n\t" \
    OHQC_ARM64_DUMP_X18 \
    "mov x0, v8.d[1]\n\t" \
    "mov x1, v9.d[1]\n\t" \
    "stp x0, x1,   [x19, #208]\n\t" \
    "mov x0, v10.d[1]\n\t" \
    "mov x1, v11.d[1]\n\t" \
    "stp x0, x1,   [x19, #224]\n\t" \
    "mov x0, v12.d[1]\n\t" \
    "mov x1, v13.d[1]\n\t" \
    "stp x0, x1,   [x19, #240]\n\t" \
    "mov x0, v14.d[1]\n\t" \
    "mov x1, v15.d[1]\n\t" \
    "stp x0, x1,   [x19, #256]\n\t" \
    "stp q0,  q1,  [x19, #320]\n\t" \
    "stp q2,  q3,  [x19, #352]\n\t" \
    "stp q4,  q5,  [x19, #384]\n\t" \
    "stp q6,  q7,  [x19, #416]\n\t" \
    "stp q16, q17, [x19, #448]\n\t" \
    "stp q18, q19, [x19, #480]\n\t" \
    "stp q20, q21, [x19, #512]\n\t" \
    "stp q22, q23, [x19, #544]\n\t" \
    "stp q24, q25, [x19, #576]\n\t" \
    "stp q26, q27, [x19, #608]\n\t" \
    "stp q28, q29, [x19, #640]\n\t" \
    "stp q30, q31, [x19, #672]"
#endif

static OHQC_NOINLINE OHQC_NOSAN void ohqc_call_and_dump_regs(
    ohqc_probe_cb_t fn, const void *ctx, uint64_t regs[OHQC_SIMD_WORDS]) {
    memset(&g_reg_probe, 0, sizeof(g_reg_probe));
    g_reg_probe.fn = fn;
    g_reg_probe.ctx = ctx;
    g_reg_probe.saved_rsp = 0ULL;
    g_reg_probe.simd_mode = ohqc_active_simd_dump_mode();
    g_reg_probe.pad32 = 0U;
    g_reg_probe.pad64[0] = 0ULL;

    ohqc_clobber_scratch_regs();

#if OHQC_SANITIZER_NO_STACK_PROBE
    fn(ctx);
#if defined(__x86_64__) || defined(_M_X64)
    __asm__ __volatile__(
        "movq %0, %%rbx\n\t"
        OHQC_X86_DUMP_BODY
        :
        : "r"(&g_reg_probe)
        : "rbx", "cc", "memory");
#elif defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64)
    __asm__ __volatile__(
        "mov x19, %0\n\t"
        OHQC_ARM64_DUMP_BODY
        :
        : "r"(&g_reg_probe)
        : "x19", "x0", "x1", "cc", "memory");
#endif
#else
#if defined(__x86_64__) || defined(_M_X64)
#if !defined(_WIN32) && !defined(__CYGWIN__)
    __asm__ __volatile__(
        "movq %0, %%rbx\n\t"
        "movq %%rsp, 16(%%rbx)\n\t"
        "andq $-16, %%rsp\n\t"
        "movq 8(%%rbx), %%rdi\n\t"
        "call *0(%%rbx)\n\t"
        "movq 16(%%rbx), %%rsp\n\t"
        OHQC_X86_DUMP_BODY
        :
        : "r"(&g_reg_probe)
        : "rbx", "rax", "rcx", "rdx", "rsi", "rdi", "r8", "r9", "r10", "r11",
          "xmm0", "xmm1", "xmm2", "xmm3", "xmm4", "xmm5", "xmm6", "xmm7",
          "xmm8", "xmm9", "xmm10", "xmm11", "xmm12", "xmm13", "xmm14", "xmm15",
          "cc", "memory");
#else
    __asm__ __volatile__(
        "movq %0, %%rbx\n\t"
        "movq %%rsp, 16(%%rbx)\n\t"
        "andq $-16, %%rsp\n\t"
        "subq $32, %%rsp\n\t"
        "movq 8(%%rbx), %%rcx\n\t"
        "call *0(%%rbx)\n\t"
        "movq 16(%%rbx), %%rsp\n\t"
        OHQC_X86_DUMP_BODY
        :
        : "r"(&g_reg_probe)
        : "rbx", "rax", "rcx", "rdx", "r8", "r9", "r10", "r11",
          "xmm0", "xmm1", "xmm2", "xmm3", "xmm4", "xmm5",
          "cc", "memory");
#endif
#elif defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64)
    __asm__ __volatile__(
        "mov x19, %0\n\t"
        "ldr x0, [x19, #8]\n\t"
        "ldr x1, [x19, #0]\n\t"
        "blr x1\n\t"
        OHQC_ARM64_DUMP_BODY
        :
        : "r"(&g_reg_probe)
        : "x19", "x30", "x0", "x1", "x2", "x3", "x4", "x5", "x6", "x7",
          "x8", "x9", "x10", "x11", "x12", "x13", "x14", "x15", "x16", "x17",
#if !defined(__APPLE__) && !defined(_WIN32) && !defined(__ANDROID__) && !defined(__Fuchsia__)
          "x18",
#endif
          "v0", "v1", "v2", "v3", "v4", "v5", "v6", "v7",
          "v16", "v17", "v18", "v19", "v20", "v21", "v22", "v23",
          "v24", "v25", "v26", "v27", "v28", "v29", "v30", "v31",
          "cc", "memory");
#endif
#endif

    {
        size_t i;
        volatile uint8_t *vp = (volatile uint8_t *)&g_reg_probe;
        for (i = 0U; i < OHQC_SIMD_WORDS; i++) {
            regs[i] = g_reg_probe.regs[i];
        }
        OHQC_MSAN_UNPOISON(regs, OHQC_SIMD_WORDS * sizeof(uint64_t));
        for (i = 0U; i < sizeof(g_reg_probe); i++) {
            vp[i] = 0U;
        }
    }
    ohqc_compiler_barrier();
}

static OHQC_NOINLINE OHQC_NOSAN void ohqc_dirty_simd_reg_for_test(uint64_t masked) {
    uint64_t unmasked = masked ^ 0x5555555555555555ULL;
#if defined(__x86_64__) || defined(_M_X64)
    __asm__ __volatile__("movq %0, %%xmm3\n\txorq %0, %0" : "+r"(unmasked) : : "cc", "memory");
#elif defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64)
    __asm__ __volatile__("fmov d3, %0\n\tmov %0, xzr" : "+r"(unmasked) : : "memory");
#endif
}

#if !OHQC_SANITIZER_NO_STACK_PROBE
static OHQC_NOINLINE OHQC_NOSAN void ohqc_dirty_gpr_reg_for_test(uint64_t masked) {
    uint64_t unmasked = masked ^ 0x5555555555555555ULL;
#if defined(__x86_64__) || defined(_M_X64)
    __asm__ __volatile__("movq %0, %%r10\n\txorq %0, %0" : "+r"(unmasked) : : "r10", "cc", "memory");
#elif defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64)
    __asm__ __volatile__("mov x9, %0\n\tmov %0, xzr" : "+r"(unmasked) : : "x9", "memory");
#endif
}
#endif

#if defined(__x86_64__) || defined(_M_X64)
static OHQC_NOINLINE OHQC_NOSAN void ohqc_dirty_ymm_upper_for_test(uint64_t masked) {
    uint64_t unmasked = masked ^ 0x5555555555555555ULL;
    __asm__ __volatile__(
        "vmovq %0, %%xmm0\n\t"
        "xorq %0, %0\n\t"
        "vpxor %%ymm11, %%ymm11, %%ymm11\n\t"
        "vinserti128 $1, %%xmm0, %%ymm11, %%ymm11\n\t"
        "vpxor %%ymm0, %%ymm0, %%ymm0"
        : "+r"(unmasked)
        :
        : "xmm0", "cc", "memory");
}

static OHQC_NOINLINE OHQC_NOSAN void ohqc_dirty_zmm_upper_for_test(uint64_t masked) {
    uint64_t unmasked = masked ^ 0x5555555555555555ULL;
    __asm__ __volatile__(
        "vpbroadcastq %0, %%zmm27\n\t"
        "xorq %0, %0"
        : "+r"(unmasked)
        :
        : "cc", "memory");
}
#elif defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64)
static OHQC_NOINLINE OHQC_NOSAN void ohqc_dirty_neon_v11_hi_for_test(uint64_t masked) {
    uint64_t unmasked = masked ^ 0x5555555555555555ULL;
    __asm__ __volatile__(
        "ins v11.d[1], %0\n\t"
        "mov %0, xzr"
        : "+r"(unmasked)
        :
        : "memory");
}
#endif

#else
#define OHQC_HAS_REG_TEST_HELPERS 0
static OHQC_NOINLINE OHQC_NOSAN void ohqc_call_and_dump_regs(
    ohqc_probe_cb_t fn, const void *ctx, uint64_t regs[OHQC_SIMD_WORDS]) {
    memset(regs, 0, OHQC_SIMD_WORDS * sizeof(uint64_t));
    ohqc_clobber_scratch_regs();
    fn(ctx);
}
#endif

/* =========================================================================
 * 32 KiB Stack Sentinel Window & Register Residue Harness
 * ========================================================================= */

#if !OHQC_SANITIZER_NO_STACK_PROBE
#if (defined(__GNUC__) || defined(__clang__)) && defined(__x86_64__)
static void ohqc_valgrind_make_mem_defined(uintptr_t addr, size_t len) {
    volatile unsigned long vg_args[6];
    unsigned long vg_res = 0UL;
    vg_args[0] = 0x4d430002UL; /* VG_USERREQ__MAKE_MEM_DEFINED */
    vg_args[1] = (unsigned long)addr;
    vg_args[2] = (unsigned long)len;
    vg_args[3] = 0UL;
    vg_args[4] = 0UL;
    vg_args[5] = 0UL;
    __asm__ __volatile__(
        "rolq $3,  %%rdi ; rolq $13, %%rdi\n\t"
        "rolq $61, %%rdi ; rolq $51, %%rdi\n\t"
        "xchgq %%rbx, %%rbx"
        : "=d"(vg_res)
        : "a"(&vg_args[0]), "0"(0UL)
        : "cc", "memory");
    (void)vg_res;
}
#elif (defined(__GNUC__) || defined(__clang__)) && defined(__aarch64__)
static void ohqc_valgrind_make_mem_defined(uintptr_t addr, size_t len) {
    volatile uint64_t vg_args[6];
    uint64_t vg_res = 0ULL;
    vg_args[0] = 0x4d430002ULL; /* VG_USERREQ__MAKE_MEM_DEFINED */
    vg_args[1] = (uint64_t)addr;
    vg_args[2] = (uint64_t)len;
    vg_args[3] = 0ULL;
    vg_args[4] = 0ULL;
    vg_args[5] = 0ULL;
    __asm__ __volatile__(
        "mov x3, %1\n\t"
        "mov x4, %2\n\t"
        "ror x12, x12, #3  ; ror x12, x12, #13\n\t"
        "ror x12, x12, #51 ; ror x12, x12, #61\n\t"
        "orr x10, x10, x10\n\t"
        "mov %0, x3"
        : "=r"(vg_res)
        : "r"((uint64_t)0ULL), "r"(&vg_args[0])
        : "cc", "memory", "x3", "x4");
    (void)vg_res;
}
#else
static void ohqc_valgrind_make_mem_defined(uintptr_t addr, size_t len) {
    (void)addr;
    (void)len;
}
#endif

static OHQC_NOINLINE uintptr_t seed_or_read_stack_window(
    int read_mode, uint64_t out[OHQC_STACK_WORDS]) {
    volatile uint64_t window[OHQC_STACK_WORDS];
    volatile uintptr_t addr = (uintptr_t)&window[0];
    size_t i;
    if (read_mode == 0) {
        for (i = 0U; i < OHQC_STACK_WORDS; i++) {
            window[i] = OHQC_RESIDUE_SENTINEL;
        }
    } else {
        ohqc_valgrind_make_mem_defined(addr, sizeof(window));
        for (i = 0U; i < OHQC_STACK_WORDS; i++) {
            out[i] = window[i];
        }
    }
    ohqc_compiler_barrier();
    return addr;
}
#endif

static OHQC_NOINLINE OHQC_NOSAN uint64_t ohqc_residue_deep(
    ohqc_probe_cb_t fn, const void *ctx, size_t idx,
    uint64_t regs[OHQC_SIMD_WORDS]) {
    volatile uint64_t pad[OHQC_RESIDUE_PAD_WORDS];
    volatile size_t vidx = idx;
    pad[vidx % OHQC_RESIDUE_PAD_WORDS] = 1ULL;
    pad[(vidx + 7U) % OHQC_RESIDUE_PAD_WORDS] = 2ULL;
    pad[(vidx + 63U) % OHQC_RESIDUE_PAD_WORDS] = 3ULL;
    pad[(vidx + 255U) % OHQC_RESIDUE_PAD_WORDS] = 4ULL;
    ohqc_call_and_dump_regs(fn, ctx, regs);
    return pad[(vidx + 7U) % OHQC_RESIDUE_PAD_WORDS] ^
           pad[(vidx + 255U) % OHQC_RESIDUE_PAD_WORDS];
}

static OHQC_NOINLINE size_t capture_ohqc_frame_and_reg_residue(
    ohqc_probe_cb_t fn, const void *ctx, uint64_t dst[OHQC_TOTAL_WORDS]) {
    static uint64_t simd[OHQC_SIMD_WORDS];
#if !OHQC_SANITIZER_NO_STACK_PROBE
    uintptr_t a0, a1;
    size_t i, written = 0U;
#endif

    memset(simd, 0, sizeof(simd));
#if (defined(__GNUC__) || defined(__clang__)) && (defined(__x86_64__) || defined(_M_X64))
    __asm__ __volatile__(
        "xorl %%ebx, %%ebx\n\t"
        "xorl %%esi, %%esi\n\t"
        "xorl %%edi, %%edi\n\t"
        "xorl %%r12d, %%r12d\n\t"
        "xorl %%r13d, %%r13d\n\t"
        "xorl %%r14d, %%r14d\n\t"
        "xorl %%r15d, %%r15d"
        :
        :
        : "rbx", "rsi", "rdi", "r12", "r13", "r14", "r15", "cc");
#elif (defined(__GNUC__) || defined(__clang__)) && (defined(__aarch64__) || defined(__arm64__))
    __asm__ __volatile__(
        "mov x19, xzr\n\t"
        "mov x20, xzr\n\t"
        "mov x21, xzr\n\t"
        "mov x22, xzr\n\t"
        "mov x23, xzr\n\t"
        "mov x24, xzr\n\t"
        "mov x25, xzr\n\t"
        "mov x26, xzr\n\t"
        "mov x27, xzr\n\t"
        "mov x28, xzr"
        :
        :
        : "x19", "x20", "x21", "x22", "x23", "x24", "x25", "x26", "x27", "x28");
#endif
#if !OHQC_SANITIZER_NO_STACK_PROBE
    a0 = seed_or_read_stack_window(0, dst);
#endif
    ohqc_clobber_scratch_regs();
    g_ohqc_sink = ohqc_residue_deep(fn, ctx, 0U, simd);
#if !OHQC_SANITIZER_NO_STACK_PROBE
    ohqc_valgrind_make_mem_defined((uintptr_t)&simd[0], sizeof(simd));
    a1 = seed_or_read_stack_window(1, dst);

    if (a0 != a1) {
        (void)fprintf(stderr, "FAIL: stack window address mismatch (0x%llx != 0x%llx)\n",
                      (unsigned long long)a0, (unsigned long long)a1);
        g_zeroize_failures++;
    }

    memcpy(&dst[OHQC_STACK_WORDS], simd, sizeof(simd));
    ohqc_secure_wipe(simd, sizeof(simd));

    for (i = 0U; i < OHQC_STACK_WORDS; i++) {
        if (dst[i] != OHQC_RESIDUE_SENTINEL) {
            written++;
        }
    }
    return written;
#else
    memset(dst, 0, OHQC_STACK_WORDS * sizeof(uint64_t));
    memcpy(&dst[OHQC_STACK_WORDS], simd, sizeof(simd));
    ohqc_secure_wipe(simd, sizeof(simd));
    return 1U;
#endif
}

/* =========================================================================
 * Target Word Extraction & Window Scanners
 * ========================================================================= */

typedef struct {
    uint64_t words[OHQC_MAX_TARGETS];
    size_t count;
} target_list_t;

static void targets_init(target_list_t *t) {
    t->count = 0U;
}

static bool ohqc_is_high_entropy_word(uint64_t w) {
    size_t b, nz_bytes = 0U, bits = 0U;
    uint64_t v = w;
    if (w == 0ULL || w == ~0ULL || w == OHQC_RESIDUE_SENTINEL) {
        return false;
    }
    for (b = 0U; b < 8U; b++) {
        uint8_t byte_val = (uint8_t)((w >> (8U * b)) & 0xFFU);
        if (byte_val != 0x00U && byte_val != 0xFFU) {
            nz_bytes++;
        }
    }
    while (v != 0ULL) {
        v &= (v - 1ULL);
        bits++;
    }
    return (nz_bytes >= 4U) && (bits >= 8U) && (bits <= 56U);
}

static void targets_add_word(target_list_t *t, uint64_t w) {
    size_t i;
    if (!ohqc_is_high_entropy_word(w)) {
        return;
    }
    for (i = 0U; i < t->count; i++) {
        if (t->words[i] == w) {
            return;
        }
    }
    if (t->count < OHQC_MAX_TARGETS) {
        t->words[t->count++] = w;
    }
}

static void targets_add_bytes(target_list_t *t, const uint8_t *buf, size_t len) {
    size_t i;
    for (i = 0U; i + 8U <= len; i += 8U) {
        uint64_t w_le = ohqc_load_le64(&buf[i]);
        uint64_t w_native = 0ULL;
        memcpy(&w_native, &buf[i], 8U);
        targets_add_word(t, w_le);
        targets_add_word(t, w_native);
    }
}

static bool scan_for_ohqc_words(
    const uint64_t window[OHQC_TOTAL_WORDS], const target_list_t *targets,
    uint64_t *leaked_word, size_t *leaked_off) {
    size_t i, j;
    for (i = 0U; i < OHQC_TOTAL_WORDS; i++) {
        uint64_t w = window[i];
        if (w == 0ULL || (i < OHQC_STACK_WORDS && w == OHQC_RESIDUE_SENTINEL)) {
            continue;
        }
        for (j = 0U; j < targets->count; j++) {
            uint64_t t = targets->words[j];
            if (t != 0ULL && w == t) {
                *leaked_word = t;
                *leaked_off = i * 8U;
                return true;
            }
        }
    }
    return false;
}

#if !OHQC_SANITIZER_NO_STACK_PROBE
static bool scan_for_ohqc_words_in_stack(
    const uint64_t window[OHQC_TOTAL_WORDS], const target_list_t *targets,
    uint64_t *leaked_word, size_t *leaked_off) {
    size_t i, j;
    for (i = 0U; i < OHQC_STACK_WORDS; i++) {
        uint64_t w = window[i];
        if (w == 0ULL || w == OHQC_RESIDUE_SENTINEL) {
            continue;
        }
        for (j = 0U; j < targets->count; j++) {
            uint64_t t = targets->words[j];
            if (t != 0ULL && w == t) {
                *leaked_word = t;
                *leaked_off = i * 8U;
                return true;
            }
        }
    }
    return false;
}
#endif

#if OHQC_HAS_REG_TEST_HELPERS
static bool scan_for_ohqc_words_in_regs(
    const uint64_t window[OHQC_TOTAL_WORDS], const target_list_t *targets,
    uint64_t *leaked_word, size_t *leaked_off) {
    size_t i, j;
    for (i = OHQC_STACK_WORDS; i < OHQC_TOTAL_WORDS; i++) {
        uint64_t w = window[i];
        if (w == 0ULL) {
            continue;
        }
        for (j = 0U; j < targets->count; j++) {
            uint64_t t = targets->words[j];
            if (t != 0ULL && w == t) {
                *leaked_word = t;
                *leaked_off = i * 8U;
                return true;
            }
        }
    }
    return false;
}
#endif

static void assert_no_leak(
    const char *tier_name, const char *op_name, size_t written,
    const uint64_t res[OHQC_TOTAL_WORDS], const target_list_t *targets) {
    uint64_t word = 0ULL;
    size_t off = 0U;
#if !OHQC_SANITIZER_NO_STACK_PROBE
    if (written == 0U) {
        (void)fprintf(stderr, "FAIL [%s] %s: probe missed stack window\n", tier_name, op_name);
        g_zeroize_failures++;
        return;
    }
#else
    (void)written;
#endif
    if (scan_for_ohqc_words(res, targets, &word, &off)) {
        const char *where = (off < OHQC_RESIDUE_WINDOW) ? "stack" : "SIMD/GPR register";
        (void)fprintf(stderr, "FAIL [%s] %s leaked word 0x%016llx in %s at offset %u\n",
                      tier_name, op_name, (unsigned long long)word, where, (unsigned)off);
        g_zeroize_failures++;
    }
}

/* =========================================================================
 * 1. Direct ohqc_zeroize() & ohqc*_sk_zeroize() Verification
 * ========================================================================= */

static void test_zeroize_primitive(void) {
    static ohqc1_sk_t sk1;
    static ohqc3_sk_t sk3;
    static ohqc5_sk_t sk5;
    uint8_t buf[1056];
    static const size_t sizes[] = {0U, 1U, 7U, 15U, 16U, 31U, 32U, 63U, 64U, 128U, 256U, 512U, 1024U};
    size_t s_idx, i;

    ohqc_zeroize(NULL, 0U);
    ohqc_zeroize(NULL, 64U);
    ohqc1_sk_zeroize(NULL);
    ohqc3_sk_zeroize(NULL);
    ohqc5_sk_zeroize(NULL);

    memset(&sk1, 0xA5, sizeof(sk1));
    ohqc1_sk_zeroize(&sk1);
    for (i = 0U; i < sizeof(sk1); i++) {
        if (((const uint8_t *)&sk1)[i] != 0U) {
            (void)fprintf(stderr, "FAIL: ohqc1_sk_zeroize left non-zero byte at %zu\n", i);
            g_zeroize_failures++;
            break;
        }
    }

    memset(&sk3, 0x5A, sizeof(sk3));
    ohqc3_sk_zeroize(&sk3);
    for (i = 0U; i < sizeof(sk3); i++) {
        if (((const uint8_t *)&sk3)[i] != 0U) {
            (void)fprintf(stderr, "FAIL: ohqc3_sk_zeroize left non-zero byte at %zu\n", i);
            g_zeroize_failures++;
            break;
        }
    }

    memset(&sk5, 0x3C, sizeof(sk5));
    ohqc5_sk_zeroize(&sk5);
    for (i = 0U; i < sizeof(sk5); i++) {
        if (((const uint8_t *)&sk5)[i] != 0U) {
            (void)fprintf(stderr, "FAIL: ohqc5_sk_zeroize left non-zero byte at %zu\n", i);
            g_zeroize_failures++;
            break;
        }
    }

    for (s_idx = 0U; s_idx < sizeof(sizes) / sizeof(sizes[0]); s_idx++) {
        size_t n = sizes[s_idx];
        size_t off;
        for (off = 0U; off < 16U; off++) {
            memset(buf, 0xCCU, sizeof(buf));
            ohqc_zeroize(buf + off, n);
            for (i = 0U; i < off; i++) {
                if (buf[i] != 0xCCU) {
                    (void)fprintf(stderr, "FAIL: ohqc_zeroize clobbered prefix\n");
                    g_zeroize_failures++;
                    return;
                }
            }
            for (i = 0U; i < n; i++) {
                if (buf[off + i] != 0x00U) {
                    (void)fprintf(stderr, "FAIL: ohqc_zeroize left non-zero byte\n");
                    g_zeroize_failures++;
                    return;
                }
            }
            for (i = off + n; i < sizeof(buf); i++) {
                if (buf[i] != 0xCCU) {
                    (void)fprintf(stderr, "FAIL: ohqc_zeroize clobbered suffix\n");
                    g_zeroize_failures++;
                    return;
                }
            }
        }
    }
    printf("ohqc_zeroize & ohqc*_sk_zeroize ... OK\n");
}

/* =========================================================================
 * 2. Mandatory Negative Controls (Stack, XMM/NEON, Upper YMM/ZMM, Scratch GPR)
 * ========================================================================= */

#if !OHQC_SANITIZER_NO_STACK_PROBE
typedef struct {
    uint64_t secret;
    size_t idx;
} neg_stack_ctx_t;

static OHQC_NOINLINE void leaky_ohqc_frame(uint64_t secret, size_t idx) {
    volatile uint64_t frame[64];
    size_t j;
    for (j = 0U; j < 64U; j++) {
        frame[j] = secret;
    }
    g_ohqc_sink = frame[(idx + 1U) % 64U];
}

static void cb_neg_stack(const void *p) {
    const neg_stack_ctx_t *c = (const neg_stack_ctx_t *)p;
    leaky_ohqc_frame(c->secret, c->idx);
}
#endif

#if OHQC_HAS_REG_TEST_HELPERS
static OHQC_NOSAN void cb_neg_regs(const void *p) {
    const uint64_t *masked = (const uint64_t *)p;
    ohqc_dirty_simd_reg_for_test(*masked);
}

#if !OHQC_SANITIZER_NO_STACK_PROBE
static OHQC_NOSAN void cb_neg_gpr(const void *p) {
    const uint64_t *masked = (const uint64_t *)p;
    ohqc_dirty_gpr_reg_for_test(*masked);
}
#endif

#if defined(__x86_64__) || defined(_M_X64)
static OHQC_NOSAN void cb_neg_ymm_upper(const void *p) {
    const uint64_t *masked = (const uint64_t *)p;
    ohqc_dirty_ymm_upper_for_test(*masked);
}

static OHQC_NOSAN void cb_neg_zmm_upper(const void *p) {
    const uint64_t *masked = (const uint64_t *)p;
    ohqc_dirty_zmm_upper_for_test(*masked);
}
#elif defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64)
static OHQC_NOSAN void cb_neg_neon_hi(const void *p) {
    const uint64_t *masked = (const uint64_t *)p;
    ohqc_dirty_neon_v11_hi_for_test(*masked);
}
#endif
#endif

static void test_negative_controls(uint64_t res[OHQC_TOTAL_WORDS]) {
    static target_list_t targets;
    targets_init(&targets);
    res[0] = 0ULL;

#if !OHQC_SANITIZER_NO_STACK_PROBE
    {
        const uint64_t stack_canary = 0xCAFEBABE13579BDFULL;
        neg_stack_ctx_t sctx;
        uint64_t leaked = 0ULL;
        size_t off = 0U;
        size_t written;

        sctx.secret = stack_canary;
        sctx.idx = 3U;
        written = capture_ohqc_frame_and_reg_residue(cb_neg_stack, &sctx, res);
        targets_init(&targets);
        targets_add_word(&targets, stack_canary);
        if (written == 0U || !scan_for_ohqc_words_in_stack(res, &targets, &leaked, &off)) {
            (void)fprintf(stderr, "FAIL: NegativeControl_Stack did not detect intentional stack canary\n");
            g_zeroize_failures++;
        } else {
            printf("NegativeControl_Stack ... OK (caught 0x%016llx at stack offset %u)\n",
                   (unsigned long long)leaked, (unsigned)off);
        }
    }
#else
    printf("NegativeControl_Stack ... SKIPPED (sanitizer fake-stack/shadow active)\n");
#endif

#if OHQC_HAS_REG_TEST_HELPERS
    {
        const uint64_t mask = 0x5555555555555555ULL;
        const uint64_t reg_secret = 0xFEEDFACECAFEBEEFULL;
        uint64_t masked = reg_secret ^ mask;
        uint64_t leaked = 0ULL;
        size_t off = 0U;
        size_t written;

        written = capture_ohqc_frame_and_reg_residue(cb_neg_regs, &masked, res);
        targets_init(&targets);
        targets_add_word(&targets, reg_secret);
        if (written == 0U || !scan_for_ohqc_words_in_regs(res, &targets, &leaked, &off)) {
            (void)fprintf(stderr, "FAIL: NegativeControl_SIMD did not detect intentional SIMD canary\n");
            g_zeroize_failures++;
        } else {
            printf("NegativeControl_SIMD ... OK (caught 0x%016llx at reg dump offset %u)\n",
                   (unsigned long long)leaked, (unsigned)(off - OHQC_RESIDUE_WINDOW));
        }
    }

#if !OHQC_SANITIZER_NO_STACK_PROBE
    {
        const uint64_t mask = 0x5555555555555555ULL;
        const uint64_t gpr_secret = 0xD15EA5E5C0FFEE11ULL;
        uint64_t masked = gpr_secret ^ mask;
        uint64_t leaked = 0ULL;
        size_t off = 0U;
        size_t written;

        written = capture_ohqc_frame_and_reg_residue(cb_neg_gpr, &masked, res);
        targets_init(&targets);
        targets_add_word(&targets, gpr_secret);
        if (written == 0U || !scan_for_ohqc_words_in_regs(res, &targets, &leaked, &off)) {
            (void)fprintf(stderr, "FAIL: NegativeControl_GPR did not detect intentional scratch GPR canary\n");
            g_zeroize_failures++;
        } else {
            printf("NegativeControl_GPR ... OK (caught 0x%016llx at reg dump offset %u)\n",
                   (unsigned long long)leaked, (unsigned)(off - OHQC_RESIDUE_WINDOW));
        }
    }
#endif

#if defined(__x86_64__) || defined(_M_X64)
    if (ohqc_tier_supported(OHQC_TIER_AVX2) && ohqc_set_tier("avx2") == 0) {
        const uint64_t mask = 0x5555555555555555ULL;
        const uint64_t ymm_secret = 0xA11CE5EED5AFEC0DULL;
        uint64_t masked = ymm_secret ^ mask;
        uint64_t leaked = 0ULL;
        size_t off = 0U;
        size_t written = capture_ohqc_frame_and_reg_residue(cb_neg_ymm_upper, &masked, res);
        targets_init(&targets);
        targets_add_word(&targets, ymm_secret);
        if (written == 0U || !scan_for_ohqc_words_in_regs(res, &targets, &leaked, &off)) {
            (void)fprintf(stderr, "FAIL: NegativeControl_YMMUpper did not detect upper YMM11 canary\n");
            g_zeroize_failures++;
        } else {
            printf("NegativeControl_YMMUpper ... OK (caught 0x%016llx at reg dump offset %u)\n",
                   (unsigned long long)leaked, (unsigned)(off - OHQC_RESIDUE_WINDOW));
        }
    }
    if (ohqc_tier_supported(OHQC_TIER_AVX512) && ohqc_set_tier("avx512") == 0) {
        const uint64_t mask = 0x5555555555555555ULL;
        const uint64_t zmm_secret = 0x512BEEF512CAFE77ULL;
        uint64_t masked = zmm_secret ^ mask;
        uint64_t leaked = 0ULL;
        size_t off = 0U;
        size_t written = capture_ohqc_frame_and_reg_residue(cb_neg_zmm_upper, &masked, res);
        targets_init(&targets);
        targets_add_word(&targets, zmm_secret);
        if (written == 0U || !scan_for_ohqc_words_in_regs(res, &targets, &leaked, &off)) {
            (void)fprintf(stderr, "FAIL: NegativeControl_ZMM27 did not detect ZMM27 canary\n");
            g_zeroize_failures++;
        } else {
            printf("NegativeControl_ZMM27 ... OK (caught 0x%016llx at reg dump offset %u)\n",
                   (unsigned long long)leaked, (unsigned)(off - OHQC_RESIDUE_WINDOW));
        }
    }
    (void)ohqc_set_tier_code(OHQC_TIER_AUTO);
#elif defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64)
    {
        const uint64_t mask = 0x5555555555555555ULL;
        const uint64_t v11_secret = 0xA11CE5EED5AFEC0DULL;
        uint64_t masked = v11_secret ^ mask;
        uint64_t leaked = 0ULL;
        size_t off = 0U;
        size_t written = capture_ohqc_frame_and_reg_residue(cb_neg_neon_hi, &masked, res);
        targets_init(&targets);
        targets_add_word(&targets, v11_secret);
        if (written == 0U || !scan_for_ohqc_words_in_regs(res, &targets, &leaked, &off)) {
            (void)fprintf(stderr, "FAIL: NegativeControl_NEON_V11Hi did not detect v11.d[1] canary\n");
            g_zeroize_failures++;
        } else {
            printf("NegativeControl_NEON_V11Hi ... OK (caught 0x%016llx at reg dump offset %u)\n",
                   (unsigned long long)leaked, (unsigned)(off - OHQC_RESIDUE_WINDOW));
        }
    }
#endif
#endif
}

/* =========================================================================
 * 3. Public API & Non-Vacuous Selftest Secret-Residue Scans Across All Tiers
 * ========================================================================= */

typedef struct {
    uint8_t dk_seed[32];
    uint8_t coins[OHQC5_COINS_SIZE];
    uint8_t perm_seed[64];
    uint8_t derive_seed[32];
    uint8_t aont_msg[32];
    int origami_op;
} public_api_ctx_t;

static uint8_t g_pk1[OHQC1_PUBLIC_KEY_SIZE];
static uint8_t g_ct1[OHQC1_CIPHERTEXT_SIZE];
static uint8_t g_pk3[OHQC3_PUBLIC_KEY_SIZE];
static uint8_t g_ct3[OHQC3_CIPHERTEXT_SIZE];
static uint8_t g_pk5[OHQC5_PUBLIC_KEY_SIZE];
static uint8_t g_ct5[OHQC5_CIPHERTEXT_SIZE];
static uint8_t g_dk1[32];
static uint8_t g_ss1[32];
static uint8_t g_ss2[32];
static uint64_t g_perm_st[8];
static uint8_t g_dout[64];
static uint8_t g_mp[32];
static uint8_t g_m_out[32];
static ohqc1_pk_t g_epk1;
static ohqc1_sk_t g_esk1;
static ohqc3_pk_t g_epk3;
static ohqc3_sk_t g_esk3;
static ohqc5_pk_t g_epk5;
static ohqc5_sk_t g_esk5;

static void cb_public_origami_ops(const void *p) {
    const public_api_ctx_t *ctx = (const public_api_ctx_t *)p;
    static const uint8_t pk_dig[32] = {1U, 2U, 3U, 4U};
    static const uint8_t salt[16] = {5U, 6U, 7U, 8U};

    if (ctx->origami_op == 0 || ctx->origami_op == 1) {
        ohqc_origami_permute512(g_perm_st);
    }
    if (ctx->origami_op == 0 || ctx->origami_op == 2) {
        ohqc_origami_permute512_inv(g_perm_st);
    }
    if (ctx->origami_op == 0 || ctx->origami_op == 3) {
        (void)ohqc_origami_derive(g_dout, sizeof(g_dout), "OHQC-ZEROIZE", ctx->derive_seed, 32U, salt, 16U);
    }
    if (ctx->origami_op == 0 || ctx->origami_op == 4) {
        (void)ohqc_origami_aont(g_mp, ctx->aont_msg, 32U, "OHQC-5", pk_dig, salt);
    }
    if (ctx->origami_op == 0 || ctx->origami_op == 5) {
        (void)ohqc_origami_aont_inv(g_m_out, g_mp, 32U, "OHQC-5", pk_dig, salt);
    }
}

static void cb_public_kem1_ops(const void *p) {
    const public_api_ctx_t *ctx = (const public_api_ctx_t *)p;

    (void)ohqc1_keygen_derand(g_pk1, g_dk1, ctx->dk_seed);
    (void)ohqc1_pk_parse(&g_epk1, g_pk1);
    (void)ohqc1_sk_expand(&g_esk1, g_dk1);
    (void)ohqc1_encaps_pk_derand(g_ct1, g_ss1, &g_epk1, ctx->coins);
    (void)ohqc1_decaps(g_ss2, g_ct1, &g_esk1);
    (void)ohqc1_decaps_seed(g_ss2, g_ct1, ctx->dk_seed);
}

static void cb_public_kem3_ops(const void *p) {
    const public_api_ctx_t *ctx = (const public_api_ctx_t *)p;

    (void)ohqc3_keygen_derand(g_pk3, g_dk1, ctx->dk_seed);
    (void)ohqc3_pk_parse(&g_epk3, g_pk3);
    (void)ohqc3_sk_expand(&g_esk3, g_dk1);
    (void)ohqc3_encaps_pk_derand(g_ct3, g_ss1, &g_epk3, ctx->coins);
    (void)ohqc3_decaps(g_ss2, g_ct3, &g_esk3);
    (void)ohqc3_decaps_seed(g_ss2, g_ct3, ctx->dk_seed);
}

static void cb_public_kem5_ops(const void *p) {
    const public_api_ctx_t *ctx = (const public_api_ctx_t *)p;

    (void)ohqc5_keygen_derand(g_pk5, g_dk1, ctx->dk_seed);
    (void)ohqc5_pk_parse(&g_epk5, g_pk5);
    (void)ohqc5_sk_expand(&g_esk5, g_dk1);
    (void)ohqc5_encaps_pk_derand(g_ct5, g_ss1, &g_epk5, ctx->coins);
    (void)ohqc5_decaps(g_ss2, g_ct5, &g_esk5);
    (void)ohqc5_decaps_seed(g_ss2, g_ct5, ctx->dk_seed);
}

static void cb_selftest_op(const void *p) {
    (void)p;
    (void)ohqc_selftest();
}

typedef struct {
    size_t w_count;
    size_t omega;
    uint32_t w_idx[OHQC5_OMEGA_R];
    uint64_t bit_masks[OHQC5_OMEGA_R];
} scatter_zero_ctx_t;

static uint64_t g_scatter_words[901];

static void cb_scatter_dispatch_op(const void *p) {
    const scatter_zero_ctx_t *sc = (const scatter_zero_ctx_t *)p;
    ohqc_dispatch_scatter_support(g_scatter_words, sc->w_count, sc->w_idx, sc->bit_masks, sc->omega);
    ohqc_clobber_scratch_regs();
}

#if !defined(OHQC_PUREC_ONLY) && !defined(OHQC_FORCE_PORTABLE) && \
    (defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64))
extern void ohqc_scatter_butterfly_arm64(
    uint64_t *words_out, size_t w_count,
    uint64_t *bf_mask, uint32_t *bf_tag,
    size_t log_n, size_t omega) OHQC_INTERNAL;

typedef struct {
    size_t w_count;
    size_t log_n;
    size_t omega;
    uint64_t bf_mask[1024];
    uint32_t bf_tag[1024];
} arm64_bf_zero_ctx_t;

static void cb_arm64_butterfly_asm(const void *p) {
    arm64_bf_zero_ctx_t *bc = (arm64_bf_zero_ctx_t *)(uintptr_t)p;
    ohqc_scatter_butterfly_arm64(
        g_scatter_words, bc->w_count, bc->bf_mask, bc->bf_tag, bc->log_n, bc->omega);
}
#endif

static void test_scatter_butterfly_zeroization(uint64_t res[OHQC_TOTAL_WORDS]) {
    static scatter_zero_ctx_t sctx;
    static target_list_t stargets;
    const char *tiers[8];
    size_t n_tiers = ohqc_available_tiers(tiers, 8U);
    size_t i, t;

    sctx.w_count = OHQC5_WORDS;
    sctx.omega = OHQC5_OMEGA_R;
    targets_init(&stargets);
    for (i = 0U; i < sctx.omega; i++) {
        sctx.w_idx[i] = (uint32_t)((i * (sctx.w_count - 1U)) / sctx.omega);
        sctx.bit_masks[i] = 0x13579BDF2468ACE1ULL ^ ((uint64_t)(i + 1U) * 0x94D049BB133111EBULL);
        targets_add_word(&stargets, sctx.bit_masks[i]);
    }

    for (t = 0U; t < n_tiers; t++) {
        size_t written;
        if (ohqc_set_tier(tiers[t]) != 0) {
            continue;
        }
        written = capture_ohqc_frame_and_reg_residue(cb_scatter_dispatch_op, &sctx, res);
        ohqc_zeroize(g_scatter_words, sizeof(g_scatter_words));
        assert_no_leak(tiers[t], "ohqc_dispatch_scatter_support", written, res, &stargets);
    }

#if !defined(OHQC_PUREC_ONLY) && !defined(OHQC_FORCE_PORTABLE) && \
    (defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64))
    if (ohqc_tier_supported(OHQC_TIER_ARM64) && ohqc_set_tier("arm64") == 0) {
        static arm64_bf_zero_ctx_t bctx;
        uint32_t dist[256];
        size_t written;
        bctx.w_count = OHQC5_WORDS;
        bctx.log_n = 10U;
        bctx.omega = OHQC5_OMEGA_R;
        ohqc_scatter_coalesce_compact_ct(
            bctx.bf_mask, bctx.bf_tag, dist, sctx.w_idx, sctx.bit_masks, sctx.omega, 1024U);
        written = capture_ohqc_frame_and_reg_residue(cb_arm64_butterfly_asm, &bctx, res);
        for (i = 0U; i < 1024U; i++) {
            if (bctx.bf_mask[i] != 0ULL || bctx.bf_tag[i] != 0U) {
                (void)fprintf(stderr, "FAIL: ohqc_scatter_butterfly_arm64 left non-zero buffer at %zu\n", i);
                g_zeroize_failures++;
                break;
            }
        }
        ohqc_zeroize(g_scatter_words, sizeof(g_scatter_words));
        assert_no_leak("arm64", "ohqc_scatter_butterfly_arm64", written, res, &stargets);
        printf("ohqc_scatter_butterfly_arm64 direct kernel zeroization ... OK\n");
    }
#endif
    ohqc_zeroize(&sctx, sizeof(sctx));
}

typedef struct {
    uint64_t w_words[OHQC5_V_WORDS];
} gmd_zero_ctx_t;

static uint8_t g_gmd_mp_out[OHQC5_K];

static void cb_fht_and_gmd_rs_op(const void *p) {
    const gmd_zero_ctx_t *gc = (const gmd_zero_ctx_t *)p;
    uint8_t rx[OHQC5_N1];
    uint16_t margins[OHQC5_N1];

    ohqc_dispatch_fht128_decode(rx, margins, gc->w_words, OHQC5_N1, OHQC5_M_DUP);
    (void)ohqc_dispatch_gmd_rs_decode_ct(
        g_gmd_mp_out, rx, margins, gc->w_words,
        OHQC5_N1, OHQC5_K, OHQC5_DELTA, OHQC5_M_DUP, ohqc_rs_gen29);
    ohqc_secure_wipe(rx, sizeof(rx));
    ohqc_secure_wipe(margins, sizeof(margins));
    ohqc_clobber_scratch_regs();
}

static void test_fht_and_gmd_rs_zeroization(uint64_t res[OHQC_TOTAL_WORDS]) {
    static gmd_zero_ctx_t gctx;
    static target_list_t gtargets;
    const char *tiers[8];
    size_t n_tiers = ohqc_available_tiers(tiers, 8U);
    uint8_t msg[OHQC5_K];
    uint8_t cw[OHQC5_N1];
    size_t i, rep, bit, t;

    for (i = 0U; i < OHQC5_K; i++) {
        msg[i] = (uint8_t)(((i * 37U + 0x5BU) & 0x7FU) | 0x80U);
    }
    ohqc_rs_encode_purec(cw, msg, OHQC5_N1, OHQC5_K, OHQC5_DELTA, ohqc_rs_gen29);

    for (i = 0U; i < OHQC5_N1; i++) {
        uint32_t b = (uint32_t)cw[i];
        uint64_t w0 = (0ULL - (uint64_t)((b >> 7U) & 1U))
                    ^ ((0ULL - (uint64_t)((b >> 0U) & 1U)) & 0xAAAAAAAAAAAAAAAAULL)
                    ^ ((0ULL - (uint64_t)((b >> 1U) & 1U)) & 0xCCCCCCCCCCCCCCCCULL)
                    ^ ((0ULL - (uint64_t)((b >> 2U) & 1U)) & 0xF0F0F0F0F0F0F0F0ULL)
                    ^ ((0ULL - (uint64_t)((b >> 3U) & 1U)) & 0xFF00FF00FF00FF00ULL)
                    ^ ((0ULL - (uint64_t)((b >> 4U) & 1U)) & 0xFFFF0000FFFF0000ULL)
                    ^ ((0ULL - (uint64_t)((b >> 5U) & 1U)) & 0xFFFFFFFF00000000ULL);
        uint64_t w1 = w0 ^ (0ULL - (uint64_t)((b >> 6U) & 1U));
        for (rep = 0U; rep < OHQC5_M_DUP; rep++) {
            gctx.w_words[(i * OHQC5_M_DUP + rep) * 2U + 0U] = w0;
            gctx.w_words[(i * OHQC5_M_DUP + rep) * 2U + 1U] = w1;
        }
    }
    /* Corrupt 40 low-margin blocks (beyond hard t = 29) by flipping 161 bits of RM(0x01) */
    for (i = 0U; i < 40U; i++) {
        size_t flipped = 0U;
        for (rep = 0U; rep < OHQC5_M_DUP; rep++) {
            for (bit = 0U; bit < 64U && flipped < 161U; bit += 2U) {
                gctx.w_words[(i * OHQC5_M_DUP + rep) * 2U + 0U] ^= (1ULL << (unsigned int)(bit + 1U));
                flipped++;
            }
            for (bit = 0U; bit < 64U && flipped < 161U; bit += 2U) {
                gctx.w_words[(i * OHQC5_M_DUP + rep) * 2U + 1U] ^= (1ULL << (unsigned int)(bit + 1U));
                flipped++;
            }
        }
    }

    targets_init(&gtargets);
    targets_add_bytes(&gtargets, msg, sizeof(msg));
    targets_add_bytes(&gtargets, cw, sizeof(cw));

    for (t = 0U; t < n_tiers; t++) {
        size_t written;
        if (ohqc_set_tier(tiers[t]) != 0) {
            continue;
        }
        written = capture_ohqc_frame_and_reg_residue(cb_fht_and_gmd_rs_op, &gctx, res);
        if (memcmp(g_gmd_mp_out, msg, OHQC5_K) != 0) {
            (void)fprintf(stderr, "FAIL [%s] cb_fht_and_gmd_rs_op failed to recover 40-error OHQC-5 message\n",
                          tiers[t]);
            g_zeroize_failures++;
        }
        ohqc_zeroize(g_gmd_mp_out, sizeof(g_gmd_mp_out));
        assert_no_leak(tiers[t], "ohqc_dispatch_fht128_and_gmd_rs_decode_ct", written, res, &gtargets);
    }
    ohqc_zeroize(msg, sizeof(msg));
    ohqc_zeroize(cw, sizeof(cw));
    ohqc_zeroize(&gctx, sizeof(gctx));
    printf("FHT-128 soft-margin & GMD-RS zeroization across tiers ... OK\n");
}

static void seed_perm_state_from_bytes(const uint8_t perm_seed[64]) {
    size_t i;
    for (i = 0U; i < 8U; i++) {
        g_perm_st[i] = ohqc_load_le64(&perm_seed[i * 8U]);
    }
}

static void build_selftest_kat0_targets(target_list_t *st_targets) {
    /* Exact hardcoded KAT #0 secrets used inside cpu.c:selftest_ohqc_primitives(). */
    static const uint64_t perm_in[8] = {
        0x0123456789abcdefULL, 0x9f143cdef6e1b1faULL,
        0x3d4db615773f35c5ULL, 0xdb85284bf474b9d0ULL,
        0x79fea38274823dbbULL, 0x163625f8f5dfa186ULL,
        0xb46f9f3f72152591ULL, 0x52a71175f2a2a97cULL
    };
    static const uint64_t perm_exp[8] = {
        0x946370d21a938507ULL, 0x71ddf292a435c8b6ULL,
        0x051f3b77ff28fd94ULL, 0x48fa7a9f4b4917a7ULL,
        0x255bafdf0e7cc420ULL, 0x2f70993349e05f8dULL,
        0x0e4c9ce06eddc628ULL, 0x95232a748db1ee73ULL
    };
    static const uint8_t derive_exp[64] = {
        0x02U, 0xebU, 0x4aU, 0x41U, 0xa8U, 0x31U, 0xcbU, 0xbfU,
        0x25U, 0x4eU, 0xdbU, 0xd7U, 0xa8U, 0xc0U, 0x55U, 0x51U,
        0x43U, 0xf6U, 0x84U, 0x18U, 0x49U, 0x0bU, 0x4bU, 0x19U,
        0x0dU, 0x70U, 0x32U, 0x61U, 0x65U, 0xf7U, 0xc9U, 0xfaU,
        0x12U, 0x44U, 0x96U, 0x6fU, 0x08U, 0xe8U, 0x76U, 0xcdU,
        0x07U, 0x05U, 0x81U, 0x5bU, 0xffU, 0x23U, 0xa7U, 0x69U,
        0xdfU, 0x6cU, 0xfdU, 0x3fU, 0xb6U, 0xddU, 0x35U, 0x61U,
        0x73U, 0x7fU, 0xb2U, 0xb6U, 0x3dU, 0x50U, 0x62U, 0x3fU
    };
    static const uint8_t kat1_dk_seed[32] = {
        0xd8U, 0x48U, 0x68U, 0x54U, 0x73U, 0x14U, 0x3aU, 0x19U,
        0x22U, 0xe2U, 0x46U, 0x7bU, 0xf1U, 0xeaU, 0x79U, 0x14U,
        0x4fU, 0x77U, 0xf7U, 0xc4U, 0x1aU, 0x66U, 0x6bU, 0xe2U,
        0x44U, 0x68U, 0x75U, 0xf6U, 0xc4U, 0x55U, 0x80U, 0x0fU
    };
    static const uint8_t kat1_coins[32] = {
        0x52U, 0x8dU, 0x04U, 0x97U, 0x15U, 0x65U, 0x57U, 0x2bU,
        0x81U, 0xa7U, 0x5aU, 0x2bU, 0x78U, 0x3dU, 0xa4U, 0xf5U,
        0x71U, 0x5dU, 0xf1U, 0x98U, 0x76U, 0x39U, 0x35U, 0xe2U,
        0x40U, 0x9cU, 0x41U, 0x67U, 0x1bU, 0x9dU, 0x65U, 0xb7U
    };
    static const uint8_t kat1_ss_exp[32] = {
        0x8bU, 0xf9U, 0xb4U, 0xc2U, 0xddU, 0xb6U, 0xf0U, 0x74U,
        0x7eU, 0x2dU, 0xdcU, 0xbaU, 0xcdU, 0xeaU, 0xb5U, 0x2fU,
        0xb2U, 0x92U, 0x77U, 0xf9U, 0xc1U, 0x91U, 0x51U, 0x86U,
        0xf3U, 0xa4U, 0x29U, 0x33U, 0xd1U, 0x60U, 0xb5U, 0x3cU
    };
    static const uint8_t kat1_ss_tamper_exp[32] = {
        0x0bU, 0x9bU, 0xbaU, 0x75U, 0x9bU, 0xcaU, 0x00U, 0x26U,
        0x0bU, 0x42U, 0x33U, 0xefU, 0xd5U, 0x22U, 0x58U, 0xbaU,
        0x73U, 0xcdU, 0x19U, 0xd8U, 0x12U, 0xd7U, 0x9eU, 0x4fU,
        0xafU, 0x4bU, 0x79U, 0x3eU, 0x31U, 0x45U, 0x94U, 0xa8U
    };
    uint8_t dseed[32];
    uint8_t dctx[16];
    size_t i;

    for (i = 0U; i < 32U; i++) {
        dseed[i] = (uint8_t)i;
    }
    for (i = 0U; i < 16U; i++) {
        dctx[i] = (uint8_t)(100U + i);
    }

    targets_init(st_targets);
    for (i = 0U; i < 8U; i++) {
        targets_add_word(st_targets, perm_in[i]);
        targets_add_word(st_targets, perm_exp[i]);
    }
    targets_add_bytes(st_targets, dseed, sizeof(dseed));
    targets_add_bytes(st_targets, dctx, sizeof(dctx));
    targets_add_bytes(st_targets, derive_exp, sizeof(derive_exp));
    targets_add_bytes(st_targets, kat1_dk_seed, sizeof(kat1_dk_seed));
    targets_add_bytes(st_targets, kat1_coins, 16U); /* secret OHQC message m */
    targets_add_bytes(st_targets, kat1_ss_exp, sizeof(kat1_ss_exp));
    targets_add_bytes(st_targets, kat1_ss_tamper_exp, sizeof(kat1_ss_tamper_exp));

    /* Harvest expanded secret key words for KAT #0 kat1_dk_seed. */
    (void)ohqc1_sk_expand(&g_esk1, kat1_dk_seed);
    targets_add_bytes(st_targets, (const uint8_t *)g_esk1.x, sizeof(g_esk1.x));
    targets_add_bytes(st_targets, (const uint8_t *)g_esk1.y, sizeof(g_esk1.y));
    targets_add_bytes(st_targets, g_esk1.z, sizeof(g_esk1.z));
    targets_add_bytes(st_targets, g_esk1.blind_seed, sizeof(g_esk1.blind_seed));
    ohqc1_sk_zeroize(&g_esk1);
    ohqc_secure_wipe(dseed, sizeof(dseed));
    ohqc_secure_wipe(dctx, sizeof(dctx));
}

static void test_public_api_across_tiers(uint64_t res[OHQC_TOTAL_WORDS]) {
    static const char *const origami_labels[6] = {
        "public_origami_ops_all",
        "ohqc_origami_permute512",
        "ohqc_origami_permute512_inv",
        "ohqc_origami_derive",
        "ohqc_origami_aont",
        "ohqc_origami_aont_inv"
    };
    const char *tiers[8];
    size_t n_tiers = ohqc_available_tiers(tiers, 8U);
    static public_api_ctx_t ctx;
    static target_list_t targets_origami;
    static target_list_t targets1;
    static target_list_t targets3;
    static target_list_t targets5;
    static target_list_t selftest_targets;
    size_t i, t;
    int op;

    for (i = 0U; i < 32U; i++) {
        ctx.dk_seed[i]     = (uint8_t)(((i * 29U + 17U) & 0x7FU) | 0x80U);
        ctx.derive_seed[i] = (uint8_t)(((i * 41U + 23U) & 0x7FU) | 0x80U);
        ctx.aont_msg[i]    = (uint8_t)(((i * 53U + 31U) & 0x7FU) | 0x80U);
    }
    for (i = 0U; i < sizeof(ctx.perm_seed); i++) {
        ctx.perm_seed[i] = (uint8_t)(((i * 47U + 19U) & 0x7FU) | 0x80U);
    }
    for (i = 0U; i < sizeof(ctx.coins); i++) {
        ctx.coins[i] = (uint8_t)(((i * 61U + 13U) & 0x7FU) | 0x80U);
    }
    ctx.origami_op = 0;

    targets_init(&targets_origami);
    targets_add_bytes(&targets_origami, ctx.perm_seed, sizeof(ctx.perm_seed));
    targets_add_bytes(&targets_origami, ctx.derive_seed, sizeof(ctx.derive_seed));
    targets_add_bytes(&targets_origami, ctx.aont_msg, sizeof(ctx.aont_msg));

    /* Pre-harvest derived Origami outputs. */
    seed_perm_state_from_bytes(ctx.perm_seed);
    ctx.origami_op = 0;
    cb_public_origami_ops(&ctx);
    targets_add_bytes(&targets_origami, (const uint8_t *)g_perm_st, sizeof(g_perm_st));
    targets_add_bytes(&targets_origami, g_dout, sizeof(g_dout));
    targets_add_bytes(&targets_origami, g_mp, sizeof(g_mp));
    ohqc_zeroize(g_perm_st, sizeof(g_perm_st));
    ohqc_zeroize(g_dout, sizeof(g_dout));
    ohqc_zeroize(g_mp, sizeof(g_mp));
    ohqc_zeroize(g_m_out, sizeof(g_m_out));

    /* Harvest targets for OHQC-1 */
    targets_init(&targets1);
    targets_add_bytes(&targets1, ctx.dk_seed, sizeof(ctx.dk_seed));
    targets_add_bytes(&targets1, ctx.coins, OHQC1_K);
    (void)ohqc1_keygen_derand(g_pk1, g_dk1, ctx.dk_seed);
    (void)ohqc1_pk_parse(&g_epk1, g_pk1);
    (void)ohqc1_sk_expand(&g_esk1, g_dk1);
    (void)ohqc1_encaps_pk_derand(g_ct1, g_ss1, &g_epk1, ctx.coins);
    targets_add_bytes(&targets1, g_ss1, sizeof(g_ss1));
    targets_add_bytes(&targets1, (const uint8_t *)g_esk1.x, sizeof(g_esk1.x));
    targets_add_bytes(&targets1, (const uint8_t *)g_esk1.y, sizeof(g_esk1.y));
    targets_add_bytes(&targets1, g_esk1.z, sizeof(g_esk1.z));
    targets_add_bytes(&targets1, g_esk1.blind_seed, sizeof(g_esk1.blind_seed));
    ohqc1_sk_zeroize(&g_esk1);
    ohqc_zeroize(&g_epk1, sizeof(g_epk1));

    /* Harvest targets for OHQC-3 */
    targets_init(&targets3);
    targets_add_bytes(&targets3, ctx.dk_seed, sizeof(ctx.dk_seed));
    targets_add_bytes(&targets3, ctx.coins, OHQC3_K);
    (void)ohqc3_keygen_derand(g_pk3, g_dk1, ctx.dk_seed);
    (void)ohqc3_pk_parse(&g_epk3, g_pk3);
    (void)ohqc3_sk_expand(&g_esk3, g_dk1);
    (void)ohqc3_encaps_pk_derand(g_ct3, g_ss1, &g_epk3, ctx.coins);
    targets_add_bytes(&targets3, g_ss1, sizeof(g_ss1));
    targets_add_bytes(&targets3, (const uint8_t *)g_esk3.x, sizeof(g_esk3.x));
    targets_add_bytes(&targets3, (const uint8_t *)g_esk3.y, sizeof(g_esk3.y));
    targets_add_bytes(&targets3, g_esk3.z, sizeof(g_esk3.z));
    targets_add_bytes(&targets3, g_esk3.blind_seed, sizeof(g_esk3.blind_seed));
    ohqc3_sk_zeroize(&g_esk3);
    ohqc_zeroize(&g_epk3, sizeof(g_epk3));

    /* Harvest targets for OHQC-5 */
    targets_init(&targets5);
    targets_add_bytes(&targets5, ctx.dk_seed, sizeof(ctx.dk_seed));
    targets_add_bytes(&targets5, ctx.coins, OHQC5_K);
    (void)ohqc5_keygen_derand(g_pk5, g_dk1, ctx.dk_seed);
    (void)ohqc5_pk_parse(&g_epk5, g_pk5);
    (void)ohqc5_sk_expand(&g_esk5, g_dk1);
    (void)ohqc5_encaps_pk_derand(g_ct5, g_ss1, &g_epk5, ctx.coins);
    targets_add_bytes(&targets5, g_ss1, sizeof(g_ss1));
    targets_add_bytes(&targets5, (const uint8_t *)g_esk5.x, sizeof(g_esk5.x));
    targets_add_bytes(&targets5, (const uint8_t *)g_esk5.y, sizeof(g_esk5.y));
    targets_add_bytes(&targets5, g_esk5.z, sizeof(g_esk5.z));
    targets_add_bytes(&targets5, g_esk5.blind_seed, sizeof(g_esk5.blind_seed));
    ohqc5_sk_zeroize(&g_esk5);
    ohqc_zeroize(&g_epk5, sizeof(g_epk5));

    ohqc_zeroize(g_dk1, sizeof(g_dk1));
    ohqc_zeroize(g_ss1, sizeof(g_ss1));
    ohqc_zeroize(g_ss2, sizeof(g_ss2));

    build_selftest_kat0_targets(&selftest_targets);

    for (t = 0U; t < n_tiers; t++) {
        size_t written;
        if (ohqc_set_tier(tiers[t]) != 0) {
            continue;
        }

        /* Probe each standalone Origami primitive individually (1..5) and combined (0)
         * with zero ohqc_zeroize() calls inside the callback. */
        seed_perm_state_from_bytes(ctx.perm_seed);
        for (op = 1; op <= 5; op++) {
            ctx.origami_op = op;
            written = capture_ohqc_frame_and_reg_residue(cb_public_origami_ops, &ctx, res);
            if (op == 1 || op == 2) {
                ohqc_zeroize(g_perm_st, sizeof(g_perm_st));
                seed_perm_state_from_bytes(ctx.perm_seed);
            } else if (op == 3) {
                ohqc_zeroize(g_dout, sizeof(g_dout));
            } else if (op == 5) {
                ohqc_zeroize(g_mp, sizeof(g_mp));
                ohqc_zeroize(g_m_out, sizeof(g_m_out));
            }
            assert_no_leak(tiers[t], origami_labels[op], written, res, &targets_origami);
        }

        seed_perm_state_from_bytes(ctx.perm_seed);
        ctx.origami_op = 0;
        written = capture_ohqc_frame_and_reg_residue(cb_public_origami_ops, &ctx, res);
        ohqc_zeroize(g_perm_st, sizeof(g_perm_st));
        ohqc_zeroize(g_dout, sizeof(g_dout));
        ohqc_zeroize(g_mp, sizeof(g_mp));
        ohqc_zeroize(g_m_out, sizeof(g_m_out));
        assert_no_leak(tiers[t], origami_labels[0], written, res, &targets_origami);

        written = capture_ohqc_frame_and_reg_residue(cb_public_kem1_ops, &ctx, res);
        ohqc1_sk_zeroize(&g_esk1);
        ohqc_zeroize(&g_epk1, sizeof(g_epk1));
        ohqc_zeroize(g_dk1, sizeof(g_dk1));
        ohqc_zeroize(g_ss1, sizeof(g_ss1));
        ohqc_zeroize(g_ss2, sizeof(g_ss2));
        assert_no_leak(tiers[t], "public_ohqc1_ops", written, res, &targets1);

        written = capture_ohqc_frame_and_reg_residue(cb_public_kem3_ops, &ctx, res);
        ohqc3_sk_zeroize(&g_esk3);
        ohqc_zeroize(&g_epk3, sizeof(g_epk3));
        ohqc_zeroize(g_dk1, sizeof(g_dk1));
        ohqc_zeroize(g_ss1, sizeof(g_ss1));
        ohqc_zeroize(g_ss2, sizeof(g_ss2));
        assert_no_leak(tiers[t], "public_ohqc3_ops", written, res, &targets3);

        written = capture_ohqc_frame_and_reg_residue(cb_public_kem5_ops, &ctx, res);
        ohqc5_sk_zeroize(&g_esk5);
        ohqc_zeroize(&g_epk5, sizeof(g_epk5));
        ohqc_zeroize(g_dk1, sizeof(g_dk1));
        ohqc_zeroize(g_ss1, sizeof(g_ss1));
        ohqc_zeroize(g_ss2, sizeof(g_ss2));
        assert_no_leak(tiers[t], "public_ohqc5_ops", written, res, &targets5);

        written = capture_ohqc_frame_and_reg_residue(cb_selftest_op, NULL, res);
        assert_no_leak(tiers[t], "ohqc_selftest", written, res, &selftest_targets);
        printf("tier %-8s public API (Origami + OHQC-1/3/5) & selftest zeroization ... OK\n", tiers[t]);
    }
}

int main(void) {
    static uint64_t residue_buf[OHQC_TOTAL_WORDS];

    (void)setvbuf(stdout, NULL, _IONBF, 0);

    test_zeroize_primitive();
    test_negative_controls(residue_buf);
    test_scatter_butterfly_zeroization(residue_buf);
    test_fht_and_gmd_rs_zeroization(residue_buf);
    test_public_api_across_tiers(residue_buf);

    (void)ohqc_set_tier_code(OHQC_TIER_AUTO);
    if (g_zeroize_failures != 0) {
        (void)fprintf(stderr, "FAILED: %d zeroization check(s) failed.\n", g_zeroize_failures);
        return 1;
    }
    printf("ALL ZEROIZATION TESTS PASSED.\n");
    return 0;
}
