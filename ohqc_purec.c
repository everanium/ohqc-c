/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#if !defined(_WIN32)
#ifndef _DEFAULT_SOURCE
#define _DEFAULT_SOURCE 1 /* NOLINT(bugprone-reserved-identifier,cert-dcl37-c,cert-dcl51-cpp) */
#endif
#ifndef _BSD_SOURCE
#define _BSD_SOURCE 1 /* NOLINT(bugprone-reserved-identifier,cert-dcl37-c,cert-dcl51-cpp) */
#endif
#ifndef _DARWIN_C_SOURCE
#define _DARWIN_C_SOURCE 1 /* NOLINT(bugprone-reserved-identifier,cert-dcl37-c,cert-dcl51-cpp) */
#endif
#ifndef _POSIX_C_SOURCE
#define _POSIX_C_SOURCE 200809L /* NOLINT(bugprone-reserved-identifier,cert-dcl37-c,cert-dcl51-cpp) */
#endif
#endif

#include "ohqc_internal.h"
#include <stdlib.h>
#include <string.h>

#if defined(_WIN32)
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#include <bcrypt.h>
#if defined(_MSC_VER)
#pragma comment(lib, "bcrypt.lib")
#endif
#elif defined(__APPLE__) || defined(__FreeBSD__) || defined(__OpenBSD__) || defined(__NetBSD__)
/* arc4random_buf declared via <stdlib.h> */
#else
#include <errno.h>
#include <fcntl.h>
#include <unistd.h>
#if defined(__linux__) && defined(__has_include)
#if __has_include(<sys/random.h>)
#include <sys/random.h>
#define OHQC_HAS_SYS_RANDOM 1
#endif
#endif
#endif

/* =========================================================================
 * 1. Cross-Platform OS CSPRNG
 * ========================================================================= */

int ohqc_randombytes(uint8_t *buf, size_t len) {
    if (len == 0U) {
        return 0;
    }
    if (buf == NULL) {
        return -1;
    }
#if defined(_WIN32)
    {
        size_t off = 0U;
        while (off < len) {
            size_t rem = len - off;
            ULONG chunk = (rem > 0x40000000U) ? 0x40000000UL : (ULONG)rem;
            NTSTATUS st = BCryptGenRandom(NULL, buf + off, chunk, BCRYPT_USE_SYSTEM_PREFERRED_RNG);
            if (st < 0) {
                ohqc_secure_wipe(buf, len);
                return -1;
            }
            off += (size_t)chunk;
        }
        return 0;
    }
#elif defined(__APPLE__) || defined(__FreeBSD__) || defined(__OpenBSD__) || defined(__NetBSD__)
    arc4random_buf(buf, len);
    return 0;
#else
    {
        size_t off = 0U;
#if defined(OHQC_HAS_SYS_RANDOM)
        while (off < len) {
            ssize_t got = getrandom(buf + off, len - off, 0U);
            if (got > 0) {
                off += (size_t)got;
            } else if (got < 0 && errno == EINTR) {
                continue;
            } else {
                break;
            }
        }
        if (off == len) {
            return 0;
        }
#endif
        {
            int fd = open("/dev/urandom", O_RDONLY); /* Flawfinder: ignore */
            if (fd < 0) {
                ohqc_secure_wipe(buf, len);
                return -1;
            }
            while (off < len) {
                ssize_t got = read(fd, buf + off, len - off); /* Flawfinder: ignore */
                if (got > 0) {
                    off += (size_t)got;
                } else if (got < 0 && errno == EINTR) {
                    continue;
                } else {
                    (void)close(fd);
                    ohqc_secure_wipe(buf, len);
                    return -1;
                }
            }
            (void)close(fd);
            return 0;
        }
    }
#endif
}

/* =========================================================================
 * 2. Portable Keccak-f[1600] & Incremental SHAKE256 Sponge
 * ========================================================================= */

void ohqc_keccak_f1600_purec(uint64_t state[25]) {
    static const uint8_t pi_lane[24] = {
        10U,  7U, 11U, 17U, 18U,  3U,  5U, 16U,
         8U, 21U, 24U,  4U, 15U, 23U, 19U, 13U,
        12U,  2U, 20U, 14U, 22U,  9U,  6U,  1U
    };
    static const uint8_t rho_rot[24] = {
         1U,  3U,  6U, 10U, 15U, 21U, 28U, 36U,
        45U, 55U,  2U, 14U, 27U, 41U, 56U,  8U,
        25U, 43U, 62U, 18U, 39U, 61U, 20U, 44U
    };

    static const uint8_t mod5[10] = {0U, 1U, 2U, 3U, 4U, 0U, 1U, 2U, 3U, 4U};
    uint64_t bc[5];
    uint64_t t;
    size_t rnd, i, j;

    for (rnd = 0U; rnd < 24U; rnd++) {
        /* Theta */
        for (i = 0U; i < 5U; i++) {
            bc[i] = state[i] ^ state[i + 5U] ^ state[i + 10U] ^ state[i + 15U] ^ state[i + 20U];
        }
        for (i = 0U; i < 5U; i++) {
            t = bc[mod5[i + 4U]] ^ ohqc_rotl64(bc[mod5[i + 1U]], 1U);
            for (j = 0U; j < 25U; j += 5U) {
                state[j + i] ^= t;
            }
        }

        /* Rho and Pi */
        t = state[1U];
        for (i = 0U; i < 24U; i++) {
            size_t dst = (size_t)pi_lane[i];
            uint64_t next = state[dst];
            state[dst] = ohqc_rotl64(t, (unsigned int)rho_rot[i]);
            t = next;
        }

        /* Chi */
        for (j = 0U; j < 25U; j += 5U) {
            for (i = 0U; i < 5U; i++) {
                bc[i] = state[j + i];
            }
            for (i = 0U; i < 5U; i++) {
                state[j + i] ^= (~bc[mod5[i + 1U]]) & bc[mod5[i + 2U]];
            }
        }

        /* Iota */
        state[0U] ^= ohqc_keccak_rc[rnd];
    }

    ohqc_secure_wipe(bc, sizeof(bc));
    t = 0ULL;
#if defined(__GNUC__) || defined(__clang__)
    __asm__ __volatile__("" : "+r"(t));
#endif
    (void)t;
}

void ohqc_shake256_init(ohqc_shake256_ctx_t *ctx) {
    memset(ctx, 0, sizeof(*ctx));
}

void ohqc_shake256_absorb(ohqc_shake256_ctx_t *ctx, const uint8_t *in, size_t in_len) {
    size_t off = 0U;
    size_t w;

    if (in_len == 0U || ctx->finalized != 0) {
        return;
    }

    if (ctx->pos > 0U) {
        size_t take = OHQC_SHAKE256_RATE - ctx->pos;
        if (take > in_len) {
            take = in_len;
        }
        memcpy(&ctx->buf[ctx->pos], in, take);
        ctx->pos += take;
        off += take;
        if (ctx->pos == OHQC_SHAKE256_RATE) {
            for (w = 0U; w < OHQC_SHAKE256_RATE / 8U; w++) {
                ctx->state[w] ^= ohqc_load_le64(&ctx->buf[w * 8U]);
            }
            ohqc_dispatch_keccak_f1600(ctx->state);
            ctx->pos = 0U;
        }
    }

    while (off + OHQC_SHAKE256_RATE <= in_len) {
        for (w = 0U; w < OHQC_SHAKE256_RATE / 8U; w++) {
            ctx->state[w] ^= ohqc_load_le64(&in[off + w * 8U]);
        }
        ohqc_dispatch_keccak_f1600(ctx->state);
        off += OHQC_SHAKE256_RATE;
    }

    if (off < in_len) {
        size_t rem = in_len - off;
        memcpy(ctx->buf, &in[off], rem);
        ctx->pos = rem;
    }
}

void ohqc_shake256_finalize(ohqc_shake256_ctx_t *ctx) {
    size_t w;
    if (ctx->finalized != 0) {
        return;
    }
    memset(&ctx->buf[ctx->pos], 0, OHQC_SHAKE256_RATE - ctx->pos);
    ctx->buf[ctx->pos] ^= 0x1FU;
    ctx->buf[OHQC_SHAKE256_RATE - 1U] ^= 0x80U;

    for (w = 0U; w < OHQC_SHAKE256_RATE / 8U; w++) {
        ctx->state[w] ^= ohqc_load_le64(&ctx->buf[w * 8U]);
    }
    ohqc_dispatch_keccak_f1600(ctx->state);
    for (w = 0U; w < OHQC_SHAKE256_RATE / 8U; w++) {
        ohqc_store_le64(&ctx->buf[w * 8U], ctx->state[w]);
    }
    ctx->pos = 0U;
    ctx->finalized = 1;
}

void ohqc_shake256_squeeze(ohqc_shake256_ctx_t *ctx, uint8_t *out, size_t out_len) {
    size_t off = 0U;
    size_t w;

    if (ctx->finalized == 0) {
        ohqc_shake256_finalize(ctx);
    }
    while (off < out_len) {
        size_t avail = OHQC_SHAKE256_RATE - ctx->pos;
        size_t rem = out_len - off;
        size_t take = (avail < rem) ? avail : rem;
        if (take > 0U) {
            memcpy(&out[off], &ctx->buf[ctx->pos], take);
            ctx->pos += take;
            off += take;
        }
        if (off < out_len && ctx->pos == OHQC_SHAKE256_RATE) {
            ohqc_dispatch_keccak_f1600(ctx->state);
            for (w = 0U; w < OHQC_SHAKE256_RATE / 8U; w++) {
                ohqc_store_le64(&ctx->buf[w * 8U], ctx->state[w]);
            }
            ctx->pos = 0U;
        }
    }
}

void ohqc_shake256_zeroize(ohqc_shake256_ctx_t *ctx) {
    ohqc_secure_wipe(ctx, sizeof(*ctx));
}

void ohqc_shake256(uint8_t *out, size_t out_len, const uint8_t *in, size_t in_len) {
    ohqc_shake256_ctx_t ctx;
    ohqc_shake256_init(&ctx);
    ohqc_shake256_absorb(&ctx, in, in_len);
    ohqc_shake256_finalize(&ctx);
    ohqc_shake256_squeeze(&ctx, out, out_len);
    ohqc_shake256_zeroize(&ctx);
}

/* =========================================================================
 * 3. Origami-512 Permutation, Inverse, OrigamiDerive, and OrigamiAONT
 * ========================================================================= */

#define OHQC_ORIGAMI_ROUNDS 16U
#define OHQC_AONT_DOM0      0x4F485143414F4E54ULL /* "OHQCAONT" */
#define OHQC_AONT_DOM1      0x56312D42494A4543ULL /* "V1-BIJEC" */

static const unsigned int g_lane_rot[8] = {0U, 11U, 23U, 37U, 7U, 19U, 31U, 43U};
static const unsigned int g_arx_rot0[4] = {13U, 29U, 41U, 53U};
static const unsigned int g_arx_rot1[4] = {17U, 31U, 47U, 59U};
static const unsigned int g_arx_rot2[4] = {19U, 37U, 43U, 61U};

static inline uint64_t tstep64(uint64_t x, uint64_t c) {
    uint64_t x2 = x * x;
    return x + (x2 | c);
}

static inline uint64_t tstep64_inv(uint64_t y, uint64_t c) {
    uint64_t x = 0ULL;
    unsigned int k;
    for (k = 0U; k < 64U; k++) {
        uint64_t x2 = x * x;
        x = y - (x2 | c);
    }
    return x;
}

static inline void pair_hyperplane_crease(uint64_t *a, uint64_t *b, uint64_t tau_pair) {
    uint64_t s = *a + *b;
    uint64_t swap_mask = 0ULL - ohqc_ct_lt64(s, tau_pair);
    uint64_t d = swap_mask & (*a ^ *b);
    *a ^= d;
    *b ^= d;
}

void ohqc_origami_permute512_purec(uint64_t state[8]) {
    size_t r, i, j;

    for (r = 0U; r < OHQC_ORIGAMI_ROUNDS; r++) {
        size_t base = r * 8U;
        for (i = 0U; i < 8U; i++) {
            uint64_t x = state[i] ^ ohqc_round_const[base + i];
            x = tstep64(x, ohqc_tstep_const[base + i]);
            x = ohqc_rotl64(ohqc_bitrev64(x), g_lane_rot[i]);
            state[i] = ohqc_fold1d(x, ohqc_tau_1d[base + i]);
        }
        for (j = 0U; j < 4U; j++) {
            pair_hyperplane_crease(&state[2U * j], &state[2U * j + 1U], ohqc_tau_pair[r]);
        }
        for (j = 0U; j < 4U; j++) {
            state[2U * j] += state[2U * j + 1U];
            state[2U * j + 1U] = ohqc_rotl64(state[2U * j + 1U], g_arx_rot0[j]) ^ state[2U * j];
        }
        for (j = 0U; j < 2U; j++) {
            state[4U * j + 0U] += state[4U * j + 2U];
            state[4U * j + 2U] = ohqc_rotl64(state[4U * j + 2U], g_arx_rot1[2U * j]) ^ state[4U * j + 0U];
            state[4U * j + 1U] += state[4U * j + 3U];
            state[4U * j + 3U] = ohqc_rotl64(state[4U * j + 3U], g_arx_rot1[2U * j + 1U]) ^ state[4U * j + 1U];
        }
        for (j = 0U; j < 4U; j++) {
            state[j] += state[j + 4U];
            state[j + 4U] = ohqc_rotl64(state[j + 4U], g_arx_rot2[j]) ^ state[j];
        }
    }
}

static OHQC_NOINLINE OHQC_NO_STACK_PROTECTOR void ohqc_wipe_small_stack_noinline(void) {
    uint64_t frame[1024];
#if defined(__GNUC__) || defined(__clang__)
    const void *fp = __builtin_frame_address(0);
    memset(frame, 0, sizeof(frame));
    __asm__ __volatile__("" : : "r"(frame), "r"(fp) : "memory");
#else
    ohqc_secure_wipe(frame, sizeof(frame));
#endif
}

static OHQC_ALWAYS_INLINE void ohqc_wipe_small_stack(void) {
    ohqc_clobber_scratch_regs();
    ohqc_wipe_small_stack_noinline();
    ohqc_compiler_barrier();
}

void ohqc_origami_absorb_blocks_purec(
    uint64_t state[8], const uint8_t *blocks, size_t n_blocks) {
    size_t b;
    for (b = 0U; b < n_blocks; b++) {
        const uint8_t *blk = &blocks[b * 32U];
        state[0] ^= ohqc_load_le64(&blk[0U]);
        state[1] ^= ohqc_load_le64(&blk[8U]);
        state[2] ^= ohqc_load_le64(&blk[16U]);
        state[3] ^= ohqc_load_le64(&blk[24U]);
        ohqc_origami_permute512_purec(state);
    }
}

void ohqc_origami_counter_xor_purec(
    const uint64_t base_state[8], uint8_t *dst, uint64_t start_ctr, size_t n_blocks) {
    uint64_t blk[8];
    size_t b, w;
    for (b = 0U; b < n_blocks; b++) {
        uint64_t ctr = start_ctr + (uint64_t)b;
        uint8_t *d = &dst[b * 32U];
        for (w = 0U; w < 8U; w++) {
            blk[w] = base_state[w];
        }
        blk[4] ^= ctr;
        blk[5] ^= ohqc_bitrev64(ctr);
        ohqc_origami_permute512_purec(blk);
        for (w = 0U; w < 4U; w++) {
            uint64_t prev = ohqc_load_le64(&d[w * 8U]);
            ohqc_store_le64(&d[w * 8U], prev ^ blk[w]);
        }
    }
    ohqc_secure_wipe(blk, sizeof(blk));
}

static OHQC_NOINLINE void origami_permute512_core(uint64_t state[8]) {
    ohqc_dispatch_origami_permute512(state);
}

void ohqc_origami_permute512(uint64_t state[8]) {
    if (state == NULL) {
        return;
    }
    origami_permute512_core(state);
    ohqc_wipe_small_stack();
    ohqc_clobber_scratch_regs();
}

