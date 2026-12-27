/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#include "ohqc_internal.h"

#if defined(OHQC_PUREC_ONLY) || defined(OHQC_FORCE_PORTABLE) || \
    (!defined(__x86_64__) && !defined(_M_X64) && !defined(__aarch64__) && !defined(__arm64__) && !defined(_M_ARM64))

void ohqc_dispatch_origami_permute512(uint64_t state[8]) {
    ohqc_origami_permute512_purec(state);
}

void ohqc_dispatch_origami_absorb_blocks(
    uint64_t state[8], const uint8_t *blocks, size_t n_blocks) {
    ohqc_origami_absorb_blocks_purec(state, blocks, n_blocks);
}

void ohqc_dispatch_origami_counter_xor(
    const uint64_t base_state[8], uint8_t *dst, uint64_t start_ctr, size_t n_blocks) {
    ohqc_origami_counter_xor_purec(base_state, dst, start_ctr, n_blocks);
}

void ohqc_dispatch_scatter_support(
    uint64_t *words_out, size_t w_count,
    const uint32_t *w_idx, const uint64_t *bit_masks, size_t omega) {
    ohqc_scatter_support_purec(words_out, 0U, w_count, w_idx, bit_masks, omega);
}

void ohqc_dispatch_poly_mul_mod(
    uint64_t *out, const uint64_t *a, const uint64_t *b, size_t w_count, size_t n_bits) {
    ohqc_poly_mul_mod_purec(out, a, b, w_count, n_bits);
}

void ohqc_dispatch_fht128_decode(
    uint8_t *rx_out, uint16_t *margins_out, const uint64_t *v_words, size_t n1, size_t m_dup) {
    ohqc_fht128_decode_purec(rx_out, margins_out, v_words, n1, m_dup);
}

void ohqc_dispatch_rs_encode(
    uint8_t *cw_out, const uint8_t *msg, size_t n1, size_t k, size_t delta, const uint8_t *gen_poly) {
    ohqc_rs_encode_purec(cw_out, msg, n1, k, delta, gen_poly);
}

uint32_t ohqc_dispatch_rs_decode_ct(
    uint8_t *msg_out, const uint8_t *rx, size_t n1, size_t k, size_t delta) {
    return ohqc_rs_decode_ct_purec(msg_out, rx, n1, k, delta);
}

uint32_t ohqc_dispatch_gmd_rs_decode_ct(
    uint8_t *mp_out, const uint8_t *rx, const uint16_t *margins,
    const uint64_t *w_words, size_t n1, size_t k, size_t delta,
    size_t m_dup, const uint8_t *gen_poly) {
    return ohqc_gmd_rs_decode_ct_purec(
        mp_out, rx, margins, w_words, n1, k, delta, m_dup, gen_poly);
}

void ohqc_dispatch_keccak_f1600(uint64_t state[25]) {
    ohqc_keccak_f1600_purec(state);
}

#else
typedef int ohqc_other_unused_t;
#endif
