/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#include "ohqc_internal.h"

#if defined(OHQC_PUREC_ONLY) || defined(OHQC_FORCE_PORTABLE) || \
    (!defined(__x86_64__) && !defined(_M_X64) && !defined(__aarch64__) && !defined(__arm64__) && !defined(_M_ARM64))

ohqc_tier_t ohqc_detect_hardware_tier(void) {
    return OHQC_TIER_PUREC;
}

bool ohqc_check_tier_supported(ohqc_tier_t tier) {
    return tier == OHQC_TIER_PUREC;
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

bool ohqc_cpu_has_arm64_pmull(void) {
    return false;
}

#else
typedef int ohqc_cpu_other_unused_t;
#endif