static OHQC_NOINLINE void origami_permute512_inv_core(uint64_t state[8]) {
    size_t r_rev, i, j;

    for (r_rev = 0U; r_rev < OHQC_ORIGAMI_ROUNDS; r_rev++) {
        size_t r = (OHQC_ORIGAMI_ROUNDS - 1U) - r_rev;
        size_t base = r * 8U;

        for (j = 0U; j < 4U; j++) {
            state[j + 4U] = ohqc_rotr64(state[j + 4U] ^ state[j], g_arx_rot2[j]);
            state[j] -= state[j + 4U];
        }
        for (j = 0U; j < 2U; j++) {
            state[4U * j + 3U] = ohqc_rotr64(state[4U * j + 3U] ^ state[4U * j + 1U], g_arx_rot1[2U * j + 1U]);
            state[4U * j + 1U] -= state[4U * j + 3U];
            state[4U * j + 2U] = ohqc_rotr64(state[4U * j + 2U] ^ state[4U * j + 0U], g_arx_rot1[2U * j]);
            state[4U * j + 0U] -= state[4U * j + 2U];
        }
        for (j = 0U; j < 4U; j++) {
            state[2U * j + 1U] = ohqc_rotr64(state[2U * j + 1U] ^ state[2U * j], g_arx_rot0[j]);
            state[2U * j] -= state[2U * j + 1U];
        }
        for (j = 0U; j < 4U; j++) {
            pair_hyperplane_crease(&state[2U * j], &state[2U * j + 1U], ohqc_tau_pair[r]);
        }
        for (i = 0U; i < 8U; i++) {
            uint64_t x = ohqc_fold1d(state[i], ohqc_tau_1d[base + i]);
            x = ohqc_bitrev64(ohqc_rotr64(x, g_lane_rot[i]));
            x = tstep64_inv(x, ohqc_tstep_const[base + i]);
            state[i] = x ^ ohqc_round_const[base + i];
        }
    }
}

void ohqc_origami_permute512_inv(uint64_t state[8]) {
    if (state == NULL) {
        return;
    }
    origami_permute512_inv_core(state);
    ohqc_wipe_small_stack();
    ohqc_clobber_scratch_regs();
}

typedef struct {
    uint64_t st[8];
    uint8_t buf[32];
    size_t pos;
} origami_sponge256_t;

static void origami_sponge_absorb(origami_sponge256_t *sp, const uint8_t *in, size_t len) {
    size_t off = 0U;

    if (len == 0U) {
        return;
    }
    if (sp->pos > 0U && sp->pos < 32U) {
        size_t take = 32U - sp->pos;
        if (take > len) {
            take = len;
        }
        memcpy(&sp->buf[sp->pos], in, take);
        sp->pos += take;
        off += take;
        if (sp->pos == 32U) {
            ohqc_dispatch_origami_absorb_blocks(sp->st, sp->buf, 1U);
            sp->pos = 0U;
        }
    }
    if (off + 32U <= len) {
        size_t n_blk = (len - off) >> 5U;
        ohqc_dispatch_origami_absorb_blocks(sp->st, &in[off], n_blk);
        off += n_blk << 5U;
    }
    if (off < len) {
        size_t rem = len - off;
        memcpy(sp->buf, &in[off], rem);
        sp->pos = rem;
    }
}

typedef struct {
    const uint8_t *ptr;
    size_t len;
} byte_span_t;

static OHQC_NOINLINE int origami_derive_spans(
    uint8_t *out, size_t out_len,
    const uint8_t *dom, size_t dom_len,
    const uint8_t *seed, size_t seed_len,
    const byte_span_t *ctx_spans, size_t num_ctx_spans) {
    static const uint8_t shake_prefix[] = "OHQC-v1-SHAKE";
    ohqc_shake256_ctx_t sctx;
    origami_sponge256_t sp;
    uint8_t dom_len_b;
    uint8_t le_seed_len[4];
    uint8_t le_ctx_len[4];
    size_t total_ctx_len = 0U;
    size_t s_idx, w, full_blocks, tail_bytes;

    if (dom == NULL || dom_len > 255U) {
        return -1;
    }
    if ((out_len > 0U && out == NULL) || (seed_len > 0U && seed == NULL)) {
        return -1;
    }
    for (s_idx = 0U; s_idx < num_ctx_spans; s_idx++) {
        if (ctx_spans[s_idx].len > 0U && ctx_spans[s_idx].ptr == NULL) {
            return -1;
        }
        if (total_ctx_len > (size_t)0xFFFFFFFFUL - ctx_spans[s_idx].len) {
            return -1;
        }
        total_ctx_len += ctx_spans[s_idx].len;
    }
    if (seed_len > (size_t)0xFFFFFFFFUL) {
        return -1;
    }

    dom_len_b = (uint8_t)dom_len;
    ohqc_store_le32(le_seed_len, (uint32_t)seed_len);
    ohqc_store_le32(le_ctx_len, (uint32_t)total_ctx_len);

    /* 1. SHAKE256 stream over ("OHQC-v1-SHAKE" || transcript) */
    ohqc_shake256_init(&sctx);
    ohqc_shake256_absorb(&sctx, shake_prefix, sizeof(shake_prefix) - 1U);
    ohqc_shake256_absorb(&sctx, &dom_len_b, 1U);
    ohqc_shake256_absorb(&sctx, dom, dom_len);
    ohqc_shake256_absorb(&sctx, le_seed_len, 4U);
    ohqc_shake256_absorb(&sctx, seed, seed_len);
    ohqc_shake256_absorb(&sctx, le_ctx_len, 4U);
    for (s_idx = 0U; s_idx < num_ctx_spans; s_idx++) {
        ohqc_shake256_absorb(&sctx, ctx_spans[s_idx].ptr, ctx_spans[s_idx].len);
    }
    ohqc_shake256_finalize(&sctx);
    if (out_len > 0U) {
        ohqc_shake256_squeeze(&sctx, out, out_len);
    }
    ohqc_shake256_zeroize(&sctx);

    /* 2. Coupled Origami-512 sponge + counter stream */
    memset(&sp, 0, sizeof(sp));
    sp.st[0] = 0x4F4851432D4F5249ULL; /* "OHQC-ORI" */
    sp.st[1] = 0x47414D492D535452ULL; /* "GAMI-STR" */
    sp.st[2] = (uint64_t)dom_len;
    sp.st[3] = (uint64_t)seed_len ^ (((uint64_t)total_ctx_len & 0xFFFFFFFFULL) << 32U);
    sp.st[4] = 0x243F6A8885A308D3ULL;
    sp.st[5] = 0x13198A2E03707344ULL;
    sp.st[6] = 0xA4093822299F31D0ULL;
    sp.st[7] = 0x082EFA98EC4E6C89ULL;
    ohqc_dispatch_origami_permute512(sp.st);

    origami_sponge_absorb(&sp, &dom_len_b, 1U);
    origami_sponge_absorb(&sp, dom, dom_len);
    origami_sponge_absorb(&sp, le_seed_len, 4U);
    origami_sponge_absorb(&sp, seed, seed_len);
    origami_sponge_absorb(&sp, le_ctx_len, 4U);
    for (s_idx = 0U; s_idx < num_ctx_spans; s_idx++) {
        origami_sponge_absorb(&sp, ctx_spans[s_idx].ptr, ctx_spans[s_idx].len);
    }

    sp.pos &= 31U;
    memset(&sp.buf[sp.pos], 0, 32U - sp.pos);
    sp.buf[sp.pos] = 0x80U;
    for (w = 0U; w < 4U; w++) {
        sp.st[w] ^= ohqc_load_le64(&sp.buf[w * 8U]);
    }
    sp.st[4] ^= 0x8000000000000001ULL ^ (uint64_t)out_len;
    ohqc_dispatch_origami_permute512(sp.st);

    full_blocks = out_len >> 5U;
    tail_bytes = out_len & 31U;
    if (full_blocks > 0U) {
        ohqc_dispatch_origami_counter_xor(sp.st, out, 0ULL, full_blocks);
    }
    if (tail_bytes > 0U) {
        uint8_t blk_bytes[32];
        size_t dst_off = full_blocks * 32U;
        size_t b;
        memset(blk_bytes, 0, sizeof(blk_bytes));
        ohqc_dispatch_origami_counter_xor(sp.st, blk_bytes, (uint64_t)full_blocks, 1U);
        for (b = 0U; b < tail_bytes; b++) {
            out[dst_off + b] ^= blk_bytes[b];
        }
        ohqc_secure_wipe(blk_bytes, sizeof(blk_bytes));
    }

    ohqc_secure_wipe(&sp, sizeof(sp));
    return 0;
}

static OHQC_NOINLINE int origami_derive_core(
    uint8_t *out, size_t out_len,
    const char *domain_tag,
    const uint8_t *seed, size_t seed_len,
    const uint8_t *ctx, size_t ctx_len) {
    byte_span_t span;
    size_t dom_len;
    if (domain_tag == NULL) {
        return -1;
    }
    dom_len = strlen(domain_tag); /* Flawfinder: ignore */
    span.ptr = ctx;
    span.len = ctx_len;
    return origami_derive_spans(
        out, out_len,
        (const uint8_t *)domain_tag, dom_len,
        seed, seed_len,
        &span, (ctx_len > 0U || ctx != NULL) ? 1U : 0U);
}

int ohqc_origami_derive(
    uint8_t *out, size_t out_len,
    const char *domain_tag,
    const uint8_t *seed, size_t seed_len,
    const uint8_t *ctx, size_t ctx_len) {
    int rc = origami_derive_core(out, out_len, domain_tag, seed, seed_len, ctx, ctx_len);
    ohqc_wipe_small_stack();
    ohqc_clobber_scratch_regs();
    return rc;
}

static void derive_aont_keys(
    uint64_t k_out[4], uint64_t m_out[4],
    const uint8_t *param_tag, size_t param_tag_len,
    const uint8_t pk_digest[OHQC_PK_DIGEST_SIZE],
    const uint8_t salt[OHQC_SALT_SIZE]) {
    static const uint8_t prefix[] = "OHQC-v1-AONT";
    ohqc_shake256_ctx_t ctx;
    uint8_t km[64];
    size_t i;

    ohqc_shake256_init(&ctx);
    ohqc_shake256_absorb(&ctx, prefix, sizeof(prefix) - 1U);
    ohqc_shake256_absorb(&ctx, param_tag, param_tag_len);
    ohqc_shake256_absorb(&ctx, pk_digest, OHQC_PK_DIGEST_SIZE);
    ohqc_shake256_absorb(&ctx, salt, OHQC_SALT_SIZE);
    ohqc_shake256_finalize(&ctx);
    ohqc_shake256_squeeze(&ctx, km, sizeof(km));
    ohqc_shake256_zeroize(&ctx);

    for (i = 0U; i < 4U; i++) {
        k_out[i] = ohqc_load_le64(&km[i * 8U]);
        m_out[i] = ohqc_load_le64(&km[32U + i * 8U]);
    }
    ohqc_secure_wipe(km, sizeof(km));
}

static OHQC_NOINLINE int origami_aont_core(
    uint8_t *out,
    const uint8_t *m, size_t m_len,
    const char *param_tag,
    const uint8_t pk_digest[OHQC_PK_DIGEST_SIZE],
    const uint8_t salt[OHQC_SALT_SIZE]) {
    uint64_t k_key[4], m_key[4], w[4], res[4], st[8];
    size_t k_words, i, rnd;

    if (out == NULL || m == NULL || param_tag == NULL || pk_digest == NULL || salt == NULL) {
        return -1;
    }
    if (m_len != 16U && m_len != 24U && m_len != 32U) {
        return -1;
    }
    k_words = m_len >> 3U;
    for (i = 0U; i < k_words; i++) {
        w[i] = ohqc_load_le64(&m[i * 8U]);
    }

    derive_aont_keys(k_key, m_key, (const uint8_t *)param_tag, strlen(param_tag), pk_digest, salt); /* Flawfinder: ignore */

    if (k_words == 2U) {
        uint64_t l = w[0] + k_key[0];
        uint64_t r = w[1] + k_key[1];
        for (rnd = 0U; rnd < 8U; rnd++) {
            uint64_t f, nl, nr;
            st[0] = r;
            st[1] = k_key[0];
            st[2] = k_key[1];
            st[3] = k_key[2];
            st[4] = k_key[3];
            st[5] = m_key[0] ^ m_key[1];
            st[6] = OHQC_AONT_DOM0 ^ 128ULL ^ (uint64_t)rnd;
            st[7] = OHQC_AONT_DOM1 ^ ohqc_bitrev64((uint64_t)rnd);
            ohqc_dispatch_origami_permute512(st);
            f = st[0] ^ st[4];
            nl = r;
            nr = ((rnd & 1U) == 0U) ? (l + f) : (l ^ f);
            l = nl;
            r = nr;
        }
        res[0] = ohqc_fold1d(l ^ m_key[0], ohqc_aont_tau[0]);
        res[1] = ohqc_fold1d(r ^ m_key[1], ohqc_aont_tau[1]);
    } else if (k_words == 3U) {
        uint64_t w0 = w[0] + k_key[0];
        uint64_t w1 = w[1] + k_key[1];
        uint64_t w2 = w[2] + k_key[2];
        for (rnd = 0U; rnd < 12U; rnd++) {
            uint64_t f, nw2;
            st[0] = w1;
            st[1] = w2;
            st[2] = k_key[0];
            st[3] = k_key[1];
            st[4] = k_key[2];
            st[5] = k_key[3];
            st[6] = OHQC_AONT_DOM0 ^ 192ULL ^ (uint64_t)rnd;
            st[7] = OHQC_AONT_DOM1 ^ ohqc_bitrev64((uint64_t)rnd);
            ohqc_dispatch_origami_permute512(st);
            f = st[0] ^ st[4];
            nw2 = ((rnd & 1U) == 0U) ? (w0 + f) : (w0 ^ f);
            w0 = w1;
            w1 = w2;
            w2 = nw2;
        }
        res[0] = ohqc_fold1d(w0 ^ m_key[0], ohqc_aont_tau[0]);
        res[1] = ohqc_fold1d(w1 ^ m_key[1], ohqc_aont_tau[1]);
        res[2] = ohqc_fold1d(w2 ^ m_key[2], ohqc_aont_tau[2]);
    } else {
        uint64_t l0 = w[0] + k_key[0];
        uint64_t l1 = w[1] + k_key[1];
        uint64_t r0 = w[2] + k_key[2];
        uint64_t r1 = w[3] + k_key[3];
        for (rnd = 0U; rnd < 8U; rnd++) {
            uint64_t f0, f1, nl0, nl1;
            st[0] = r0;
            st[1] = r1;
            st[2] = k_key[0];
            st[3] = k_key[1];
            st[4] = k_key[2];
            st[5] = k_key[3];
            st[6] = OHQC_AONT_DOM0 ^ 256ULL ^ (uint64_t)rnd;
            st[7] = OHQC_AONT_DOM1 ^ ohqc_bitrev64((uint64_t)rnd);
            ohqc_dispatch_origami_permute512(st);
            f0 = st[0] ^ st[4];
            f1 = st[1] ^ st[5];
            nl0 = r0;
            nl1 = r1;
            r0 = l0 + f0;
            r1 = l1 ^ f1;
            l0 = nl0;
            l1 = nl1;
        }
        res[0] = ohqc_fold1d(l0 ^ m_key[0], ohqc_aont_tau[0]);
        res[1] = ohqc_fold1d(l1 ^ m_key[1], ohqc_aont_tau[1]);
        res[2] = ohqc_fold1d(r0 ^ m_key[2], ohqc_aont_tau[2]);
        res[3] = ohqc_fold1d(r1 ^ m_key[3], ohqc_aont_tau[3]);
    }

    for (i = 0U; i < k_words; i++) {
        ohqc_store_le64(&out[i * 8U], res[i]);
    }
    ohqc_secure_wipe(k_key, sizeof(k_key));
    ohqc_secure_wipe(m_key, sizeof(m_key));
    ohqc_secure_wipe(w, sizeof(w));
    ohqc_secure_wipe(res, sizeof(res));
    ohqc_secure_wipe(st, sizeof(st));
    return 0;
}

int ohqc_origami_aont(
    uint8_t *out,
    const uint8_t *m, size_t m_len,
    const char *param_tag,
    const uint8_t pk_digest[OHQC_PK_DIGEST_SIZE],
    const uint8_t salt[OHQC_SALT_SIZE]) {
    int rc = origami_aont_core(out, m, m_len, param_tag, pk_digest, salt);
    ohqc_wipe_small_stack();
    ohqc_clobber_scratch_regs();
    return rc;
}

