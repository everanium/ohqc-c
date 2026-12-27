/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#include "ohqc_internal.h"
#include <stdlib.h>
#include <string.h>

#if defined(_WIN32)
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#endif

/* ohqc_g_active_tier holds active ohqc_tier_t (0 until lazy/early init completes). */
#if defined(_MSC_VER)
volatile long ohqc_g_active_tier = 0L;
#elif defined(__GNUC__) || defined(__clang__)
int ohqc_g_active_tier = 0;
#else
volatile int ohqc_g_active_tier = 0;
#endif
static int g_active_tier_init_done = 0;
static int g_hw_tier = -2;

static int atomic_load_int(const int *p) {
#if defined(__GNUC__) || defined(__clang__)
    return __atomic_load_n(p, __ATOMIC_ACQUIRE);
#elif defined(_WIN32)
    return (int)InterlockedCompareExchange((volatile LONG *)(uintptr_t)p, 0L, 0L);
#else
    return *(const volatile int *)p;
#endif
}

static void atomic_store_int(int *p, int v) {
#if defined(__GNUC__) || defined(__clang__)
    __atomic_store_n(p, v, __ATOMIC_RELEASE);
#elif defined(_WIN32)
    (void)InterlockedExchange((volatile LONG *)p, (LONG)v);
#else
    *(volatile int *)p = v;
#endif
}

static void atomic_store_active_tier(int v) {
#if defined(_MSC_VER)
    (void)InterlockedExchange((volatile LONG *)&ohqc_g_active_tier, (LONG)v);
#elif defined(__GNUC__) || defined(__clang__)
    __atomic_store_n(&ohqc_g_active_tier, v, __ATOMIC_RELEASE);
#elif defined(_WIN32)
    (void)InterlockedExchange((volatile LONG *)&ohqc_g_active_tier, (LONG)v);
#else
    ohqc_g_active_tier = v;
#endif
}

static bool parse_tier_name(const char *name, ohqc_tier_t *out) {
    char buf[32];
    size_t pos = 0U, len = 0U;
    if (name == NULL) {
        return false;
    }
    while (name[pos] == ' ' || name[pos] == '\t' || name[pos] == '\r' || name[pos] == '\n') {
        pos++;
    }
    while (name[pos] != '\0' && name[pos] != ' ' && name[pos] != '\t' &&
           name[pos] != '\r' && name[pos] != '\n') {
        char c = name[pos++];
        if (len + 1U >= sizeof(buf)) {
            return false;
        }
        if (c >= 'A' && c <= 'Z') {
            c = (char)(c - 'A' + 'a');
        }
        buf[len++] = c;
    }
    while (name[pos] == ' ' || name[pos] == '\t' || name[pos] == '\r' || name[pos] == '\n') {
        pos++;
    }
    if (len == 0U || name[pos] != '\0') {
        return false;
    }
    buf[len] = '\0';

    if (strcmp(buf, "auto") == 0) {
        *out = OHQC_TIER_AUTO;
        return true;
    }
    if (strcmp(buf, "purec") == 0 || strcmp(buf, "purego") == 0 ||
        strcmp(buf, "scalar") == 0 || strcmp(buf, "gpr") == 0) {
        *out = OHQC_TIER_PUREC;
        return true;
    }
    if (strcmp(buf, "pclmul") == 0 || strcmp(buf, "sse41") == 0) {
        *out = OHQC_TIER_PCLMUL;
        return true;
    }
    if (strcmp(buf, "avx2") == 0 || strcmp(buf, "vex") == 0 ||
        strcmp(buf, "vpclmulavx2") == 0) {
        *out = OHQC_TIER_AVX2;
        return true;
    }
    if (strcmp(buf, "avx512") == 0) {
        *out = OHQC_TIER_AVX512;
        return true;
    }
    if (strcmp(buf, "arm64") == 0 || strcmp(buf, "neon") == 0 ||
        strcmp(buf, "pmull") == 0 || strcmp(buf, "sve") == 0 ||
        strcmp(buf, "sve2") == 0) {
        *out = OHQC_TIER_ARM64;
        return true;
    }
    return false;
}

static const char *get_env_tier_str(void) {
    const char *env = getenv("OHQC_FORCE_TIER");
    if (env != NULL && env[0] != '\0') {
        return env;
    }
    env = getenv("OHQC_TIER");
    if (env != NULL && env[0] != '\0') {
        return env;
    }
    return NULL;
}

static ohqc_tier_t get_hw_tier(void) {
    int hw = atomic_load_int(&g_hw_tier);
    if (hw < 0) {
        hw = (int)ohqc_detect_hardware_tier();
        atomic_store_int(&g_hw_tier, hw);
    }
    return (ohqc_tier_t)hw;
}

