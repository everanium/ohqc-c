/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#include "ohqc_internal.h"

#if !defined(OHQC_PUREC_ONLY) && !defined(OHQC_FORCE_PORTABLE) && \
    (defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64))

#if defined(__linux__)
#include <sys/auxv.h>
#ifndef AT_HWCAP
#define AT_HWCAP 16
#endif
#ifndef HWCAP_PMULL
#define HWCAP_PMULL (1UL << 4U)
#endif
#elif defined(_WIN32)
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#ifndef PF_ARM_V8_CRYPTO_INSTRUCTIONS_AVAILABLE
#define PF_ARM_V8_CRYPTO_INSTRUCTIONS_AVAILABLE 30
#endif
#endif

static int g_arm64_feat_mask = -1;

static uint32_t get_arm64_feat_mask(void) {
    int cached;
    uint32_t m = 0U;
#if defined(__GNUC__) || defined(__clang__)
    cached = __atomic_load_n(&g_arm64_feat_mask, __ATOMIC_RELAXED);
#else
    cached = g_arm64_feat_mask;
#endif
    if (cached >= 0) {
        return (uint32_t)cached;
    }
#if defined(__linux__)
    {
        unsigned long hwcap = getauxval(AT_HWCAP);
        if ((hwcap & HWCAP_PMULL) != 0UL) {
            m |= (1U << 0U);
        }
    }
#elif defined(_WIN32)
    if (IsProcessorFeaturePresent(PF_ARM_V8_CRYPTO_INSTRUCTIONS_AVAILABLE) != 0) {
        m |= (1U << 0U);
    }
#elif defined(__APPLE__) || defined(__ARM_FEATURE_CRYPTO)
    m |= (1U << 0U);
#endif
#if defined(__GNUC__) || defined(__clang__)
    __atomic_store_n(&g_arm64_feat_mask, (int)m, __ATOMIC_RELAXED);
#else
    g_arm64_feat_mask = (int)m;
#endif
    return m;
}

bool ohqc_cpu_has_arm64_pmull(void) {
    return (get_arm64_feat_mask() & (1U << 0U)) != 0U;
}

ohqc_tier_t ohqc_detect_hardware_tier(void) {
    if (ohqc_cpu_has_arm64_pmull()) {
        return OHQC_TIER_ARM64;
    }
    return OHQC_TIER_PUREC;
}

bool ohqc_check_tier_supported(ohqc_tier_t tier) {
    if (tier == OHQC_TIER_PUREC) {
        return true;
    }
    if (tier == OHQC_TIER_ARM64) {
        return ohqc_cpu_has_arm64_pmull();
    }
    return false;
}

bool ohqc_cpu_has_pclmul(void) {
    return false;
}

bool ohqc_cpu_has_avx2(void) {
    return false;
}

bool ohqc_cpu_has_avx512(void) {
    return false;
}

#else
typedef int ohqc_cpu_arm64_unused_t;
#endif