static OHQC_NOINLINE int origami_aont_inv_core(
    uint8_t *out,
    const uint8_t *mp, size_t mp_len,
    const char *param_tag,
    const uint8_t pk_digest[OHQC_PK_DIGEST_SIZE],
    const uint8_t salt[OHQC_SALT_SIZE]) {
    uint64_t k_key[4], m_key[4], w[4], res[4], st[8];
    size_t k_words, i, r_rev;

    if (out == NULL || mp == NULL || param_tag == NULL || pk_digest == NULL || salt == NULL) {
        return -1;
    }
    if (mp_len != 16U && mp_len != 24U && mp_len != 32U) {
        return -1;
    }
    k_words = mp_len >> 3U;
    for (i = 0U; i < k_words; i++) {
        w[i] = ohqc_load_le64(&mp[i * 8U]);
    }

    derive_aont_keys(k_key, m_key, (const uint8_t *)param_tag, strlen(param_tag), pk_digest, salt); /* Flawfinder: ignore */

    if (k_words == 2U) {
        uint64_t l = ohqc_fold1d(w[0], ohqc_aont_tau[0]) ^ m_key[0];
        uint64_t r = ohqc_fold1d(w[1], ohqc_aont_tau[1]) ^ m_key[1];
        for (r_rev = 0U; r_rev < 8U; r_rev++) {
            size_t rnd = 7U - r_rev;
            uint64_t f, pl;
            st[0] = l;
            st[1] = k_key[0];
            st[2] = k_key[1];
            st[3] = k_key[2];
            st[4] = k_key[3];
            st[5] = m_key[0] ^ m_key[1];
            st[6] = OHQC_AONT_DOM0 ^ 128ULL ^ (uint64_t)rnd;
            st[7] = OHQC_AONT_DOM1 ^ ohqc_bitrev64((uint64_t)rnd);
            ohqc_dispatch_origami_permute512(st);
            f = st[0] ^ st[4];
            pl = ((rnd & 1U) == 0U) ? (r - f) : (r ^ f);
            r = l;
            l = pl;
        }
        res[0] = l - k_key[0];
        res[1] = r - k_key[1];
    } else if (k_words == 3U) {
        uint64_t w0 = ohqc_fold1d(w[0], ohqc_aont_tau[0]) ^ m_key[0];
        uint64_t w1 = ohqc_fold1d(w[1], ohqc_aont_tau[1]) ^ m_key[1];
        uint64_t w2 = ohqc_fold1d(w[2], ohqc_aont_tau[2]) ^ m_key[2];
        for (r_rev = 0U; r_rev < 12U; r_rev++) {
            size_t rnd = 11U - r_rev;
            uint64_t f, pw0;
            st[0] = w0;
            st[1] = w1;
            st[2] = k_key[0];
            st[3] = k_key[1];
            st[4] = k_key[2];
            st[5] = k_key[3];
            st[6] = OHQC_AONT_DOM0 ^ 192ULL ^ (uint64_t)rnd;
            st[7] = OHQC_AONT_DOM1 ^ ohqc_bitrev64((uint64_t)rnd);
            ohqc_dispatch_origami_permute512(st);
            f = st[0] ^ st[4];
            pw0 = ((rnd & 1U) == 0U) ? (w2 - f) : (w2 ^ f);
            w2 = w1;
            w1 = w0;
            w0 = pw0;
        }
        res[0] = w0 - k_key[0];
        res[1] = w1 - k_key[1];
        res[2] = w2 - k_key[2];
    } else {
        uint64_t l0 = ohqc_fold1d(w[0], ohqc_aont_tau[0]) ^ m_key[0];
        uint64_t l1 = ohqc_fold1d(w[1], ohqc_aont_tau[1]) ^ m_key[1];
        uint64_t r0 = ohqc_fold1d(w[2], ohqc_aont_tau[2]) ^ m_key[2];
        uint64_t r1 = ohqc_fold1d(w[3], ohqc_aont_tau[3]) ^ m_key[3];
        for (r_rev = 0U; r_rev < 8U; r_rev++) {
            size_t rnd = 7U - r_rev;
            uint64_t f0, f1, pl0, pl1;
            st[0] = l0;
            st[1] = l1;
            st[2] = k_key[0];
            st[3] = k_key[1];
            st[4] = k_key[2];
            st[5] = k_key[3];
            st[6] = OHQC_AONT_DOM0 ^ 256ULL ^ (uint64_t)rnd;
            st[7] = OHQC_AONT_DOM1 ^ ohqc_bitrev64((uint64_t)rnd);
            ohqc_dispatch_origami_permute512(st);
            f0 = st[0] ^ st[4];
            f1 = st[1] ^ st[5];
            pl0 = r0 - f0;
            pl1 = r1 ^ f1;
            r0 = l0;
            r1 = l1;
            l0 = pl0;
            l1 = pl1;
        }
        res[0] = l0 - k_key[0];
        res[1] = l1 - k_key[1];
        res[2] = r0 - k_key[2];
        res[3] = r1 - k_key[3];
    }

    for (i = 0U; i < k_words; i++) {
        ohqc_store_le64(&out[i * 8U], res[i]);
    }
    ohqc_secure_wipe(k_key, sizeof(k_key));
    ohqc_secure_wipe(m_key, sizeof(m_key));
    ohqc_secure_wipe(w, sizeof(w));
    ohqc_secure_wipe(res, sizeof(res));
    ohqc_secure_wipe(st, sizeof(st));
    return 0;
}

int ohqc_origami_aont_inv(
    uint8_t *out,
    const uint8_t *mp, size_t mp_len,
    const char *param_tag,
    const uint8_t pk_digest[OHQC_PK_DIGEST_SIZE],
    const uint8_t salt[OHQC_SALT_SIZE]) {
    int rc = origami_aont_inv_core(out, mp, mp_len, param_tag, pk_digest, salt);
    ohqc_wipe_small_stack();
    ohqc_clobber_scratch_regs();
    return rc;
}

/* =========================================================================
 * 4. Constant-Time GF(2)[X] Carry-Less Multiplication & Overflow-Safe Karatsuba
 * ========================================================================= */

/* Maskless stride-4 32x32 -> 64 carry-less multiply (max nibble sum = 8 < 16). */
static inline uint64_t bmul32_ct(uint32_t x, uint32_t y) {
    uint64_t x0 = (uint64_t)(x & 0x11111111U);
    uint64_t x1 = (uint64_t)(x & 0x22222222U);
    uint64_t x2 = (uint64_t)(x & 0x44444444U);
    uint64_t x3 = (uint64_t)(x & 0x88888888U);
    uint64_t y0 = (uint64_t)(y & 0x11111111U);
    uint64_t y1 = (uint64_t)(y & 0x22222222U);
    uint64_t y2 = (uint64_t)(y & 0x44444444U);
    uint64_t y3 = (uint64_t)(y & 0x88888888U);

    uint64_t z0 = ((x0 * y0) ^ (x1 * y3) ^ (x2 * y2) ^ (x3 * y1)) & 0x1111111111111111ULL;
    uint64_t z1 = ((x0 * y1) ^ (x1 * y0) ^ (x2 * y3) ^ (x3 * y2)) & 0x2222222222222222ULL;
    uint64_t z2 = ((x0 * y2) ^ (x1 * y1) ^ (x2 * y0) ^ (x3 * y3)) & 0x4444444444444444ULL;
    uint64_t z3 = ((x0 * y3) ^ (x1 * y2) ^ (x2 * y1) ^ (x3 * y0)) & 0x8888888888888888ULL;
    return z0 | z1 | z2 | z3;
}

static inline void clmul64_purec(uint64_t a, uint64_t b, uint64_t *lo, uint64_t *hi) {
    uint32_t a0 = (uint32_t)a;
    uint32_t a1 = (uint32_t)(a >> 32U);
    uint32_t b0 = (uint32_t)b;
    uint32_t b1 = (uint32_t)(b >> 32U);
    uint64_t z0 = bmul32_ct(a0, b0);
    uint64_t z2 = bmul32_ct(a1, b1);
    uint64_t z1 = bmul32_ct(a0 ^ a1, b0 ^ b1) ^ z0 ^ z2;
    *lo = z0 ^ (z1 << 32U);
    *hi = z2 ^ (z1 >> 32U);
}

static void poly_mul_schoolbook_ct(uint64_t *c, const uint64_t *a, const uint64_t *b, size_t n) {
    size_t i, j;
    memset(c, 0, 2U * n * sizeof(uint64_t));
    for (i = 0U; i < n; i++) {
        uint64_t ai = a[i];
        for (j = 0U; j < n; j++) {
            uint64_t lo, hi;
            clmul64_purec(ai, b[j], &lo, &hi);
            c[i + j] ^= lo;
            c[i + j + 1U] ^= hi;
        }
    }
}

/* Hierarchical 2-way / 3-way Karatsuba with zero degree growth:
 *   288 -> 3 * 96 -> 3 * (3 * 32) -> 2-way down to 4
 *   576 -> 2 * 288
 *   960 -> 3 * 320 -> 2-way down to 5 */
static void poly_mul_karatsuba_ct( /* NOLINT(misc-no-recursion) */
    uint64_t *c, const uint64_t *a, const uint64_t *b, size_t n, uint64_t *ws) {
    size_t i;

    if (n <= 5U) {
        poly_mul_schoolbook_ct(c, a, b, n);
        return;
    }

    if ((n & 1U) == 0U && n != 288U && n != 96U && n != 960U) {
        /* 2-way Karatsuba: n = 2 * m, uses 4*m words at ws[0..4*m-1] */
        size_t m = n >> 1U;
        uint64_t *sa = ws;
        uint64_t *sb = ws + m;
        uint64_t *p1 = ws + 2U * m;
        uint64_t *sub_ws = ws + 4U * m;

        poly_mul_karatsuba_ct(c, a, b, m, sub_ws);
        poly_mul_karatsuba_ct(c + n, a + m, b + m, m, sub_ws);
        for (i = 0U; i < m; i++) {
            sa[i] = a[i] ^ a[m + i];
            sb[i] = b[i] ^ b[m + i];
        }
        poly_mul_karatsuba_ct(p1, sa, sb, m, sub_ws);
        for (i = 0U; i < n; i++) {
            p1[i] ^= c[i] ^ c[n + i];
        }
        for (i = 0U; i < n; i++) {
            c[m + i] ^= p1[i];
        }
        return;
    }

    /* 3-way Karatsuba: n = 3 * m (960, 288, 96), uses 10*m words at ws[0..10*m-1] */
    {
        size_t m = (size_t)(((uint64_t)n * 0x55555556ULL) >> 32U);
        uint64_t *sa = ws;
        uint64_t *sb = ws + m;
        uint64_t *d0 = ws + 2U * m;
        uint64_t *d1 = ws + 4U * m;
        uint64_t *d2 = ws + 6U * m;
        uint64_t *t  = ws + 8U * m;
        uint64_t *sub_ws = ws + 10U * m;
        const uint64_t *a0 = a;
        const uint64_t *a1 = a + m;
        const uint64_t *a2 = a + 2U * m;
        const uint64_t *b0 = b;
        const uint64_t *b1 = b + m;
        const uint64_t *b2 = b + 2U * m;

        poly_mul_karatsuba_ct(d0, a0, b0, m, sub_ws);
        poly_mul_karatsuba_ct(d1, a1, b1, m, sub_ws);
        poly_mul_karatsuba_ct(d2, a2, b2, m, sub_ws);

        memset(c, 0, 2U * n * sizeof(uint64_t));
        for (i = 0U; i < 2U * m; i++) {
            c[i] ^= d0[i];
            c[4U * m + i] ^= d2[i];
        }

        /* C1 = (a0 ^ a1)*(b0 ^ b1) ^ d0 ^ d1 at offset m */
        for (i = 0U; i < m; i++) {
            sa[i] = a0[i] ^ a1[i];
            sb[i] = b0[i] ^ b1[i];
        }
        poly_mul_karatsuba_ct(t, sa, sb, m, sub_ws);
        for (i = 0U; i < 2U * m; i++) {
            c[m + i] ^= t[i] ^ d0[i] ^ d1[i];
        }

        /* C2 = (a0 ^ a2)*(b0 ^ b2) ^ d0 ^ d2 ^ d1 at offset 2*m */
        for (i = 0U; i < m; i++) {
            sa[i] = a0[i] ^ a2[i];
            sb[i] = b0[i] ^ b2[i];
        }
        poly_mul_karatsuba_ct(t, sa, sb, m, sub_ws);
        for (i = 0U; i < 2U * m; i++) {
            c[2U * m + i] ^= t[i] ^ d0[i] ^ d2[i] ^ d1[i];
        }

        /* C3 = (a1 ^ a2)*(b1 ^ b2) ^ d1 ^ d2 at offset 3*m */
        for (i = 0U; i < m; i++) {
            sa[i] = a1[i] ^ a2[i];
            sb[i] = b1[i] ^ b2[i];
        }
        poly_mul_karatsuba_ct(t, sa, sb, m, sub_ws);
        for (i = 0U; i < 2U * m; i++) {
            c[3U * m + i] ^= t[i] ^ d1[i] ^ d2[i];
        }
    }
}

static OHQC_NOINLINE OHQC_NO_STACK_PROTECTOR void ohqc_wipe_leaf_stack_noinline(void) {
    uint64_t frame[2560];
#if defined(__GNUC__) || defined(__clang__)
    const void *fp = __builtin_frame_address(0);
    memset(frame, 0, sizeof(frame));
    __asm__ __volatile__("" : : "r"(frame), "r"(fp) : "memory");
#else
    ohqc_secure_wipe(frame, sizeof(frame));
#endif
}

static OHQC_ALWAYS_INLINE void ohqc_wipe_leaf_stack(void) {
    ohqc_clobber_scratch_regs();
    ohqc_wipe_leaf_stack_noinline();
    ohqc_compiler_barrier();
}

/* Max padded limb count = 960 (OHQC-5), max workspace = 10*320 + 1240 = 4440 words. */
OHQC_NOINLINE void ohqc_poly_mul_mod_purec(
    uint64_t *out, const uint64_t *a, const uint64_t *b, size_t w_count, size_t n_bits) {
    uint64_t a_pad[960];
    uint64_t b_pad[960];
    uint64_t prod[1920];
    uint64_t ws[4480];
    size_t pad_w;
    size_t ws_words;

    if (out == NULL || a == NULL || b == NULL || w_count == 0U || w_count > 960U) {
        if (out != NULL && w_count > 0U) {
            memset(out, 0, w_count * sizeof(uint64_t));
        }
        return;
    }

    if (w_count <= 288U) {
        pad_w = 288U;
        ws_words = 1408U;
    } else if (w_count <= 576U) {
        pad_w = 576U;
        ws_words = 2560U;
    } else {
        pad_w = 960U;
        ws_words = 4480U;
    }

    memset(a_pad, 0, pad_w * sizeof(uint64_t));
    memset(b_pad, 0, pad_w * sizeof(uint64_t));
    memset(ws, 0, ws_words * sizeof(uint64_t));
    memcpy(a_pad, a, w_count * sizeof(uint64_t));
    memcpy(b_pad, b, w_count * sizeof(uint64_t));

    poly_mul_karatsuba_ct(prod, a_pad, b_pad, pad_w, ws);
    ohqc_poly_reduce_cyclic(out, prod, 2U * w_count, w_count, n_bits);

    ohqc_secure_wipe(a_pad, pad_w * sizeof(uint64_t));
    ohqc_secure_wipe(b_pad, pad_w * sizeof(uint64_t));
    ohqc_secure_wipe(prod, 2U * pad_w * sizeof(uint64_t));
    ohqc_secure_wipe(ws, ws_words * sizeof(uint64_t));
    ohqc_wipe_leaf_stack();
}

/* =========================================================================
 * 5. Constant-Time GF(2^8), Reed-Solomon, and FHT-128 RM(1,7) Codecs
 * ========================================================================= */

static inline uint8_t gf256_mul_ct(uint8_t a, uint8_t b) {
    uint32_t res = 0U;
    uint32_t aa = (uint32_t)a;
    uint32_t bb = (uint32_t)b;
    unsigned int i;
    for (i = 0U; i < 8U; i++) {
        uint32_t b_mask = 0U - (bb & 1U);
        uint32_t hi_mask = 0U - ((aa >> 7U) & 1U);
        res ^= aa & b_mask;
        aa = ((aa << 1U) & 0xFFU) ^ (0x1BU & hi_mask);
        bb >>= 1U;
    }
    return (uint8_t)res;
}