static ohqc_tier_t init_active_tier(void) {
    ohqc_tier_t hw = get_hw_tier();
    ohqc_tier_t selected = hw;
    const char *env = get_env_tier_str();
    if (env != NULL) {
        ohqc_tier_t req = OHQC_TIER_AUTO;
        if (parse_tier_name(env, &req) && req != OHQC_TIER_AUTO &&
            ohqc_check_tier_supported(req)) {
            selected = req;
        }
    }
    atomic_store_active_tier((int)selected);
    atomic_store_int(&g_active_tier_init_done, 1);
    return selected;
}

const char *ohqc_version(void) {
    return OHQC_VERSION;
}

ohqc_tier_t ohqc_tier_code(void) {
    if (atomic_load_int(&g_active_tier_init_done) == 0) {
        return init_active_tier();
    }
#if defined(_MSC_VER)
    return (ohqc_tier_t)InterlockedCompareExchange((volatile long *)&ohqc_g_active_tier, 0, 0);
#elif defined(__GNUC__) || defined(__clang__)
    return (ohqc_tier_t)__atomic_load_n(&ohqc_g_active_tier, __ATOMIC_ACQUIRE);
#else
    return (ohqc_tier_t)ohqc_g_active_tier;
#endif
}

#if defined(__GNUC__) || defined(__clang__)
__attribute__((constructor))
static void ohqc_cpu_early_init(void) {
    (void)ohqc_tier_code();
}
#elif defined(_MSC_VER)
static void __cdecl ohqc_cpu_early_init(void) {
    (void)ohqc_tier_code();
}
#pragma section(".CRT$XCU", read)
__declspec(allocate(".CRT$XCU")) static void (__cdecl *p_ohqc_cpu_early_init)(void) = ohqc_cpu_early_init;
#endif

const char *ohqc_tier(void) {
    switch (ohqc_tier_code()) {
        case OHQC_TIER_AVX512:
            return "avx512";
        case OHQC_TIER_AVX2:
            return "avx2";
        case OHQC_TIER_PCLMUL:
            return "pclmul";
        case OHQC_TIER_ARM64:
            return "arm64";
        case OHQC_TIER_PUREC:
        case OHQC_TIER_AUTO:
        default:
            return "purec";
    }
}

bool ohqc_tier_supported(ohqc_tier_t tier) {
    if (tier == OHQC_TIER_AUTO || tier == OHQC_TIER_PUREC) {
        return true;
    }
    return ohqc_check_tier_supported(tier);
}

size_t ohqc_available_tiers(const char **out, size_t max_out) {
    static const struct {
        ohqc_tier_t id;
        const char *name;
    } candidates[] = {
        {OHQC_TIER_PUREC, "purec"},
        {OHQC_TIER_PCLMUL, "pclmul"},
        {OHQC_TIER_AVX2, "avx2"},
        {OHQC_TIER_AVX512, "avx512"},
        {OHQC_TIER_ARM64, "arm64"},
    };
    size_t count = 0U;
    size_t i;
    for (i = 0U; i < sizeof(candidates) / sizeof(candidates[0]); i++) {
        if (ohqc_tier_supported(candidates[i].id)) {
            if (out != NULL && count < max_out) {
                out[count] = candidates[i].name;
            }
            count++;
        }
    }
    return count;
}

int ohqc_set_tier_code(ohqc_tier_t id) {
    (void)get_hw_tier();
    if (id == OHQC_TIER_AUTO) {
        (void)init_active_tier();
        return 0;
    }
    if ((int)id < (int)OHQC_TIER_PUREC || (int)id > (int)OHQC_TIER_ARM64) {
        return -1;
    }
    if (!ohqc_tier_supported(id)) {
        return -1;
    }
    atomic_store_active_tier((int)id);
    atomic_store_int(&g_active_tier_init_done, 1);
    return 0;
}

int ohqc_set_tier(const char *name) {
    ohqc_tier_t tier = OHQC_TIER_AUTO;
    if (!parse_tier_name(name, &tier)) {
        return -1;
    }
    return ohqc_set_tier_code(tier);
}

bool ohqc_use_hardware_acceleration(void) {
    return (get_hw_tier() != OHQC_TIER_PUREC) && (ohqc_tier_code() != OHQC_TIER_PUREC);
}

void ohqc_zeroize(void *ptr, size_t len) {
    if (ptr == NULL || len == 0U) {
        return;
    }
#if defined(_WIN32)
    SecureZeroMemory(ptr, len);
#endif
    ohqc_secure_wipe(ptr, len);
    ohqc_clobber_scratch_regs();
}