static inline uint8_t gf256_sq_ct(uint8_t a) {
    return gf256_mul_ct(a, a);
}

static inline uint8_t gf256_inv_ct(uint8_t a) {
    uint8_t a2 = gf256_sq_ct(a);
    uint8_t a3 = gf256_mul_ct(a2, a);
    uint8_t a6 = gf256_sq_ct(a3);
    uint8_t a12 = gf256_sq_ct(a6);
    uint8_t a15 = gf256_mul_ct(a12, a3);
    uint8_t a30 = gf256_sq_ct(a15);
    uint8_t a60 = gf256_sq_ct(a30);
    uint8_t a63 = gf256_mul_ct(a60, a3);
    uint8_t a126 = gf256_sq_ct(a63);
    uint8_t a252 = gf256_sq_ct(a126);
    return gf256_mul_ct(a252, a2);
}

uint8_t ohqc_gf256_mul(uint8_t a, uint8_t b) {
    return gf256_mul_ct(a, b);
}

uint8_t ohqc_gf256_inv(uint8_t a) {
    return gf256_inv_ct(a);
}

/* Computes alpha^exp in GF(2^8) where alpha = 0x03 and exp is a PUBLIC index. */
static uint8_t gf256_pow_alpha_pub(size_t exp) {
    uint8_t r = 1U;
    uint8_t base = 0x03U;
    size_t e = exp;
    while (e > 0U) {
        if ((e & 1U) != 0U) {
            r = gf256_mul_ct(r, base);
        }
        base = gf256_sq_ct(base);
        e >>= 1U;
    }
    return r;
}

void ohqc_rs_encode_purec(
    uint8_t *cw_out, const uint8_t *msg,
    size_t n1, size_t k, size_t delta, const uint8_t *gen_poly) {
    uint8_t parity[64];
    uint8_t msg_copy[32];
    size_t red = n1 - k;
    size_t i, j;
    (void)delta;

    if (n1 <= k || red > 60U || k > 32U) {
        return;
    }
    memset(parity, 0, sizeof(parity));
    memcpy(msg_copy, msg, k);

    for (i = 0U; i < k; i++) {
        uint8_t gate = (uint8_t)(msg_copy[k - 1U - i] ^ parity[red - 1U]);
        uint8_t prev = parity[0];
        parity[0] = gf256_mul_ct(gate, gen_poly[0]);
        for (j = 1U; j < red; j++) {
            uint8_t next_prev = parity[j];
            parity[j] = (uint8_t)(prev ^ gf256_mul_ct(gate, gen_poly[j]));
            prev = next_prev;
        }
    }

    memcpy(cw_out, parity, red);
    memcpy(cw_out + red, msg_copy, k);
    ohqc_secure_wipe(parity, sizeof(parity));
    ohqc_secure_wipe(msg_copy, sizeof(msg_copy));
}

uint32_t ohqc_rs_decode_ct_purec(
    uint8_t *msg_out, const uint8_t *rx, size_t n1, size_t k, size_t delta) {
    uint8_t syn[60];
    uint8_t c_poly[60];
    uint8_t b_poly[60];
    uint8_t t_poly[60];
    uint8_t omega[32];
    uint8_t corr[96];
    size_t two_d = 2U * delta;
    uint32_t l_deg = 0U;
    uint8_t b_val = 1U;
    uint32_t deg_ok, roots_found = 0U, den_zero = 0U;
    uint8_t syn_re = 0U;
    uint32_t syn_ok, diff_l, cnt_ok, den_ok, ok;
    size_t j, u, n, i, t;

    memset(syn, 0, sizeof(syn));
    memset(c_poly, 0, sizeof(c_poly));
    memset(b_poly, 0, sizeof(b_poly));
    memset(omega, 0, sizeof(omega));
    memcpy(corr, rx, n1);
    c_poly[0] = 1U;
    b_poly[0] = 1U;

    /* 1. Syndromes */
    for (j = 0U; j < two_d; j++) {
        uint8_t aj = gf256_pow_alpha_pub(j + 1U);
        uint8_t acc = 0U;
        for (u = n1; u > 0U; u--) {
            acc = (uint8_t)(gf256_mul_ct(acc, aj) ^ rx[u - 1U]);
        }
        syn[j] = acc;
    }

    /* 2. Constant-time Berlekamp-Massey */
    for (n = 0U; n < two_d; n++) {
        uint8_t d = syn[n];
        uint8_t coef;
        uint32_t d_nz, two_l_le_n, swap_cond, swap_mask, new_l;

        for (i = 1U; i <= n; i++) {
            uint32_t i_le_l = (uint32_t)(1ULL ^ ohqc_ct_lt64((uint64_t)l_deg, (uint64_t)i));
            uint8_t mask8 = (uint8_t)(0U - i_le_l);
            d ^= (uint8_t)(gf256_mul_ct(c_poly[i], syn[n - i]) & mask8);
        }

        memcpy(t_poly, c_poly, two_d + 1U);
        coef = gf256_mul_ct(d, gf256_inv_ct(b_val));

        for (i = two_d; i > 0U; i--) {
            b_poly[i] = b_poly[i - 1U];
        }
        b_poly[0] = 0U;

        for (i = 0U; i <= two_d; i++) {
            c_poly[i] ^= gf256_mul_ct(coef, b_poly[i]);
        }

        d_nz = ((uint32_t)d | (0U - (uint32_t)d)) >> 31U;
        two_l_le_n = (uint32_t)(1ULL ^ ohqc_ct_lt64((uint64_t)n, 2ULL * (uint64_t)l_deg));
        swap_cond = d_nz & two_l_le_n;
        swap_mask = 0U - swap_cond;

        for (i = 0U; i <= two_d; i++) {
            uint32_t m32 = swap_mask & 0xFFU;
            b_poly[i] = (uint8_t)((uint32_t)b_poly[i] ^ (m32 & ((uint32_t)b_poly[i] ^ (uint32_t)t_poly[i])));
        }
        new_l = (uint32_t)(n + 1U) - l_deg;
        l_deg = l_deg ^ (swap_mask & (l_deg ^ new_l));
        b_val = (uint8_t)((uint32_t)b_val ^ ((swap_mask & 0xFFU) & ((uint32_t)b_val ^ (uint32_t)d)));
    }

    /* 3. Error evaluator polynomial omega(X) = C(X)*S(X) mod X^delta */
    for (j = 0U; j < delta; j++) {
        uint8_t s = 0U;
        for (t = 0U; t <= j; t++) {
            s ^= gf256_mul_ct(c_poly[t], syn[j - t]);
        }
        omega[j] = s;
    }

    /* 4. Chien search & Forney error correction */
    deg_ok = (uint32_t)(1ULL ^ ohqc_ct_lt64((uint64_t)delta, (uint64_t)l_deg));

    for (u = 0U; u < n1; u++) {
        uint8_t x_inv = gf256_pow_alpha_pub((u == 0U) ? 0U : (255U - u));
        uint8_t eval_c = 0U;
        uint8_t num = 0U;
        uint8_t x_inv_sq = gf256_sq_ct(x_inv);
        uint8_t den = 0U;
        uint8_t x_pow = 1U;
        uint8_t err_mag, apply_mask;
        uint32_t is_root, den_is_zero;

        for (i = delta + 1U; i > 0U; i--) {
            eval_c = (uint8_t)(gf256_mul_ct(eval_c, x_inv) ^ c_poly[i - 1U]);
        }
        is_root = 1U ^ (((uint32_t)eval_c | (0U - (uint32_t)eval_c)) >> 31U);
        roots_found += is_root;

        for (j = delta; j > 0U; j--) {
            num = (uint8_t)(gf256_mul_ct(num, x_inv) ^ omega[j - 1U]);
        }
        for (i = 1U; i <= delta; i += 2U) {
            den ^= gf256_mul_ct(c_poly[i], x_pow);
            x_pow = gf256_mul_ct(x_pow, x_inv_sq);
        }

        den_is_zero = 1U ^ (((uint32_t)den | (0U - (uint32_t)den)) >> 31U);
        den_zero |= (is_root & den_is_zero);
        err_mag = gf256_mul_ct(num, gf256_inv_ct(den));
        apply_mask = (uint8_t)(0U - (is_root & (1U ^ den_is_zero)));
        corr[u] ^= (uint8_t)(err_mag & apply_mask);
    }

    /* 5. Recompute syndromes on corrected codeword */
    for (j = 0U; j < two_d; j++) {
        uint8_t aj = gf256_pow_alpha_pub(j + 1U);
        uint8_t acc = 0U;
        for (u = n1; u > 0U; u--) {
            acc = (uint8_t)(gf256_mul_ct(acc, aj) ^ corr[u - 1U]);
        }
        syn_re |= acc;
    }

    syn_ok = 1U ^ (((uint32_t)syn_re | (0U - (uint32_t)syn_re)) >> 31U);
    diff_l = roots_found ^ l_deg;
    cnt_ok = 1U ^ ((diff_l | (0U - diff_l)) >> 31U);
    den_ok = 1U ^ den_zero;
    ok = deg_ok & cnt_ok & den_ok & syn_ok;

    ohqc_copy_bytes_ct(msg_out, &corr[n1 - k], k);

    ohqc_secure_wipe(syn, sizeof(syn));
    ohqc_secure_wipe(c_poly, sizeof(c_poly));
    ohqc_secure_wipe(b_poly, sizeof(b_poly));
    ohqc_secure_wipe(t_poly, sizeof(t_poly));
    ohqc_secure_wipe(omega, sizeof(omega));
    ohqc_secure_wipe(corr, sizeof(corr));
    ohqc_clobber_scratch_regs();
    return ok;
}

void ohqc_fht128_decode_purec(
    uint8_t *rx_out, uint16_t *margins_out, const uint64_t *v_words, size_t n1, size_t m_dup) {
    int32_t h[128];
    size_t w_off = 0U;
    size_t sym, d, j, step, i, u;

    for (sym = 0U; sym < n1; sym++) {
        uint64_t lo0 = (m_dup > 0U) ? v_words[w_off] : 0ULL;
        uint64_t hi0 = (m_dup > 0U) ? v_words[w_off + 1U] : 0ULL;
        uint32_t y0 = (uint32_t)(lo0 & 1ULL);
        uint32_t p = 1U
            | (uint32_t)(lo0 & 6ULL)
            | (uint32_t)((lo0 >> 1U) & 8ULL)
            | (uint32_t)((lo0 >> 4U) & 16ULL)
            | (uint32_t)((lo0 >> 11U) & 32ULL)
            | (uint32_t)((lo0 >> 26U) & 64ULL)
            | (uint32_t)((hi0 & 1ULL) << 7U);
        uint32_t tie_mask = p ^ ((0U - y0) & 0xFFU);
        uint32_t best1 = 0U;
        uint32_t best2 = 0U;
        uint32_t raw_win, best_idx, best_neg;

        memset(h, 0, sizeof(h));
        for (d = 0U; d < m_dup; d++) {
            uint64_t lo = v_words[w_off];
            uint64_t hi = v_words[w_off + 1U];
            w_off += 2U;
            for (j = 0U; j < 64U; j++) {
                int32_t b0 = (int32_t)((lo >> j) & 1ULL);
                int32_t b1 = (int32_t)((hi >> j) & 1ULL);
                h[j] += 1 - 2 * b0;
                h[j + 64U] += 1 - 2 * b1;
            }
        }

        for (step = 1U; step <= 64U; step <<= 1U) {
            for (i = 0U; i < 128U; i += 2U * step) {
                for (j = i; j < i + step; j++) {
                    int32_t u_val = h[j];
                    int32_t v_val = h[j + step];
                    h[j] = u_val + v_val;
                    h[j + step] = u_val - v_val;
                }
            }
        }

        for (u = 0U; u < 128U; u++) {
            uint32_t raw = (uint32_t)h[u];
            uint32_t is_neg = raw >> 31U;
            uint32_t neg_mask = (uint32_t)ohqc_ct_mask_u64(is_neg);
            uint32_t av = (raw ^ neg_mask) - neg_mask;
            uint32_t neg_bit = (raw - y0) >> 31U;
            uint32_t score = ((av << 8U) | ((0x7FU ^ (uint32_t)u) << 1U) | neg_bit) ^ tie_mask;
            uint32_t gt1 = (uint32_t)ohqc_ct_lt64((uint64_t)best1, (uint64_t)score);
            uint32_t m1 = (uint32_t)ohqc_ct_mask_u64(gt1);
            uint32_t lo = (score & ~m1) | (best1 & m1);
            uint32_t gt2, m2;
            best1 = (best1 & ~m1) | (score & m1);
            gt2 = (uint32_t)ohqc_ct_lt64((uint64_t)best2, (uint64_t)lo);
            m2 = (uint32_t)ohqc_ct_mask_u64(gt2);
            best2 = (best2 & ~m2) | (lo & m2);
        }
        raw_win = best1 ^ tie_mask;
        best_idx = (~raw_win >> 1U) & 0x7FU;
        best_neg = raw_win & 1U;
        rx_out[sym] = (uint8_t)(best_idx | (best_neg << 7U));
        if (margins_out != NULL) {
            margins_out[sym] = (uint16_t)((best1 >> 8U) - (best2 >> 8U));
        }
    }
    ohqc_secure_wipe(h, sizeof(h));
}

/* Explicit constant-time 12-op SWAR popcount (zero LUTs, zero compiler popcount helper calls). */
static inline uint32_t popcnt64_ct(uint64_t x) {
    uint32_t s;
    x -= (x >> 1U) & 0x5555555555555555ULL;
    x = (x & 0x3333333333333333ULL) + ((x >> 2U) & 0x3333333333333333ULL);
    x = (x + (x >> 4U)) & 0x0F0F0F0F0F0F0F0FULL;
#if defined(__GNUC__) || defined(__clang__)
    __asm__ __volatile__("" : "+r"(x));
#endif
    s = (uint32_t)x + (uint32_t)(x >> 32U);
    s += s >> 16U;
    s += s >> 8U;
    return s & 0x7FU;
}

/* Constant-time branchless RM(1,7) byte encoder (zero table lookups). */
static inline void rm17_encode_byte_ct(uint8_t byte_val, uint64_t *rm0_out, uint64_t *rm1_out) {
    uint32_t b = (uint32_t)byte_val;
    uint64_t w0 = ohqc_ct_mask_u64((b >> 7U) & 1U)
                ^ (ohqc_ct_mask_u64((b >> 0U) & 1U) & 0xAAAAAAAAAAAAAAAAULL)
                ^ (ohqc_ct_mask_u64((b >> 1U) & 1U) & 0xCCCCCCCCCCCCCCCCULL)
                ^ (ohqc_ct_mask_u64((b >> 2U) & 1U) & 0xF0F0F0F0F0F0F0F0ULL)
                ^ (ohqc_ct_mask_u64((b >> 3U) & 1U) & 0xFF00FF00FF00FF00ULL)
                ^ (ohqc_ct_mask_u64((b >> 4U) & 1U) & 0xFFFF0000FFFF0000ULL)
                ^ (ohqc_ct_mask_u64((b >> 5U) & 1U) & 0xFFFFFFFF00000000ULL);
    *rm0_out = w0;
    *rm1_out = w0 ^ ohqc_ct_mask_u64((b >> 6U) & 1U);
}

uint32_t ohqc_gmd_rs_decode_ct_purec(
    uint8_t *mp_out, const uint8_t *rx, const uint16_t *margins,
    const uint64_t *w_words, size_t n1, size_t k, size_t delta,
    size_t m_dup, const uint8_t *gen_poly) {
    uint32_t order[96];
    uint8_t syn[64];
    uint8_t gamma[64];
    uint8_t xi[64];
    uint8_t c_poly[64];
    uint8_t b_poly[64];
    uint8_t t_poly[64];
    uint8_t psi[64];
    uint8_t omega[64];
    uint8_t corr[96];
    uint8_t cw_cand[96];
    uint8_t mp_cand[32];
    uint8_t best_msg[32];
    size_t two_d = 2U * delta;
    uint32_t best_dist = UINT32_C(0xFFFFFFFF);
    uint32_t any_ok = 0U;
    size_t u, j, s, i, t, n;

    if (mp_out == NULL || rx == NULL || margins == NULL || w_words == NULL ||
        gen_poly == NULL || n1 > 90U || k == 0U || k > 32U || n1 <= k ||
        delta == 0U || delta > 29U) {
        return 0U;
    }

    /* 1. Zero-secret-lookup erasure ranking at public loop counter u = 0..n1-1 */
    for (u = 0U; u < n1; u++) {
        order[u] = ((uint32_t)margins[u] << 16U)
                 | ((uint32_t)u << 8U)
                 | (uint32_t)gf256_pow_alpha_pub(u);
    }
    ohqc_batcher_sort_u32_ct(order, n1);

    /* 2. One-time raw syndrome precomputation from un-zeroed rx */
    memset(syn, 0, sizeof(syn));
    for (j = 0U; j < two_d; j++) {
        uint8_t aj = gf256_pow_alpha_pub(j + 1U);
        uint8_t acc = 0U;
        for (u = n1; u > 0U; u--) {
            acc = (uint8_t)(gf256_mul_ct(acc, aj) ^ rx[u - 1U]);
        }
        syn[j] = acc;
    }

    /* 3. Full even erasure schedule s = 0, 2, 4, ..., two_d */
    memset(gamma, 0, sizeof(gamma));
    gamma[0] = 1U;
    memset(best_msg, 0, sizeof(best_msg));

    for (s = 0U; s <= two_d; s += 2U) {
        size_t rem = two_d - s;
        uint32_t l_err = 0U;
        uint8_t b_val = 1U;
        uint32_t total_deg, roots_found = 0U, den_zero = 0U;
        uint8_t syn_re = 0U;
        uint32_t deg_ok, cnt_ok, den_ok, syn_ok, trial_ok;
        uint32_t dist = 0U, bad_mask, eff_dist, better, sel_mask32;

        if (s >= 2U) {
            uint8_t x0 = (uint8_t)(order[s - 2U] & 0xFFU);
            uint8_t x1 = (uint8_t)(order[s - 1U] & 0xFFU);
            for (i = s - 1U; i >= 1U; i--) {
                gamma[i] ^= gf256_mul_ct(gamma[i - 1U], x0);
            }
            for (i = s; i >= 1U; i--) {
                gamma[i] ^= gf256_mul_ct(gamma[i - 1U], x1);
            }
        }

        /* Modified syndromes xi = gamma * syn mod X^two_d */
        memset(xi, 0, sizeof(xi));
        for (j = 0U; j < two_d; j++) {
            size_t t_max = (s < j) ? s : j;
            uint8_t acc = 0U;
            for (t = 0U; t <= t_max; t++) {
                acc ^= gf256_mul_ct(gamma[t], syn[j - t]);
            }
            xi[j] = acc;
        }

        /* Constant-time Berlekamp-Massey on xi[s .. two_d - 1] (rem iterations) */
        memset(c_poly, 0, sizeof(c_poly));
        memset(b_poly, 0, sizeof(b_poly));
        c_poly[0] = 1U;
        b_poly[0] = 1U;
        for (n = 0U; n < rem; n++) {
            uint8_t d = xi[s + n];
            uint8_t coef;
            uint32_t d_nz, two_l_le_n, swap_cond, swap_mask, new_l;

            for (i = 1U; i <= n; i++) {
                uint32_t i_le_l = (uint32_t)(1ULL ^ ohqc_ct_lt64((uint64_t)l_err, (uint64_t)i));
                uint8_t mask8 = (uint8_t)ohqc_ct_mask_u64(i_le_l);
                d ^= (uint8_t)(gf256_mul_ct(c_poly[i], xi[s + n - i]) & mask8);
            }

            memcpy(t_poly, c_poly, rem + 1U);
            coef = gf256_mul_ct(d, gf256_inv_ct(b_val));

            for (i = rem; i > 0U; i--) {
                b_poly[i] = b_poly[i - 1U];
            }
            b_poly[0] = 0U;

            for (i = 0U; i <= rem; i++) {
                c_poly[i] ^= gf256_mul_ct(coef, b_poly[i]);
            }

            d_nz = 1U ^ ohqc_ct_eq_u32((uint32_t)d, 0U);
            two_l_le_n = (uint32_t)(1ULL ^ ohqc_ct_lt64((uint64_t)n, 2ULL * (uint64_t)l_err));
            swap_cond = d_nz & two_l_le_n;
            swap_mask = (uint32_t)ohqc_ct_mask_u64(swap_cond);

            for (i = 0U; i <= rem; i++) {
                uint32_t m8 = swap_mask & 0xFFU;
                b_poly[i] = (uint8_t)((uint32_t)b_poly[i] ^ (m8 & ((uint32_t)b_poly[i] ^ (uint32_t)t_poly[i])));
            }
            new_l = (uint32_t)(n + 1U) - l_err;
            l_err ^= swap_mask & (l_err ^ new_l);
            b_val = (uint8_t)((uint32_t)b_val ^ ((swap_mask & 0xFFU) & ((uint32_t)b_val ^ (uint32_t)d)));
        }

        /* Combined errata locator psi = gamma * c_poly (deg <= two_d) */
        memset(psi, 0, sizeof(psi));
        for (i = 0U; i <= s; i++) {
            uint8_t gi = gamma[i];
            for (j = 0U; j <= rem; j++) {
                psi[i + j] ^= gf256_mul_ct(gi, c_poly[j]);
            }
        }
        total_deg = (uint32_t)s + l_err;

        /* Errata evaluator omega = (psi * syn mod X^two_d) masked to < total_deg */
        memset(omega, 0, sizeof(omega));
        for (j = 0U; j < two_d; j++) {
            uint8_t acc = 0U;
            uint32_t j_lt_deg = (uint32_t)ohqc_ct_lt64((uint64_t)j, (uint64_t)total_deg);
            uint8_t mask8 = (uint8_t)ohqc_ct_mask_u64(j_lt_deg);
            for (t = 0U; t <= j; t++) {
                acc ^= gf256_mul_ct(psi[t], syn[j - t]);
            }
            omega[j] = (uint8_t)(acc & mask8);
        }

        /* Degree-two_d Chien search + Forney error/erasure evaluation */
        memcpy(corr, rx, n1);
        for (u = 0U; u < n1; u++) {
            uint8_t x_inv = gf256_pow_alpha_pub((u == 0U) ? 0U : (255U - u));
            uint8_t eval_c = 0U;
            uint8_t num = 0U;
            uint8_t x_inv_sq = gf256_sq_ct(x_inv);
            uint8_t den = 0U;
            uint8_t x_pow = 1U;
            uint8_t err_mag, apply_mask;
            uint32_t is_root, den_is_zero;

            for (i = two_d + 1U; i > 0U; i--) {
                eval_c = (uint8_t)(gf256_mul_ct(eval_c, x_inv) ^ psi[i - 1U]);
            }
            is_root = ohqc_ct_eq_u32((uint32_t)eval_c, 0U);
            roots_found += is_root;

            for (j = two_d; j > 0U; j--) {
                num = (uint8_t)(gf256_mul_ct(num, x_inv) ^ omega[j - 1U]);
            }
            for (i = 1U; i < two_d; i += 2U) {
                den ^= gf256_mul_ct(psi[i], x_pow);
                x_pow = gf256_mul_ct(x_pow, x_inv_sq);
            }

            den_is_zero = ohqc_ct_eq_u32((uint32_t)den, 0U);
            den_zero |= (is_root & den_is_zero);
            err_mag = gf256_mul_ct(num, gf256_inv_ct(den));
            apply_mask = (uint8_t)ohqc_ct_mask_u64(is_root & (1U ^ den_is_zero));
            corr[u] ^= (uint8_t)(err_mag & apply_mask);
        }

        /* Full syndrome re-verification & 4-gate trial validity */
        for (j = 0U; j < two_d; j++) {
            uint8_t aj = gf256_pow_alpha_pub(j + 1U);
            uint8_t acc = 0U;
            for (u = n1; u > 0U; u--) {
                acc = (uint8_t)(gf256_mul_ct(acc, aj) ^ corr[u - 1U]);
            }
            syn_re |= acc;
        }

        deg_ok = (uint32_t)(1ULL ^ ohqc_ct_lt64((uint64_t)rem, 2ULL * (uint64_t)l_err));
        cnt_ok = ohqc_ct_eq_u32(roots_found, total_deg);
        den_ok = 1U ^ den_zero;
        syn_ok = ohqc_ct_eq_u32((uint32_t)syn_re, 0U);
        trial_ok = deg_ok & cnt_ok & den_ok & syn_ok;
        ohqc_copy_bytes_ct(mp_cand, &corr[n1 - k], k);

        /* Forward re-encode & binary concatenated Hamming distance */
        ohqc_rs_encode_purec(cw_cand, mp_cand, n1, k, delta, gen_poly);
        for (u = 0U; u < n1; u++) {
            uint64_t rm0, rm1;
            size_t rep;
            rm17_encode_byte_ct(cw_cand[u], &rm0, &rm1);
            for (rep = 0U; rep < m_dup; rep++) {
                size_t w_base = (u * m_dup + rep) * 2U;
                dist += popcnt64_ct(w_words[w_base + 0U] ^ rm0)
                      + popcnt64_ct(w_words[w_base + 1U] ^ rm1);
            }
        }

        /* Constant-time minimum-distance selection (s1 < s2 tie-break) */
        bad_mask = (uint32_t)ohqc_ct_mask_u64(1U ^ trial_ok);
        eff_dist = dist | bad_mask;
        better = (uint32_t)ohqc_ct_lt64((uint64_t)eff_dist, (uint64_t)best_dist) & trial_ok;
        sel_mask32 = (uint32_t)ohqc_ct_mask_u64(better);
        for (i = 0U; i < k; i++) {
            uint32_t sm8 = sel_mask32 & 0xFFU;
            best_msg[i] = (uint8_t)((uint32_t)best_msg[i] ^ (sm8 & ((uint32_t)best_msg[i] ^ (uint32_t)mp_cand[i])));
        }
        best_dist = (best_dist & ~sel_mask32) | (eff_dist & sel_mask32);
        any_ok |= trial_ok;
    }

    ohqc_copy_bytes_ct(mp_out, best_msg, k);

    ohqc_secure_wipe(order, sizeof(order));
    ohqc_secure_wipe(syn, sizeof(syn));
    ohqc_secure_wipe(gamma, sizeof(gamma));
    ohqc_secure_wipe(xi, sizeof(xi));
    ohqc_secure_wipe(c_poly, sizeof(c_poly));
    ohqc_secure_wipe(b_poly, sizeof(b_poly));
    ohqc_secure_wipe(t_poly, sizeof(t_poly));
    ohqc_secure_wipe(psi, sizeof(psi));
    ohqc_secure_wipe(omega, sizeof(omega));
    ohqc_secure_wipe(corr, sizeof(corr));
    ohqc_secure_wipe(cw_cand, sizeof(cw_cand));
    ohqc_secure_wipe(mp_cand, sizeof(mp_cand));
    ohqc_secure_wipe(best_msg, sizeof(best_msg));
    ohqc_clobber_scratch_regs();
    return any_ok;
}

/* =========================================================================
 * 6. Constant-Time 320-bit Multiply-High, Batcher Sort, & SampleFixedWeightCT
 * ========================================================================= */

/* Computes floor(U * bound_exclusive / 2^320) where U is 40-byte LE320 and bound <= 57637. */
static uint32_t multiply_high_320(const uint8_t *stream, size_t offset, uint32_t bound_exclusive) {
    uint64_t carry = 0ULL;
    uint64_t b = (uint64_t)bound_exclusive;
    size_t i;
    for (i = 0U; i < 10U; i++) {
        uint64_t limb = (uint64_t)ohqc_load_le32(&stream[offset + i * 4U]);
        uint64_t prod = limb * b + carry;
        carry = prod >> 32U;
    }
    return (uint32_t)carry;
}

void ohqc_batcher_sort_u32_ct(uint32_t *a, size_t len) {
    size_t p, i;
    size_t top = 1U;
    if (len <= 1U) {
        return;
    }
    while (top < len) {
        top <<= 1U;
    }
    top >>= 1U;

    for (p = top; p > 0U; p >>= 1U) {
        size_t q = top;
        size_t r = 0U;
        size_t d = p;
        for (;;) {
            for (i = 0U; i + d < len; i++) {
                if ((i & p) == r) {
                    uint32_t x = a[i];
                    uint32_t y = a[i + d];
                    uint32_t lt = (uint32_t)ohqc_ct_lt64((uint64_t)y, (uint64_t)x);
                    uint32_t mask = (uint32_t)ohqc_ct_mask_u64(lt);
                    uint32_t diff = mask & (x ^ y);
                    a[i] = x ^ diff;
                    a[i + d] = y ^ diff;
                }
            }
            if (q == p) {
                break;
            }
            d = q - p;
            q >>= 1U;
            r = p;
        }
    }
}

/* Constant-time 1ULL << (bit_pos & 63) using only compile-time constant shifts. */
static inline uint64_t ct_single_bit64(uint32_t bit_pos) {
    uint64_t v = 1ULL;
    uint64_t m;
    m = 0ULL - (uint64_t)((bit_pos >> 0U) & 1U);
    v ^= m & (v ^ (v << 1U));
    m = 0ULL - (uint64_t)((bit_pos >> 1U) & 1U);
    v ^= m & (v ^ (v << 2U));
    m = 0ULL - (uint64_t)((bit_pos >> 2U) & 1U);
    v ^= m & (v ^ (v << 4U));
    m = 0ULL - (uint64_t)((bit_pos >> 3U) & 1U);
    v ^= m & (v ^ (v << 8U));
    m = 0ULL - (uint64_t)((bit_pos >> 4U) & 1U);
    v ^= m & (v ^ (v << 16U));
    m = 0ULL - (uint64_t)((bit_pos >> 5U) & 1U);
    v ^= m & (v ^ (v << 32U));
    return v;
}

OHQC_NOINLINE OHQC_NO_STACK_PROTECTOR void ohqc_wipe_scatter_spill_stack_noinline(void) {
    uint64_t frame[1024];
#if defined(__GNUC__) || defined(__clang__)
    const void *fp = __builtin_frame_address(0);
    memset(frame, 0, sizeof(frame));
    __asm__ __volatile__("" : : "r"(frame), "r"(fp) : "memory");
#else
    ohqc_secure_wipe(frame, sizeof(frame));
#endif
}

static OHQC_NOINLINE void scatter_direct_sweep_purec(
    uint64_t *words_out, size_t w_start, size_t w_count,
    const uint32_t *w_idx, const uint64_t *bit_masks, size_t omega) {
    size_t i = 0U;
    size_t k;

    for (; i + 4U <= w_count; i += 4U) {
        uint32_t w0 = (uint32_t)(w_start + i + 0U);
        uint32_t w1 = (uint32_t)(w_start + i + 1U);
        uint32_t w2 = (uint32_t)(w_start + i + 2U);
        uint32_t w3 = (uint32_t)(w_start + i + 3U);
        uint64_t acc0 = 0ULL;
        uint64_t acc1 = 0ULL;
        uint64_t acc2 = 0ULL;
        uint64_t acc3 = 0ULL;

        for (k = 0U; k < omega; k++) {
            uint32_t idx = w_idx[k];
            uint64_t bm = bit_masks[k];
            uint64_t m0 = ohqc_ct_mask_u64(ohqc_ct_eq_u32(w0, idx));
            uint64_t m1 = ohqc_ct_mask_u64(ohqc_ct_eq_u32(w1, idx));
            uint64_t m2 = ohqc_ct_mask_u64(ohqc_ct_eq_u32(w2, idx));
            uint64_t m3 = ohqc_ct_mask_u64(ohqc_ct_eq_u32(w3, idx));
            acc0 |= bm & m0;
            acc1 |= bm & m1;
            acc2 |= bm & m2;
            acc3 |= bm & m3;
        }
        words_out[i + 0U] = acc0;
        words_out[i + 1U] = acc1;
        words_out[i + 2U] = acc2;
        words_out[i + 3U] = acc3;
    }

    for (; i < w_count; i++) {
        uint32_t w = (uint32_t)(w_start + i);
        uint64_t acc = 0ULL;
        for (k = 0U; k < omega; k++) {
            uint64_t eq_mask = ohqc_ct_mask_u64(ohqc_ct_eq_u32(w, w_idx[k]));
            acc |= bit_masks[k] & eq_mask;
        }
        words_out[i] = acc;
    }
}