static OHQC_NOINLINE OHQC_NO_STACK_PROTECTOR void ohqc_wipe_selftest_stack_noinline(void) {
    volatile uint64_t frame[1536];
    size_t i;
#if defined(__GNUC__) || defined(__clang__)
    const void *fp = __builtin_frame_address(0);
#endif
    for (i = 0U; i < 1536U; i++) {
        frame[i] = 0ULL;
    }
#if defined(__GNUC__) || defined(__clang__)
    __asm__ __volatile__("" : : "r"(frame), "r"(fp) : "memory");
#else
    ohqc_compiler_barrier();
#endif
}

static OHQC_ALWAYS_INLINE void ohqc_wipe_selftest_stack(void) {
    ohqc_clobber_scratch_regs();
    ohqc_wipe_selftest_stack_noinline();
    ohqc_compiler_barrier();
}

static OHQC_NOINLINE uint32_t selftest_ohqc_primitives(void) {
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

    uint64_t st[8];
    uint8_t dseed[32], dctx[16], dout[64];
    uint8_t pk1[OHQC1_PUBLIC_KEY_SIZE];
    uint8_t dk1[OHQC1_SECRET_KEY_SEED_SIZE];
    uint8_t ct1[OHQC1_CIPHERTEXT_SIZE];
    uint8_t ss_enc[OHQC1_SHARED_SECRET_SIZE];
    uint8_t ss_dec[OHQC1_SHARED_SECRET_SIZE];
    uint32_t fail = 0U;
    size_t i;

    /* 1. OrigamiPermute512 & Inv KAT */
    for (i = 0U; i < 8U; i++) {
        st[i] = perm_in[i];
    }
    ohqc_origami_permute512(st);
    for (i = 0U; i < 8U; i++) {
        fail |= (st[i] != perm_exp[i]) ? 1U : 0U;
    }
    ohqc_origami_permute512_inv(st);
    for (i = 0U; i < 8U; i++) {
        fail |= (st[i] != perm_in[i]) ? 1U : 0U;
    }

    /* 2. OrigamiDerive KAT */
    for (i = 0U; i < 32U; i++) {
        dseed[i] = (uint8_t)i;
    }
    for (i = 0U; i < 16U; i++) {
        dctx[i] = (uint8_t)(100U + i);
    }
    if (ohqc_origami_derive(dout, sizeof(dout), "OHQC-KAT-DOM", dseed, sizeof(dseed), dctx, sizeof(dctx)) != 0) {
        fail |= 1U;
    }
    fail |= (1U - ohqc_ct_eq(dout, derive_exp, sizeof(derive_exp)));

    /* 3. GF(2^8) field inversion identity */
    fail |= (uint32_t)ohqc_gf256_inv(0U);
    for (i = 1U; i < 256U; i++) {
        uint8_t a = (uint8_t)i;
        uint8_t inv = ohqc_gf256_inv(a);
        fail |= (uint32_t)(ohqc_gf256_mul(a, inv) ^ 1U);
    }

    /* 4. OHQC-1 KeyGen + Encaps + Decaps + Tamper KAT */
    if (ohqc1_keygen_derand(pk1, dk1, kat1_dk_seed) != 0) {
        fail |= 1U;
    }
    if (ohqc1_encaps_derand(ct1, ss_enc, pk1, kat1_coins) != 0) {
        fail |= 1U;
    }
    fail |= (1U - ohqc_ct_eq(ss_enc, kat1_ss_exp, 32U));
    if (ohqc1_decaps_seed(ss_dec, ct1, dk1) != 0) {
        fail |= 1U;
    }
    fail |= (1U - ohqc_ct_eq(ss_dec, kat1_ss_exp, 32U));

    ct1[0] ^= 0x01U;
    if (ohqc1_decaps_seed(ss_dec, ct1, dk1) != 0) {
        fail |= 1U;
    }
    fail |= (1U - ohqc_ct_eq(ss_dec, kat1_ss_tamper_exp, 32U));

    ohqc_secure_wipe(st, sizeof(st));
    ohqc_secure_wipe(dseed, sizeof(dseed));
    ohqc_secure_wipe(dctx, sizeof(dctx));
    ohqc_secure_wipe(dout, sizeof(dout));
    ohqc_secure_wipe(pk1, sizeof(pk1));
    ohqc_secure_wipe(dk1, sizeof(dk1));
    ohqc_secure_wipe(ct1, sizeof(ct1));
    ohqc_secure_wipe(ss_enc, sizeof(ss_enc));
    ohqc_secure_wipe(ss_dec, sizeof(ss_dec));

    return fail;
}

int ohqc_selftest(void) {
    uint32_t fail = selftest_ohqc_primitives();
    ohqc_wipe_selftest_stack();
    ohqc_clobber_scratch_regs();
    return (fail == 0U) ? 0 : -1;
}