OHQC_NOINLINE void ohqc_scatter_coalesce_compact_ct(
    uint64_t *bf_mask, uint32_t *bf_tag, uint32_t *dist,
    const uint32_t *w_idx, const uint64_t *bit_masks,
    size_t omega, size_t net_n) {
    size_t k, b, j;
    uint32_t holes = 0U;

    for (k = 0U; k < omega; k++) {
        bf_tag[k] = w_idx[k];
        bf_mask[k] = bit_masks[k];
    }

    /* 1. Backward adjacent-word coalescing (k = omega - 1 down to 1). */
    for (k = omega - 1U; k > 0U; k--) {
        uint32_t eq = ohqc_ct_eq_u32(bf_tag[k], bf_tag[k - 1U]);
        uint64_t m64 = ohqc_ct_mask_u64(eq);
        uint32_t m32 = (uint32_t)m64;
        bf_mask[k - 1U] |= bf_mask[k] & m64;
        bf_mask[k] &= ~m64;
        bf_tag[k] = (bf_tag[k] & ~m32) | (OHQC_BF_INVALID & m32);
    }

    /* 2. Prefix hole count and LSB-first barrel stream compaction. */
    for (k = 0U; k < omega; k++) {
        uint32_t inv = bf_tag[k] >> 31U;
        uint32_t val_mask = (uint32_t)ohqc_ct_mask_u64(inv ^ 1U);
        dist[k] = holes & val_mask;
        holes += inv;
    }
    for (b = 0U; ((size_t)1U << b) < omega; b++) {
        unsigned int sh = (unsigned int)(b & 31U);
        size_t step = (size_t)1U << sh;
        uint32_t step32 = (uint32_t)step;
        for (j = 0U; j + step < omega; j++) {
            uint64_t m64 = ohqc_ct_mask_u64((dist[j + step] >> sh) & 1U);
            uint32_t m32 = (uint32_t)m64;
            bf_tag[j] = (bf_tag[j] & ~m32) | (bf_tag[j + step] & m32);
            bf_mask[j] = (bf_mask[j] & ~m64) | (bf_mask[j + step] & m64);
            dist[j] = (dist[j] & ~m32) | ((dist[j + step] ^ step32) & m32);
            bf_tag[j + step] = (bf_tag[j + step] & ~m32) | (OHQC_BF_INVALID & m32);
            bf_mask[j + step] &= ~m64;
            dist[j + step] &= ~m32;
        }
    }

    for (k = omega; k < net_n; k++) {
        bf_tag[k] = OHQC_BF_INVALID;
        bf_mask[k] = 0ULL;
    }
    ohqc_secure_wipe(dist, omega * sizeof(uint32_t));
}

static OHQC_NOINLINE void scatter_butterfly_expand_purec(
    uint64_t *words_out, size_t w_count, size_t omega,
    size_t log_n, size_t net_n, uint64_t *bf_mask, uint32_t *bf_tag) {
    size_t b, base, j;

    /* 3. MSB-to-LSB Nassimi-Sahni monotone butterfly expansion. */
    for (b = log_n; b > 0U; b--) {
        unsigned int s = (unsigned int)((b - 1U) & 31U);
        size_t half = (size_t)1U << s;
        size_t step = half << 1U;
        if (half >= omega) {
            for (base = 0U; base < net_n; base += step) {
                for (j = base; j < base + omega; j++) {
                    size_t u = j + half;
                    uint32_t tj = bf_tag[j];
                    uint64_t mj = bf_mask[j];
                    uint64_t m64 = ohqc_ct_mask_u64((tj >> s) & 1U);
                    uint32_t m32 = (uint32_t)m64;
                    bf_tag[u] = (OHQC_BF_INVALID & ~m32) | (tj & m32);
                    bf_mask[u] = mj & m64;
                    bf_tag[j] = (tj & ~m32) | (OHQC_BF_INVALID & m32);
                    bf_mask[j] = mj & ~m64;
                }
            }
        } else {
            for (base = 0U; base < net_n; base += step) {
                for (j = base; j < base + half; j++) {
                    size_t u = j + half;
                    uint32_t tj = bf_tag[j];
                    uint32_t tu = bf_tag[u];
                    uint32_t sw = ((tj >> s) | ~((tu >> 31U) | (tu >> s))) & 1U;
                    uint64_t m64 = ohqc_ct_mask_u64(sw);
                    uint32_t m32 = (uint32_t)m64;
                    uint32_t dt = (tj ^ tu) & m32;
                    uint64_t dm = (bf_mask[j] ^ bf_mask[u]) & m64;
                    bf_tag[j] = tj ^ dt;
                    bf_tag[u] = tu ^ dt;
                    bf_mask[j] ^= dm;
                    bf_mask[u] ^= dm;
                }
            }
        }
    }

    for (j = 0U; j < w_count; j++) {
        uint64_t v = bf_mask[j];
#if defined(__GNUC__) || defined(__clang__)
        __asm__ __volatile__("" : "+r"(v));
#endif
        words_out[j] = v;
    }
}

/*
 * Constant-time fixed-weight support scatter into words_out[0..w_count-1].
 * Requires w_idx[0..omega-1] sorted in non-decreasing order with
 * w_idx[k] < w_start + w_count (guaranteed by batcher_sort_u32_ct).
 */
void ohqc_scatter_support_purec(
    uint64_t *words_out, size_t w_start, size_t w_count,
    const uint32_t *w_idx, const uint64_t *bit_masks, size_t omega) {
    uint64_t bf_mask[1024];
    uint32_t bf_tag[1024];
    uint32_t dist[256];
    size_t log_n;
    size_t net_n;

    if (w_count == 0U) {
        return;
    }
    if (omega == 0U) {
        memset(words_out, 0, w_count * sizeof(uint64_t));
        return;
    }
    if (w_start != 0U || w_count <= 32U || w_count > 1024U || omega > 256U) {
        scatter_direct_sweep_purec(words_out, w_start, w_count, w_idx, bit_masks, omega);
        ohqc_wipe_scatter_spill_stack();
        ohqc_clobber_scratch_regs();
        return;
    }

    log_n = (w_count <= 512U) ? 9U : 10U;
    net_n = (size_t)1U << log_n;

    ohqc_scatter_coalesce_compact_ct(bf_mask, bf_tag, dist, w_idx, bit_masks, omega, net_n);
    scatter_butterfly_expand_purec(words_out, w_count, omega, log_n, net_n, bf_mask, bf_tag);

    ohqc_secure_wipe(bf_mask, net_n * sizeof(uint64_t));
    ohqc_secure_wipe(bf_tag, net_n * sizeof(uint32_t));
    ohqc_wipe_scatter_spill_stack();
    ohqc_clobber_scratch_regs();
}

typedef char ohqc_static_assert_omega5_stream[
    (OHQC5_OMEGA_R >= OHQC5_OMEGA && OHQC5_OMEGA_R >= OHQC5_OMEGA_E) ? 1 : -1];

static OHQC_NOINLINE void sample_fixed_weight_ct_spans(
    uint64_t *words_out,
    const uint8_t *dom, size_t dom_len,
    const uint8_t *seed, size_t seed_len,
    const byte_span_t *ctx_spans, size_t num_ctx_spans,
    size_t n_bits, size_t omega, size_t w_count) {
    uint8_t stream[40U * OHQC5_OMEGA_R];
    uint32_t pos[OHQC5_OMEGA_R];
    uint32_t w_idx[OHQC5_OMEGA_R];
    uint64_t bit_masks[OHQC5_OMEGA_R];
    size_t k, j;

    (void)origami_derive_spans(stream, 40U * omega, dom, dom_len, seed, seed_len, ctx_spans, num_ctx_spans);

    for (k = 0U; k < omega; k++) {
        uint32_t m = (uint32_t)(n_bits - omega + k);
        uint32_t r = multiply_high_320(stream, k * 40U, m + 1U);
        uint32_t found = 0U;
        uint32_t mask;
        for (j = 0U; j < k; j++) {
            found |= ohqc_ct_eq_u32(r, pos[j]);
        }
        mask = (uint32_t)ohqc_ct_mask_u64(found);
        pos[k] = r ^ (mask & (r ^ m));
    }

    ohqc_batcher_sort_u32_ct(pos, omega);

    for (k = 0U; k < omega; k++) {
        w_idx[k] = pos[k] >> 6U;
        bit_masks[k] = ct_single_bit64(pos[k] & 63U);
    }

    if (omega > 0U) {
        ohqc_dispatch_scatter_support(words_out, w_count, w_idx, bit_masks, omega);
    } else if (w_count > 0U) {
        memset(words_out, 0, w_count * sizeof(uint64_t));
    }

    ohqc_secure_wipe(stream, 40U * omega);
    ohqc_secure_wipe(pos, omega * sizeof(uint32_t));
    ohqc_secure_wipe(w_idx, omega * sizeof(uint32_t));
    ohqc_secure_wipe(bit_masks, omega * sizeof(uint64_t));
}

/* =========================================================================
 * 7. Polynomial Serialization, RM(1,7) Encoding, Accumulators, & Core KEM
 * ========================================================================= */

typedef struct {
    const char *name;
    size_t name_len;
    size_t n;
    size_t w;
    uint64_t top_mask;
    size_t u_bytes;
    size_t omega;
    size_t omega_r;
    size_t omega_e;
    size_t n1;
    size_t k;
    size_t delta;
    size_t m_dup;
    size_t v_words;
    size_t v_bytes;
    size_t pk_bytes;
    size_t ct_bytes;
    const uint8_t *rs_gen;
} ohqc_suite_params_t;

static const ohqc_suite_params_t g_params_ohqc1 = {
    "OHQC-1", 6U,
    OHQC1_N, OHQC1_WORDS, OHQC1_TOP_MASK, OHQC1_U_BYTES,
    OHQC1_OMEGA, OHQC1_OMEGA_R, OHQC1_OMEGA_E,
    OHQC1_N1, OHQC1_K, OHQC1_DELTA, OHQC1_M_DUP,
    OHQC1_V_WORDS, OHQC1_V_BYTES,
    OHQC1_PUBLIC_KEY_SIZE, OHQC1_CIPHERTEXT_SIZE,
    ohqc_rs_gen15
};

static const ohqc_suite_params_t g_params_ohqc3 = {
    "OHQC-3", 6U,
    OHQC3_N, OHQC3_WORDS, OHQC3_TOP_MASK, OHQC3_U_BYTES,
    OHQC3_OMEGA, OHQC3_OMEGA_R, OHQC3_OMEGA_E,
    OHQC3_N1, OHQC3_K, OHQC3_DELTA, OHQC3_M_DUP,
    OHQC3_V_WORDS, OHQC3_V_BYTES,
    OHQC3_PUBLIC_KEY_SIZE, OHQC3_CIPHERTEXT_SIZE,
    ohqc_rs_gen16
};

static const ohqc_suite_params_t g_params_ohqc5 = {
    "OHQC-5", 6U,
    OHQC5_N, OHQC5_WORDS, OHQC5_TOP_MASK, OHQC5_U_BYTES,
    OHQC5_OMEGA, OHQC5_OMEGA_R, OHQC5_OMEGA_E,
    OHQC5_N1, OHQC5_K, OHQC5_DELTA, OHQC5_M_DUP,
    OHQC5_V_WORDS, OHQC5_V_BYTES,
    OHQC5_PUBLIC_KEY_SIZE, OHQC5_CIPHERTEXT_SIZE,
    ohqc_rs_gen29
};

static void pack_poly_n(uint8_t *out, const uint64_t *words, size_t w_count, size_t u_bytes) {
    size_t full_words = u_bytes >> 3U;
    size_t rem_bytes = u_bytes & 7U;
    size_t i;

    for (i = 0U; i < full_words; i++) {
        ohqc_store_le64(&out[i * 8U], words[i]);
    }
    if (rem_bytes > 0U && full_words < w_count) {
        uint64_t last = words[full_words];
        for (i = 0U; i < rem_bytes; i++) {
            out[full_words * 8U + i] = (uint8_t)(last >> (i * 8U));
        }
    }
}

static void unpack_poly_n(uint64_t *words, const uint8_t *buf, size_t u_bytes, size_t w_count, uint64_t top_mask) {
    size_t full_words = u_bytes >> 3U;
    size_t rem_bytes = u_bytes & 7U;
    size_t i;

    for (i = 0U; i < full_words; i++) {
        words[i] = ohqc_load_le64(&buf[i * 8U]);
    }
    for (i = full_words; i < w_count; i++) {
        words[i] = 0ULL;
    }
    if (rem_bytes > 0U && full_words < w_count) {
        uint64_t last = 0ULL;
        for (i = 0U; i < rem_bytes; i++) {
            last |= ((uint64_t)buf[full_words * 8U + i]) << (i * 8U);
        }
        words[full_words] = last;
    }
    words[w_count - 1U] &= top_mask;
}

static void pack_words_exact(uint8_t *out, const uint64_t *words, size_t v_words) {
    size_t i;
    for (i = 0U; i < v_words; i++) {
        ohqc_store_le64(&out[i * 8U], words[i]);
    }
}

static void unpack_words_exact(uint64_t *words, const uint8_t *buf, size_t v_words) {
    size_t i;
    for (i = 0U; i < v_words; i++) {
        words[i] = ohqc_load_le64(&buf[i * 8U]);
    }
}

static void encode_rs_rm_to_words(uint64_t *words_out, const uint8_t *mp, const ohqc_suite_params_t *p) {
    uint8_t cw[OHQC5_N1];
    size_t w_off = 0U;
    size_t sym, d;

    ohqc_dispatch_rs_encode(cw, mp, p->n1, p->k, p->delta, p->rs_gen);

    for (sym = 0U; sym < p->n1; sym++) {
        uint32_t b = (uint32_t)cw[sym];
        uint64_t w0 = (0ULL - (uint64_t)((b >> 7U) & 1U))
                    ^ ((0ULL - (uint64_t)((b >> 0U) & 1U)) & 0xAAAAAAAAAAAAAAAAULL)
                    ^ ((0ULL - (uint64_t)((b >> 1U) & 1U)) & 0xCCCCCCCCCCCCCCCCULL)
                    ^ ((0ULL - (uint64_t)((b >> 2U) & 1U)) & 0xF0F0F0F0F0F0F0F0ULL)
                    ^ ((0ULL - (uint64_t)((b >> 3U) & 1U)) & 0xFF00FF00FF00FF00ULL)
                    ^ ((0ULL - (uint64_t)((b >> 4U) & 1U)) & 0xFFFF0000FFFF0000ULL)
                    ^ ((0ULL - (uint64_t)((b >> 5U) & 1U)) & 0xFFFFFFFF00000000ULL);
        uint64_t w1 = w0 ^ (0ULL - (uint64_t)((b >> 6U) & 1U));
        for (d = 0U; d < p->m_dup; d++) {
            words_out[w_off] = w0;
            words_out[w_off + 1U] = w1;
            w_off += 2U;
        }
    }
    ohqc_secure_wipe(cw, sizeof(cw));
}

static void hash_tagged_spans(uint8_t *out, size_t out_len, const byte_span_t *spans, size_t num_spans) {
    ohqc_shake256_ctx_t ctx;
    size_t i;
    ohqc_shake256_init(&ctx);
    for (i = 0U; i < num_spans; i++) {
        ohqc_shake256_absorb(&ctx, spans[i].ptr, spans[i].len);
    }
    ohqc_shake256_finalize(&ctx);
    ohqc_shake256_squeeze(&ctx, out, out_len);
    ohqc_shake256_zeroize(&ctx);
}

static void expand_h_poly(uint64_t *h_out, const uint8_t seed_pk[32], const ohqc_suite_params_t *p) {
    static const uint8_t dom[] = "OHQC-v1-PK-H";
    uint8_t raw[OHQC5_U_BYTES];
    byte_span_t span;
    span.ptr = (const uint8_t *)p->name;
    span.len = p->name_len;
    (void)origami_derive_spans(raw, p->u_bytes, dom, sizeof(dom) - 1U, seed_pk, 32U, &span, 1U);
    unpack_poly_n(h_out, raw, p->u_bytes, p->w, p->top_mask);
    ohqc_secure_wipe(raw, p->u_bytes);
}

static void absorb_bytes_256_once(uint64_t st[8], const uint8_t *data, size_t len) {
    size_t full = len >> 5U;
    size_t rem = len & 31U;
    uint8_t tail[32];

    if (full > 0U) {
        ohqc_dispatch_origami_absorb_blocks(st, data, full);
    }
    memset(tail, 0, sizeof(tail));
    if (rem > 0U) {
        memcpy(tail, &data[full * 32U], rem);
    }
    tail[rem] = 0x80U;
    ohqc_dispatch_origami_absorb_blocks(st, tail, 1U);
    ohqc_secure_wipe(tail, sizeof(tail));
}

void ohqc_origami_acc_eval(
    uint64_t tag_out[8],
    const uint8_t *u_bytes, size_t u_len,
    const uint8_t *v_bytes, size_t v_len,
    const uint64_t rho_orig[8]) {
    uint64_t st[8];
    size_t i;

    for (i = 0U; i < 8U; i++) {
        st[i] = rho_orig[i];
    }
    st[4] ^= 0x4F48514341434331ULL; /* "OHQCACC1" */
    ohqc_dispatch_origami_permute512(st);
    absorb_bytes_256_once(st, u_bytes, u_len);

    st[4] ^= 0x4F48514341434332ULL; /* "OHQCACC2" */
    ohqc_dispatch_origami_permute512(st);
    absorb_bytes_256_once(st, v_bytes, v_len);

    st[4] ^= 0x8000000000000000ULL ^ (((uint64_t)u_len & 0xFFFFFFFFULL) << 32U) ^ ((uint64_t)v_len & 0xFFFFFFFFULL);
    ohqc_dispatch_origami_permute512(st);
    for (i = 0U; i < 4U; i++) {
        tag_out[i] = st[i];
    }
    ohqc_dispatch_origami_permute512(st);
    for (i = 0U; i < 4U; i++) {
        tag_out[4U + i] = st[i];
    }
    ohqc_secure_wipe(st, sizeof(st));
}

static void keyed_shake256_acc_eval(
    uint8_t tag_out[64],
    const ohqc_suite_params_t *p,
    const uint8_t *u_bytes, const uint8_t *v_bytes,
    const uint8_t rho_keccak[64]) {
    static const uint8_t prefix[] = "OHQC-v1-KMAC";
    byte_span_t spans[5];
    spans[0].ptr = prefix;
    spans[0].len = sizeof(prefix) - 1U;
    spans[1].ptr = (const uint8_t *)p->name;
    spans[1].len = p->name_len;
    spans[2].ptr = rho_keccak;
    spans[2].len = 64U;
    spans[3].ptr = u_bytes;
    spans[3].len = p->u_bytes;
    spans[4].ptr = v_bytes;
    spans[4].len = p->v_bytes;
    hash_tagged_spans(tag_out, 64U, spans, 5U);
}

static OHQC_NOINLINE OHQC_NO_STACK_PROTECTOR void ohqc_wipe_kem_stack_noinline(void) {
    uint64_t frame[4096];
#if defined(__GNUC__) || defined(__clang__)
    const void *fp = __builtin_frame_address(0);
    memset(frame, 0, sizeof(frame));
    __asm__ __volatile__("" : : "r"(frame), "r"(fp) : "memory");
#else
    ohqc_secure_wipe(frame, sizeof(frame));
#endif
}

static OHQC_ALWAYS_INLINE void ohqc_wipe_kem_stack(void) {
    ohqc_clobber_scratch_regs();
    ohqc_wipe_kem_stack_noinline();
    ohqc_compiler_barrier();
}

static OHQC_NOINLINE void encrypt_from_seed_core(
    uint8_t *u_raw_out, uint8_t *v_raw_out,
    const uint64_t *h_poly, const uint64_t *s_poly,
    const uint8_t pk_digest[32],
    const uint8_t *m, const uint8_t salt[16],
    const uint8_t enc_seed[64],
    const ohqc_suite_params_t *p) {
    static const uint8_t dom_r1[] = "OHQC-v1-R1";
    static const uint8_t dom_r2[] = "OHQC-v1-R2";
    static const uint8_t dom_e[]  = "OHQC-v1-E";

    uint64_t r1[OHQC5_WORDS];
    uint64_t r2[OHQC5_WORDS];
    uint64_t tmp_poly[OHQC5_WORDS];
    uint8_t r2_bytes[OHQC5_U_BYTES];
    uint8_t mp[OHQC5_K];
    byte_span_t r_ctx[2];
    byte_span_t e_ctx[5];

    r_ctx[0].ptr = (const uint8_t *)p->name;
    r_ctx[0].len = p->name_len;
    r_ctx[1].ptr = salt;
    r_ctx[1].len = 16U;

    sample_fixed_weight_ct_spans(r1, dom_r1, sizeof(dom_r1) - 1U, enc_seed, 64U, r_ctx, 2U, p->n, p->omega_r, p->w);
    sample_fixed_weight_ct_spans(r2, dom_r2, sizeof(dom_r2) - 1U, enc_seed, 64U, r_ctx, 2U, p->n, p->omega_r, p->w);

    /* Temporarily store r1_bytes in u_raw_out and r2_bytes in r2_bytes to stream e_ctx without malloc. */
    pack_poly_n(u_raw_out, r1, p->w, p->u_bytes);
    pack_poly_n(r2_bytes, r2, p->w, p->u_bytes);

    e_ctx[0].ptr = (const uint8_t *)p->name;
    e_ctx[0].len = p->name_len;
    e_ctx[1].ptr = pk_digest;
    e_ctx[1].len = 32U;
    e_ctx[2].ptr = salt;
    e_ctx[2].len = 16U;
    e_ctx[3].ptr = u_raw_out;
    e_ctx[3].len = p->u_bytes;
    e_ctx[4].ptr = r2_bytes;
    e_ctx[4].len = p->u_bytes;

    /* Sample e while u_raw_out still holds r1_bytes. */
    sample_fixed_weight_ct_spans(tmp_poly, dom_e, sizeof(dom_e) - 1U, enc_seed, 64U, e_ctx, 5U, p->n, p->omega_e, p->w);

    /* Now u_raw_out is free to receive the final ciphertext u!
     * Keep e in r2_bytes? Better: encode m_enc into r1 after computing u! */
    {
        uint64_t prod[OHQC5_WORDS];
        size_t i;
        ohqc_dispatch_poly_mul_mod(prod, h_poly, r2, p->w, p->n);
        for (i = 0U; i < p->w; i++) {
            r1[i] ^= prod[i];
        }
        r1[p->w - 1U] &= p->top_mask;
        pack_poly_n(u_raw_out, r1, p->w, p->u_bytes);

        /* Now r1 is free to hold m_enc! tmp_poly holds e. */
        (void)origami_aont_core(mp, m, p->k, p->name, pk_digest, salt);
        encode_rs_rm_to_words(r1, mp, p);
        ohqc_dispatch_poly_mul_mod(prod, s_poly, r2, p->w, p->n);
        for (i = 0U; i < p->v_words; i++) {
            r1[i] ^= prod[i] ^ tmp_poly[i];
        }
        pack_words_exact(v_raw_out, r1, p->v_words);
        ohqc_secure_wipe(prod, p->w * sizeof(uint64_t));
    }

    ohqc_secure_wipe(r1, p->w * sizeof(uint64_t));
    ohqc_secure_wipe(r2, p->w * sizeof(uint64_t));
    ohqc_secure_wipe(tmp_poly, p->w * sizeof(uint64_t));
    ohqc_secure_wipe(r2_bytes, p->u_bytes);
    ohqc_secure_wipe(mp, sizeof(mp));
    ohqc_wipe_leaf_stack();
}

static OHQC_NOINLINE void sk_expand_core(
    uint64_t *h_out, uint64_t *s_out, uint64_t *x_out, uint64_t *y_out,
    uint8_t *pk_bytes_out, uint8_t pk_digest_out[32],
    uint8_t z_out[32], uint8_t blind_seed_out[32],
    const uint8_t dk_seed[32], const ohqc_suite_params_t *p) {
    static const uint8_t tag_pkseed[] = "OHQC-v1-DK-PKSEED";
    static const uint8_t tag_skseed[] = "OHQC-v1-DK-SKSEED";
    static const uint8_t tag_z[]      = "OHQC-v1-DK-Z";
    static const uint8_t tag_blind[]  = "OHQC-v1-DK-BLIND";
    static const uint8_t tag_pkdig[]  = "OHQC-v1-PKDIGEST";
    static const uint8_t dom_x[]      = "OHQC-v1-SK-X";
    static const uint8_t dom_y[]      = "OHQC-v1-SK-Y";

    uint8_t seed_pk[32];
    uint8_t sk_seed[32];
    byte_span_t spans[3];
    byte_span_t ptag_span;
    size_t i;

    spans[1].ptr = (const uint8_t *)p->name;
    spans[1].len = p->name_len;
    spans[2].ptr = dk_seed;
    spans[2].len = 32U;

    spans[0].ptr = tag_pkseed;
    spans[0].len = sizeof(tag_pkseed) - 1U;
    hash_tagged_spans(seed_pk, 32U, spans, 3U);

    spans[0].ptr = tag_skseed;
    spans[0].len = sizeof(tag_skseed) - 1U;
    hash_tagged_spans(sk_seed, 32U, spans, 3U);

    if (z_out != NULL) {
        spans[0].ptr = tag_z;
        spans[0].len = sizeof(tag_z) - 1U;
        hash_tagged_spans(z_out, 32U, spans, 3U);
    }

    if (blind_seed_out != NULL) {
        spans[0].ptr = tag_blind;
        spans[0].len = sizeof(tag_blind) - 1U;
        hash_tagged_spans(blind_seed_out, 32U, spans, 3U);
    }

    expand_h_poly(h_out, seed_pk, p);

    ptag_span.ptr = (const uint8_t *)p->name;
    ptag_span.len = p->name_len;
    sample_fixed_weight_ct_spans(x_out, dom_x, sizeof(dom_x) - 1U, sk_seed, 32U, &ptag_span, 1U, p->n, p->omega, p->w);
    sample_fixed_weight_ct_spans(y_out, dom_y, sizeof(dom_y) - 1U, sk_seed, 32U, &ptag_span, 1U, p->n, p->omega, p->w);

    ohqc_dispatch_poly_mul_mod(s_out, h_out, y_out, p->w, p->n);
    for (i = 0U; i < p->w; i++) {
        s_out[i] ^= x_out[i];
    }
    s_out[p->w - 1U] &= p->top_mask;

    memcpy(pk_bytes_out, seed_pk, 32U);
    pack_poly_n(pk_bytes_out + 32U, s_out, p->w, p->u_bytes);

    if (pk_digest_out != NULL) {
        spans[0].ptr = tag_pkdig;
        spans[0].len = sizeof(tag_pkdig) - 1U;
        spans[1].ptr = pk_bytes_out;
        spans[1].len = p->pk_bytes;
        hash_tagged_spans(pk_digest_out, 32U, spans, 2U);
    }

    ohqc_secure_wipe(seed_pk, sizeof(seed_pk));
    ohqc_secure_wipe(sk_seed, sizeof(sk_seed));
    ohqc_wipe_leaf_stack();
}

static int pk_parse_core(
    uint64_t *h_out, uint64_t *s_out,
    uint8_t *pk_bytes_out, uint8_t pk_digest_out[32],
    const uint8_t *pk_in, const ohqc_suite_params_t *p) {
    static const uint8_t tag_pkdig[] = "OHQC-v1-PKDIGEST";
    unsigned int rem_bits = (unsigned int)(p->n & 7U);
    uint8_t unused_mask = (uint8_t)((0xFFU << rem_bits) & 0xFFU);
    byte_span_t spans[2];

    if ((pk_in[p->pk_bytes - 1U] & unused_mask) != 0U) {
        return -1;
    }

    memcpy(pk_bytes_out, pk_in, p->pk_bytes);
    expand_h_poly(h_out, pk_bytes_out, p);
    unpack_poly_n(s_out, pk_bytes_out + 32U, p->u_bytes, p->w, p->top_mask);

    spans[0].ptr = tag_pkdig;
    spans[0].len = sizeof(tag_pkdig) - 1U;
    spans[1].ptr = pk_bytes_out;
    spans[1].len = p->pk_bytes;
    hash_tagged_spans(pk_digest_out, 32U, spans, 2U);
    return 0;
}

static OHQC_NOINLINE void encaps_pk_derand_core(
    uint8_t *ct_out, uint8_t ss_out[32],
    const uint64_t *h_poly, const uint64_t *s_poly,
    const uint8_t pk_digest[32],
    const uint8_t *coins, const ohqc_suite_params_t *p) {
    static const uint8_t tag_g[]     = "OHQC-v1-G";
    static const uint8_t tag_kreal[] = "OHQC-v1-KREAL";

    uint8_t m[OHQC5_K];
    uint8_t salt[16];
    uint8_t enc_seed[64];
    byte_span_t spans[5];

    ohqc_copy_bytes_ct(m, coins, p->k);
    memcpy(salt, coins + p->k, 16U);

    spans[0].ptr = tag_g;
    spans[0].len = sizeof(tag_g) - 1U;
    spans[1].ptr = (const uint8_t *)p->name;
    spans[1].len = p->name_len;
    spans[2].ptr = pk_digest;
    spans[2].len = 32U;
    spans[3].ptr = salt;
    spans[3].len = 16U;
    spans[4].ptr = m;
    spans[4].len = p->k;
    hash_tagged_spans(enc_seed, 64U, spans, 5U);

    encrypt_from_seed_core(ct_out, ct_out + p->u_bytes, h_poly, s_poly, pk_digest, m, salt, enc_seed, p);
    memcpy(ct_out + p->u_bytes + p->v_bytes, salt, 16U);

    spans[0].ptr = tag_kreal;
    spans[0].len = sizeof(tag_kreal) - 1U;
    spans[1].ptr = (const uint8_t *)p->name;
    spans[1].len = p->name_len;
    spans[2].ptr = pk_digest;
    spans[2].len = 32U;
    spans[3].ptr = m;
    spans[3].len = p->k;
    spans[4].ptr = ct_out;
    spans[4].len = p->ct_bytes;
    hash_tagged_spans(ss_out, 32U, spans, 5U);

    ohqc_secure_wipe(m, sizeof(m));
    ohqc_secure_wipe(salt, sizeof(salt));
    ohqc_secure_wipe(enc_seed, sizeof(enc_seed));
}

static OHQC_NOINLINE void decaps_core(
    uint8_t ss_out[32],
    const uint8_t *ct_bytes,
    const uint64_t *h_poly, const uint64_t *s_poly, const uint64_t *y_poly,
    const uint8_t pk_digest[32], const uint8_t z_secret[32], const uint8_t blind_seed[32],
    const ohqc_suite_params_t *p) {
    static const uint8_t tag_g[]        = "OHQC-v1-G";
    static const uint8_t tag_hct[]      = "OHQC-v1-HCT";
    static const uint8_t tag_blindkey[] = "OHQC-v1-BLINDKEY";
    static const uint8_t tag_kreal[]    = "OHQC-v1-KREAL";
    static const uint8_t tag_krej[]     = "OHQC-v1-KREJ";

    const uint8_t *u_raw = ct_bytes;
    const uint8_t *v_raw = ct_bytes + p->u_bytes;
    const uint8_t *salt  = ct_bytes + p->u_bytes + p->v_bytes;

    uint64_t poly_a[OHQC5_WORDS];
    uint64_t poly_b[OHQC5_WORDS];
    uint8_t u_p[OHQC5_U_BYTES];
    uint8_t v_p[OHQC5_V_BYTES];
    uint8_t rx[OHQC5_N1];
    uint16_t margins[OHQC5_N1];
    uint8_t mp[OHQC5_K];
    uint8_t m[OHQC5_K];
    uint8_t enc_seed_p[64];
    uint8_t h_ct[32];
    uint8_t blind_out[128];
    uint64_t rho_orig[8];
    uint64_t orig_tag_ct[8];
    uint64_t orig_tag_p[8];
    uint8_t kmac_tag_ct[64];
    uint8_t kmac_tag_p[64];
    uint8_t k_real[32];
    uint8_t k_rej[32];
    byte_span_t spans[5];
    unsigned int rem_bits = (unsigned int)(p->n & 7U);
    uint8_t unused_mask = (uint8_t)((0xFFU << rem_bits) & 0xFFU);
    uint32_t bad_bits = (uint32_t)(u_raw[p->u_bytes - 1U] & unused_mask);
    uint32_t canon_ok = 1U ^ ((bad_bits | (0U - bad_bits)) >> 31U);
    uint32_t rs_ok, orig_eq, kmac_eq, valid;
    uint64_t orig_diff = 0ULL;
    uint8_t sel_mask;
    size_t i;

    /* 1. Compute w = v ^ (y * u) */
    unpack_poly_n(poly_a, u_raw, p->u_bytes, p->w, p->top_mask);
    ohqc_dispatch_poly_mul_mod(poly_b, y_poly, poly_a, p->w, p->n);
    unpack_words_exact(poly_a, v_raw, p->v_words);
    for (i = 0U; i < p->v_words; i++) {
        poly_b[i] ^= poly_a[i];
    }

    /* 2. Decode Dup_m-RM(1,7) + Soft-Margin GMD-RS + OrigamiAONTInv */
    ohqc_dispatch_fht128_decode(rx, margins, poly_b, p->n1, p->m_dup);
    rs_ok = ohqc_dispatch_gmd_rs_decode_ct(
        mp, rx, margins, poly_b, p->n1, p->k, p->delta, p->m_dup, p->rs_gen);
    (void)origami_aont_inv_core(m, mp, p->k, p->name, pk_digest, salt);

    /* 3. Unconditional Fujisaki-Okamoto re-encryption */
    spans[0].ptr = tag_g;
    spans[0].len = sizeof(tag_g) - 1U;
    spans[1].ptr = (const uint8_t *)p->name;
    spans[1].len = p->name_len;
    spans[2].ptr = pk_digest;
    spans[2].len = 32U;
    spans[3].ptr = salt;
    spans[3].len = 16U;
    spans[4].ptr = m;
    spans[4].len = p->k;
    hash_tagged_spans(enc_seed_p, 64U, spans, 5U);

    encrypt_from_seed_core(u_p, v_p, h_poly, s_poly, pk_digest, m, salt, enc_seed_p, p);

    /* 4. Dual blinded accumulators */
    spans[0].ptr = tag_hct;
    spans[0].len = sizeof(tag_hct) - 1U;
    spans[1].ptr = (const uint8_t *)p->name;
    spans[1].len = p->name_len;
    spans[2].ptr = ct_bytes;
    spans[2].len = p->ct_bytes;
    hash_tagged_spans(h_ct, 32U, spans, 3U);

    spans[0].ptr = tag_blindkey;
    spans[0].len = sizeof(tag_blindkey) - 1U;
    spans[1].ptr = (const uint8_t *)p->name;
    spans[1].len = p->name_len;
    spans[2].ptr = blind_seed;
    spans[2].len = 32U;
    spans[3].ptr = h_ct;
    spans[3].len = 32U;
    hash_tagged_spans(blind_out, 128U, spans, 4U);

    for (i = 0U; i < 8U; i++) {
        rho_orig[i] = ohqc_load_le64(&blind_out[i * 8U]);
    }
    ohqc_origami_acc_eval(orig_tag_ct, u_raw, p->u_bytes, v_raw, p->v_bytes, rho_orig);
    ohqc_origami_acc_eval(orig_tag_p, u_p, p->u_bytes, v_p, p->v_bytes, rho_orig);
    for (i = 0U; i < 8U; i++) {
        orig_diff |= orig_tag_ct[i] ^ orig_tag_p[i];
    }
    orig_eq = (uint32_t)(1ULL & (~(orig_diff | (0ULL - orig_diff)) >> 63U));

    keyed_shake256_acc_eval(kmac_tag_ct, p, u_raw, v_raw, &blind_out[64U]);
    keyed_shake256_acc_eval(kmac_tag_p, p, u_p, v_p, &blind_out[64U]);
    kmac_eq = ohqc_ct_eq(kmac_tag_ct, kmac_tag_p, 64U);

    valid = orig_eq & kmac_eq & canon_ok & rs_ok;

    /* 5. Constant-time implicit rejection key selection */
    spans[0].ptr = tag_kreal;
    spans[0].len = sizeof(tag_kreal) - 1U;
    spans[1].ptr = (const uint8_t *)p->name;
    spans[1].len = p->name_len;
    spans[2].ptr = pk_digest;
    spans[2].len = 32U;
    spans[3].ptr = m;
    spans[3].len = p->k;
    spans[4].ptr = ct_bytes;
    spans[4].len = p->ct_bytes;
    hash_tagged_spans(k_real, 32U, spans, 5U);

    spans[0].ptr = tag_krej;
    spans[0].len = sizeof(tag_krej) - 1U;
    spans[1].ptr = (const uint8_t *)p->name;
    spans[1].len = p->name_len;
    spans[2].ptr = pk_digest;
    spans[2].len = 32U;
    spans[3].ptr = z_secret;
    spans[3].len = 32U;
    spans[4].ptr = ct_bytes;
    spans[4].len = p->ct_bytes;
    hash_tagged_spans(k_rej, 32U, spans, 5U);

    sel_mask = (uint8_t)(0U - valid);
    for (i = 0U; i < 32U; i++) {
        uint32_t sm = (uint32_t)sel_mask;
        ss_out[i] = (uint8_t)((uint32_t)k_rej[i] ^ (sm & ((uint32_t)k_real[i] ^ (uint32_t)k_rej[i])));
    }

    ohqc_secure_wipe(poly_a, p->w * sizeof(uint64_t));
    ohqc_secure_wipe(poly_b, p->w * sizeof(uint64_t));
    ohqc_secure_wipe(u_p, p->u_bytes);
    ohqc_secure_wipe(v_p, p->v_bytes);
    ohqc_secure_wipe(rx, sizeof(rx));
    ohqc_secure_wipe(margins, sizeof(margins));
    ohqc_secure_wipe(mp, sizeof(mp));
    ohqc_secure_wipe(m, sizeof(m));
    ohqc_secure_wipe(enc_seed_p, sizeof(enc_seed_p));
    ohqc_secure_wipe(h_ct, sizeof(h_ct));
    ohqc_secure_wipe(blind_out, sizeof(blind_out));
    ohqc_secure_wipe(rho_orig, sizeof(rho_orig));
    ohqc_secure_wipe(orig_tag_ct, sizeof(orig_tag_ct));
    ohqc_secure_wipe(orig_tag_p, sizeof(orig_tag_p));
    ohqc_secure_wipe(kmac_tag_ct, sizeof(kmac_tag_ct));
    ohqc_secure_wipe(kmac_tag_p, sizeof(kmac_tag_p));
    ohqc_secure_wipe(k_real, sizeof(k_real));
    ohqc_secure_wipe(k_rej, sizeof(k_rej));
    ohqc_wipe_kem_stack();
}

/* =========================================================================
 * 8. Public OHQC-1, OHQC-3, and OHQC-5 Entry Points
 * ========================================================================= */

/* NOLINTBEGIN(bugprone-macro-parentheses) */
#define OHQC_DEFINE_LEVEL_API(LVL, PK_T, SK_T, PARAMS) \
    int ohqc##LVL##_sk_expand(SK_T *out_sk, const uint8_t dk_seed[32]) { \
        if (out_sk == NULL || dk_seed == NULL) { \
            return -1; \
        } \
        sk_expand_core(out_sk->h, out_sk->s, out_sk->x, out_sk->y, \
                       out_sk->pk_bytes, out_sk->pk_digest, \
                       out_sk->z, out_sk->blind_seed, dk_seed, &(PARAMS)); \
        ohqc_wipe_kem_stack(); \
        ohqc_clobber_scratch_regs(); \
        return 0; \
    } \
    void ohqc##LVL##_sk_zeroize(SK_T *sk) { \
        ohqc_zeroize(sk, sizeof(*sk)); \
    } \
    int ohqc##LVL##_pk_parse(PK_T *out_pk, const uint8_t pk_bytes[OHQC##LVL##_PUBLIC_KEY_SIZE]) { \
        int rc; \
        if (out_pk == NULL || pk_bytes == NULL) { \
            return -1; \
        } \
        rc = pk_parse_core(out_pk->h, out_pk->s, out_pk->pk_bytes, out_pk->pk_digest, pk_bytes, &(PARAMS)); \
        if (rc != 0) { \
            ohqc_secure_wipe(out_pk, sizeof(*out_pk)); \
        } \
        ohqc_clobber_scratch_regs(); \
        return rc; \
    } \
    int ohqc##LVL##_keygen_derand( \
        uint8_t pk[OHQC##LVL##_PUBLIC_KEY_SIZE], \
        uint8_t dk_seed[32], \
        const uint8_t seed[32]) { \
        uint64_t h_poly[OHQC##LVL##_WORDS]; \
        uint64_t s_poly[OHQC##LVL##_WORDS]; \
        uint64_t x_poly[OHQC##LVL##_WORDS]; \
        uint64_t y_poly[OHQC##LVL##_WORDS]; \
        uint8_t seed_copy[32]; \
        if (pk == NULL || dk_seed == NULL || seed == NULL) { \
            return -1; \
        } \
        ohqc_copy_bytes_ct(seed_copy, seed, 32U); \
        sk_expand_core(h_poly, s_poly, x_poly, y_poly, pk, NULL, NULL, NULL, seed_copy, &(PARAMS)); \
        ohqc_copy_bytes_ct(dk_seed, seed_copy, 32U); \
        ohqc_secure_wipe(seed_copy, sizeof(seed_copy)); \
        ohqc_secure_wipe(h_poly, sizeof(h_poly)); \
        ohqc_secure_wipe(s_poly, sizeof(s_poly)); \
        ohqc_secure_wipe(x_poly, sizeof(x_poly)); \
        ohqc_secure_wipe(y_poly, sizeof(y_poly)); \
        ohqc_wipe_kem_stack(); \
        ohqc_clobber_scratch_regs(); \
        return 0; \
    } \
    int ohqc##LVL##_keygen(uint8_t pk[OHQC##LVL##_PUBLIC_KEY_SIZE], uint8_t dk_seed[32]) { \
        uint8_t seed[32]; \
        int rc; \
        if (pk == NULL || dk_seed == NULL) { \
            return -1; \
        } \
        if (ohqc_randombytes(seed, sizeof(seed)) != 0) { \
            return -1; \
        } \
        rc = ohqc##LVL##_keygen_derand(pk, dk_seed, seed); \
        ohqc_secure_wipe(seed, sizeof(seed)); \
        ohqc_clobber_scratch_regs(); \
        return rc; \
    } \
    int ohqc##LVL##_encaps_pk_derand( \
        uint8_t ct[OHQC##LVL##_CIPHERTEXT_SIZE], \
        uint8_t ss[32], \
        const PK_T *pk, \
        const uint8_t coins[OHQC##LVL##_COINS_SIZE]) { \
        if (ct == NULL || ss == NULL || pk == NULL || coins == NULL) { \
            return -1; \
        } \
        encaps_pk_derand_core(ct, ss, pk->h, pk->s, pk->pk_digest, coins, &(PARAMS)); \
        ohqc_wipe_kem_stack(); \
        ohqc_clobber_scratch_regs(); \
        return 0; \
    } \
    int ohqc##LVL##_encaps_pk( \
        uint8_t ct[OHQC##LVL##_CIPHERTEXT_SIZE], \
        uint8_t ss[32], \
        const PK_T *pk) { \
        uint8_t coins[OHQC##LVL##_COINS_SIZE]; \
        int rc; \
        if (ct == NULL || ss == NULL || pk == NULL) { \
            return -1; \
        } \
        if (ohqc_randombytes(coins, sizeof(coins)) != 0) { \
            return -1; \
        } \
        rc = ohqc##LVL##_encaps_pk_derand(ct, ss, pk, coins); \
        ohqc_secure_wipe(coins, sizeof(coins)); \
        ohqc_clobber_scratch_regs(); \
        return rc; \
    } \
    int ohqc##LVL##_encaps_derand( \
        uint8_t ct[OHQC##LVL##_CIPHERTEXT_SIZE], \
        uint8_t ss[32], \
        const uint8_t pk[OHQC##LVL##_PUBLIC_KEY_SIZE], \
        const uint8_t coins[OHQC##LVL##_COINS_SIZE]) { \
        PK_T parsed; \
        if (ct == NULL || ss == NULL || pk == NULL || coins == NULL) { \
            return -1; \
        } \
        if (pk_parse_core(parsed.h, parsed.s, parsed.pk_bytes, parsed.pk_digest, pk, &(PARAMS)) != 0) { \
            ohqc_secure_wipe(&parsed, sizeof(parsed)); \
            return -1; \
        } \
        encaps_pk_derand_core(ct, ss, parsed.h, parsed.s, parsed.pk_digest, coins, &(PARAMS)); \
        ohqc_secure_wipe(&parsed, sizeof(parsed)); \
        ohqc_wipe_kem_stack(); \
        ohqc_clobber_scratch_regs(); \
        return 0; \
    } \
    int ohqc##LVL##_encaps( \
        uint8_t ct[OHQC##LVL##_CIPHERTEXT_SIZE], \
        uint8_t ss[32], \
        const uint8_t pk[OHQC##LVL##_PUBLIC_KEY_SIZE]) { \
        PK_T parsed; \
        uint8_t coins[OHQC##LVL##_COINS_SIZE]; \
        if (ct == NULL || ss == NULL || pk == NULL) { \
            return -1; \
        } \
        if (pk_parse_core(parsed.h, parsed.s, parsed.pk_bytes, parsed.pk_digest, pk, &(PARAMS)) != 0) { \
            ohqc_secure_wipe(&parsed, sizeof(parsed)); \
            return -1; \
        } \
        if (ohqc_randombytes(coins, sizeof(coins)) != 0) { \
            ohqc_secure_wipe(&parsed, sizeof(parsed)); \
            return -1; \
        } \
        encaps_pk_derand_core(ct, ss, parsed.h, parsed.s, parsed.pk_digest, coins, &(PARAMS)); \
        ohqc_secure_wipe(coins, sizeof(coins)); \
        ohqc_secure_wipe(&parsed, sizeof(parsed)); \
        ohqc_wipe_kem_stack(); \
        ohqc_clobber_scratch_regs(); \
        return 0; \
    } \
    int ohqc##LVL##_decaps( \
        uint8_t ss[32], \
        const uint8_t ct[OHQC##LVL##_CIPHERTEXT_SIZE], \
        const SK_T *sk) { \
        if (ss == NULL || ct == NULL || sk == NULL) { \
            return -1; \
        } \
        decaps_core(ss, ct, sk->h, sk->s, sk->y, sk->pk_digest, sk->z, sk->blind_seed, &(PARAMS)); \
        ohqc_wipe_kem_stack(); \
        ohqc_clobber_scratch_regs(); \
        return 0; \
    } \
    int ohqc##LVL##_decaps_seed( \
        uint8_t ss[32], \
        const uint8_t ct[OHQC##LVL##_CIPHERTEXT_SIZE], \
        const uint8_t dk_seed[32]) { \
        SK_T sk; \
        if (ss == NULL || ct == NULL || dk_seed == NULL) { \
            return -1; \
        } \
        sk_expand_core(sk.h, sk.s, sk.x, sk.y, sk.pk_bytes, sk.pk_digest, sk.z, sk.blind_seed, dk_seed, &(PARAMS)); \
        decaps_core(ss, ct, sk.h, sk.s, sk.y, sk.pk_digest, sk.z, sk.blind_seed, &(PARAMS)); \
        ohqc_secure_wipe(&sk, sizeof(sk)); \
        ohqc_wipe_kem_stack(); \
        ohqc_clobber_scratch_regs(); \
        return 0; \
    }

OHQC_DEFINE_LEVEL_API(1, ohqc1_pk_t, ohqc1_sk_t, g_params_ohqc1)
OHQC_DEFINE_LEVEL_API(3, ohqc3_pk_t, ohqc3_sk_t, g_params_ohqc3)
OHQC_DEFINE_LEVEL_API(5, ohqc5_pk_t, ohqc5_sk_t, g_params_ohqc5)
/* NOLINTEND(bugprone-macro-parentheses) */
