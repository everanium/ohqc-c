/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#if !defined(_WIN32) && !defined(_POSIX_C_SOURCE)
#define _POSIX_C_SOURCE 200809L /* NOLINT(bugprone-reserved-identifier,cert-dcl37-c,cert-dcl51-cpp) */
#endif

#include "ohqc.h"
#include "ohqc_internal.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#if defined(_WIN32)
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#define OHQC_HAS_PTHREAD_TEST 0
#else
#include <pthread.h>
#define OHQC_HAS_PTHREAD_TEST 1
#endif

/* =========================================================================
 * SUPERCOP & PQClean C99 Wrapper Includes (Macro-Aliased for Testing)
 * ========================================================================= */

#define crypto_kem_keypair supercop_ohqc1_keypair
#define crypto_kem_enc     supercop_ohqc1_enc
#define crypto_kem_dec     supercop_ohqc1_dec
#include "supercop/crypto_kem/ohqc1/ref/kem.c" /* NOLINT(bugprone-suspicious-include) */
#undef crypto_kem_keypair
#undef crypto_kem_enc
#undef crypto_kem_dec
#undef CRYPTO_SECRETKEYBYTES
#undef CRYPTO_PUBLICKEYBYTES
#undef CRYPTO_CIPHERTEXTBYTES
#undef CRYPTO_BYTES
#undef CRYPTO_VERSION

#define crypto_kem_keypair supercop_ohqc3_keypair
#define crypto_kem_enc     supercop_ohqc3_enc
#define crypto_kem_dec     supercop_ohqc3_dec
#include "supercop/crypto_kem/ohqc3/ref/kem.c" /* NOLINT(bugprone-suspicious-include) */
#undef crypto_kem_keypair
#undef crypto_kem_enc
#undef crypto_kem_dec
#undef CRYPTO_SECRETKEYBYTES
#undef CRYPTO_PUBLICKEYBYTES
#undef CRYPTO_CIPHERTEXTBYTES
#undef CRYPTO_BYTES
#undef CRYPTO_VERSION

#define crypto_kem_keypair supercop_ohqc5_keypair
#define crypto_kem_enc     supercop_ohqc5_enc
#define crypto_kem_dec     supercop_ohqc5_dec
#include "supercop/crypto_kem/ohqc5/ref/kem.c" /* NOLINT(bugprone-suspicious-include) */
#undef crypto_kem_keypair
#undef crypto_kem_enc
#undef crypto_kem_dec
#undef CRYPTO_SECRETKEYBYTES
#undef CRYPTO_PUBLICKEYBYTES
#undef CRYPTO_CIPHERTEXTBYTES
#undef CRYPTO_BYTES
#undef CRYPTO_VERSION

#include "pqclean/crypto_kem/ohqc-1/clean/kem.c" /* NOLINT(bugprone-suspicious-include) */
#include "pqclean/crypto_kem/ohqc-3/clean/kem.c" /* NOLINT(bugprone-suspicious-include) */
#include "pqclean/crypto_kem/ohqc-5/clean/kem.c" /* NOLINT(bugprone-suspicious-include) */

/* =========================================================================
 * Test Utilities & Compact Self-Contained FIPS 180-4 SHA-256
 * ========================================================================= */

static int g_failures = 0;
static volatile uint8_t g_bench_sink = 0U;

static void check_true(const char *label, int cond) {
    if (!cond) {
        (void)fprintf(stderr, "FAIL: %s\n", label);
        g_failures++;
    }
}

static uint8_t hex_nibble(char c) {
    if (c >= '0' && c <= '9') {
        return (uint8_t)(c - '0');
    }
    if (c >= 'a' && c <= 'f') {
        return (uint8_t)(c - 'a' + 10);
    }
    if (c >= 'A' && c <= 'F') {
        return (uint8_t)(c - 'A' + 10);
    }
    return 0U;
}

static void decode_hex(uint8_t *out, const char *hex, size_t n_bytes) {
    size_t i;
    for (i = 0U; i < n_bytes; i++) {
        uint32_t hi = (uint32_t)hex_nibble(hex[2U * i]);
        uint32_t lo = (uint32_t)hex_nibble(hex[2U * i + 1U]);
        out[i] = (uint8_t)((hi << 4U) | lo);
    }
}

static uint32_t rotr32(uint32_t x, unsigned int r) {
    return (x >> r) | (x << (32U - r));
}

static void sha256_compress(uint32_t h[8], const uint8_t block[64]) {
    static const uint32_t k256[64] = {
        0x428a2f98U, 0x71374491U, 0xb5c0fbcfU, 0xe9b5dba5U, 0x3956c25bU, 0x59f111f1U, 0x923f82a4U, 0xab1c5ed5U,
        0xd807aa98U, 0x12835b01U, 0x243185beU, 0x550c7dc3U, 0x72be5d74U, 0x80deb1feU, 0x9bdc06a7U, 0xc19bf174U,
        0xe49b69c1U, 0xefbe4786U, 0x0fc19dc6U, 0x240ca1ccU, 0x2de92c6fU, 0x4a7484aaU, 0x5cb0a9dcU, 0x76f988daU,
        0x983e5152U, 0xa831c66dU, 0xb00327c8U, 0xbf597fc7U, 0xc6e00bf3U, 0xd5a79147U, 0x06ca6351U, 0x14292967U,
        0x27b70a85U, 0x2e1b2138U, 0x4d2c6dfcU, 0x53380d13U, 0x650a7354U, 0x766a0abbU, 0x81c2c92eU, 0x92722c85U,
        0xa2bfe8a1U, 0xa81a664bU, 0xc24b8b70U, 0xc76c51a3U, 0xd192e819U, 0xd6990624U, 0xf40e3585U, 0x106aa070U,
        0x19a4c116U, 0x1e376c08U, 0x2748774cU, 0x34b0bcb5U, 0x391c0cb3U, 0x4ed8aa4aU, 0x5b9cca4fU, 0x682e6ff3U,
        0x748f82eeU, 0x78a5636fU, 0x84c87814U, 0x8cc70208U, 0x90befffaU, 0xa4506cebU, 0xbef9a3f7U, 0xc67178f2U
    };
    uint32_t w[64];
    uint32_t a = h[0], b = h[1], c = h[2], d = h[3];
    uint32_t e = h[4], f = h[5], g = h[6], hh = h[7];
    size_t i;

    for (i = 0U; i < 16U; i++) {
        w[i] = ((uint32_t)block[4U * i] << 24U) |
               ((uint32_t)block[4U * i + 1U] << 16U) |
               ((uint32_t)block[4U * i + 2U] << 8U) |
               ((uint32_t)block[4U * i + 3U]);
    }
    for (i = 16U; i < 64U; i++) {
        uint32_t s0 = rotr32(w[i - 15U], 7U) ^ rotr32(w[i - 15U], 18U) ^ (w[i - 15U] >> 3U);
        uint32_t s1 = rotr32(w[i - 2U], 17U) ^ rotr32(w[i - 2U], 19U) ^ (w[i - 2U] >> 10U);
        w[i] = w[i - 16U] + s0 + w[i - 7U] + s1;
    }
    for (i = 0U; i < 64U; i++) {
        uint32_t s1 = rotr32(e, 6U) ^ rotr32(e, 11U) ^ rotr32(e, 25U);
        uint32_t ch = (e & f) ^ ((~e) & g);
        uint32_t t1 = hh + s1 + ch + k256[i] + w[i];
        uint32_t s0 = rotr32(a, 2U) ^ rotr32(a, 13U) ^ rotr32(a, 22U);
        uint32_t maj = (a & b) ^ (a & c) ^ (b & c);
        uint32_t t2 = s0 + maj;
        hh = g;
        g = f;
        f = e;
        e = d + t1;
        d = c;
        c = b;
        b = a;
        a = t1 + t2;
    }
    h[0] += a;
    h[1] += b;
    h[2] += c;
    h[3] += d;
    h[4] += e;
    h[5] += f;
    h[6] += g;
    h[7] += hh;
}

static void test_sha256(uint8_t out[32], const uint8_t *in, size_t len) {
    uint32_t h[8] = {
        0x6a09e667U, 0xbb67ae85U, 0x3c6ef372U, 0xa54ff53aU,
        0x510e527fU, 0x9b05688cU, 0x1f83d9abU, 0x5be0cd19U
    };
    uint8_t tail[128];
    uint64_t bit_len = (uint64_t)len * 8ULL;
    size_t full = len / 64U;
    size_t rem = len - full * 64U;
    size_t pad_len = (rem < 56U) ? 64U : 128U;
    size_t i;

    for (i = 0U; i < full; i++) {
        sha256_compress(h, &in[i * 64U]);
    }
    memset(tail, 0, sizeof(tail));
    if (rem > 0U) {
        memcpy(tail, &in[full * 64U], rem);
    }
    tail[rem] = 0x80U;
    for (i = 0U; i < 8U; i++) {
        tail[pad_len - 1U - i] = (uint8_t)(bit_len >> (i * 8U));
    }
    sha256_compress(h, tail);
    if (pad_len == 128U) {
        sha256_compress(h, tail + 64U);
    }
    for (i = 0U; i < 8U; i++) {
        out[4U * i + 0U] = (uint8_t)(h[i] >> 24U);
        out[4U * i + 1U] = (uint8_t)(h[i] >> 16U);
        out[4U * i + 2U] = (uint8_t)(h[i] >> 8U);
        out[4U * i + 3U] = (uint8_t)(h[i]);
    }
}

/* =========================================================================
 * Canonical KAT Vectors (from kat_vectors.json)
 * ========================================================================= */

typedef struct {
    int level;
    int index;
    const char *dk_seed_hex;
    const char *coins_hex;
    const char *pk_sha256_hex;
    const char *pk_head32_hex;
    const char *pk_tail16_hex;
    const char *ct_sha256_hex;
    const char *ct_head32_hex;
    const char *ct_tail16_hex;
    const char *ss_hex;
    const char *ss_tamper_u_hex;
    const char *ss_noncanon_u_hex;
    const char *ss_tamper_salt_hex;
} kem_kat_vec_t;

static const kem_kat_vec_t g_kem_kats[6] = {
    {
        1, 0,
        "d848685473143a1922e2467bf1ea79144f77f7c41a666be2446875f6c455800f",
        "528d04971565572b81a75a2b783da4f5715df198763935e2409c41671b9d65b7",
        "1e8956351f163644b4d0a2d0f9e1d9a5c92219a08edbb031a6638042141e5c23",
        "c5604fa13dc5a08abda09155530dc7d7a3c528534760b08ea82e176670234869",
        "84bf6f6ade7df104dc1e15a344f74510",
        "c597d87e1dbbc25c2e0a391233231384e03b82d6c5ef5e7cfd9c5886c14b7e89",
        "0a70daf862b9d05c15d077277da33474a3e80c6dcdcd150cecf255c848bd5504",
        "715df198763935e2409c41671b9d65b7",
        "8bf9b4c2ddb6f0747e2ddcbacdeab52fb29277f9c1915186f3a42933d160b53c",
        "0b9bba759bca00260b4233efd52258ba73cd19d812d79e4faf4b793e314594a8",
        "a62541577154e32b5c90a57a0a5514e00f799d6f82b4c8c170b5fdd9b97a5f94",
        "9d3ed2dc9d1add4e66905dd799b288ac59439de21e97b124eb39148261e5533c"
    },
    {
        1, 1,
        "82b669728595fea794b4a217208a7bf67fd02efb24c51769d92a090d28e0c73c",
        "f91c8083291b7c2100087b1954d6a4a1d181dccd0d31d9a96abdbbb9f937e9e3",
        "90a314376af6a0d898f7952a3505137cfb863bbc3ef2f03a740203c5bf9a516f",
        "9b060342790f6f420d549c89ba2e6749832605312d72f14877f1c49ced727440",
        "abc4a246414801a0d64fe6846a9ce406",
        "1e72b0e025889bdf1f58a6525af9edc82552e90c751d065e145a0cf4be293e49",
        "bbc5c38a4c23aa2adc186ec9741959089402c675390f0d998eee04a2bbfb4593",
        "d181dccd0d31d9a96abdbbb9f937e9e3",
        "3d0c5cb55e621cc0049dc472ec021907db0dfc46d2ea7550af44699d5577599f",
        "2652bf35f1dcfac6507ab4aa968ff57d75ada156de309b532b7767d354d4c7ed",
        "7b70f0a560336fafe95e969ec1b1a34799a017ff8013df8f9ef967da27586599",
        "bed1006c12bb4d822b3dc3b0365a78e5bcd4d3f5005221b4654e30276426fc4b"
    },
    {
        3, 0,
        "32106fe12d3df4ecf128f30eb841f80a0ca7e24b90974d425efc8334b70beefe",
        "8241ccf3d177a33423bf79285d3b690fb87c05d88ddf973a4569fcba8c64c45a5896587a97edbbea",
        "e95cf9f83ca14358f92ba4c98f4a7c8032d12879cc59a104621e20dc6fdcb92e",
        "eb6daa7250298987bbdab4d3f30788f552f11555121bf7fa82b1de7f28ccac10",
        "fca42815e55019fa3762ea2e31c2dd00",
        "919ca443b2efa5b3ed32d886adf450fa689ce9457b9ae26e652eba9c0b00001b",
        "2e6e94aed5fea656610036fdbd2f466c36169b00aa518af7f453167efe859720",
        "4569fcba8c64c45a5896587a97edbbea",
        "d4780a48c87be192e74f17c9ef8359b5a000020e051ba0c09801678ed9c6eb65",
        "b81bbd355eff733a533e2509d7ef0457d09596f6f29ba4853a1d1b6c2b7827e0",
        "6714eeea3f38c29a0c48660d44ea29d3fbca53fa46297616f9277f7403f6a54f",
        "359686772d289f42abdf1d042d3ca111c391ba354e365fd4ed53cb127951ea45"
    },
    {
        3, 1,
        "c6052e1bcd00bb57fc5d695094b16ebed29be3d2cb679f53f1bf638e09bcd898",
        "77e45db87a7113bfbc20d17aa25667691fe3011d0abc7f41a751d15ff9d0d484b89a86ef99d2555b",
        "db593a3733e9d6278634406e774ea0e4f3b8a5ef9773cb0c6ca8e2afbd6fb4fc",
        "6238e2e12c883189507c07cf5e0f24afae302a64a5943ff1ea6e3a763e70f4e6",
        "000620a5a8f233f32231fcdf8c318500",
        "f10c6e61272b1b77ff9e360a1dbc523d5d80537eb6266dc6ec30711ece335673",
        "5030f1ece6d4a038825306de8df59b46ef38c3aabe99873a2423be871310791d",
        "a751d15ff9d0d484b89a86ef99d2555b",
        "b6be0dad4df9d313f3df6988289dca1fa5bad9070536793648c78e3382bcfe65",
        "e57b5b2f0b4725299ca67f74be4e16f67173f40f1d486eb73971b2f366bf6523",
        "d7262f962b3d4e74cdbdee569e73cd420d1c2de94358865441fe3196c9d5e5f7",
        "69c4ae96a568c77d22651b90d2a721054237dbf6da6f9b6733120c2549a7ac07"
    },
    {
        5, 0,
        "738ced9be9d82c3df843fec91dddb319c02168d674078af10c9dd29ad2eb5bbe",
        "ff052b2dedd9909af2d3d004a8ff4229bbec16253fb51a5a1d7e7fd5f7e735f73bf664121e222be9536a204f089c3c0b",
        "e39a96e81ee5da39f6c4eba4eb252242f327faa51b2d95fc135ed2811f7521da",
        "5bab3efb3b2db58325e16eab8cdf732b636b61528e5e4ad12d95edf9f4264bcf",
        "c42d1432536e72a6ea209dc52de18c18",
        "11b27d073e164cc3934fe62f9168aef0a4b8deb70b3f44a6178e3df8fb26bc09",
        "60d37272695a7cacb21eb4fa13313639e5b3da0b97407006de58bfbb7d058c99",
        "3bf664121e222be9536a204f089c3c0b",
        "65245ecf4f10fc41b75142d81190319f50271a0aef67ca2d6fa3f51d25e2913a",
        "60015cc3bf8d589116880482b422a90dd2b4d6da38768f4de384d9c6fee36897",
        "3cf6103cc68b461251ef542640df41164fbb8defe4e1d34cbfae90db845932a9",
        "c47a0bc642836a2ffaa5e1f450be0695bf71297341f6c540f1e6268d1327f7ea"
    },
    {
        5, 1,
        "47b3e3994927cee515d9353273575ad25642552e79d5ad4ba038be5b6499b110",
        "b5f6a395571d4d7c7ecfd2b10b24169364d8491ad32e7857cf63314d0116ac074fe9511eabf42c472edb21d50321c4f8",
        "f85888b16fead7c75548dc4694d3f8268e13acb43ec074615bbf4cb891066d86",
        "b12454ea0d40d816c91f8e525bfe73351adb8a7c16b5e56534571d7196a7dc84",
        "4623ae50c1c934378d0991f2df16de0f",
        "821a00d12407f328737ff87968ff487d78be47a14385ce0aae452f4f89618dad",
        "9c36ac0873bbe2eebd839fb8f16f39126a3f95286d328a05570141348d3a5684",
        "4fe9511eabf42c472edb21d50321c4f8",
        "388e2bbb902352ccf8ffb1b0904657cb6926655163f1bb8db18012dcf5148826",
        "c5b97ab24e8da8574370ca2f7640d259b14d99629b749b58edbc7ad55cb19dcd",
        "c13670a71e8390937839895f5c3fb1c14ceb08dbd4ed739ecf521b2117d21346",
        "10c3eb00d8535062c9c1021464e2ad0ef5cafabdab8c92aac5915fec2aa70be0"
    }
};

/* =========================================================================
 * 1. Low-Level Primitive, Field, Karatsuba Overflow, & Codec Tests
 * ========================================================================= */

/* Independent word-schoolbook cyclic reference oracle over GF(2)[X]/(X^n - 1)
 * using bit-by-bit 64x64 carry-less multiplication (zero Karatsuba). */
static void ref_clmul64_bits(uint64_t a, uint64_t b, uint64_t *lo, uint64_t *hi) {
    uint64_t l = 0ULL, h = 0ULL;
    unsigned int k;
    for (k = 0U; k < 64U; k++) {
        if (((b >> k) & 1ULL) != 0ULL) {
            l ^= a << k;
            if (k > 0U) {
                h ^= a >> (64U - k);
            }
        }
    }
    *lo = l;
    *hi = h;
}

static void ref_poly_mul_mod_bit_oracle(
    uint64_t *out, const uint64_t *a, const uint64_t *b, size_t w_count, size_t n_bits) {
    uint64_t prod[2U * OHQC5_WORDS];
    size_t i, j;

    memset(prod, 0, 2U * w_count * sizeof(uint64_t));
    for (i = 0U; i < w_count; i++) {
        uint64_t ai = a[i];
        if (ai == 0ULL) {
            continue;
        }
        for (j = 0U; j < w_count; j++) {
            uint64_t lo, hi;
            ref_clmul64_bits(ai, b[j], &lo, &hi);
            prod[i + j] ^= lo;
            prod[i + j + 1U] ^= hi;
        }
    }
    ohqc_poly_reduce_cyclic(out, prod, 2U * w_count, w_count, n_bits);
}

static void test_primitives_and_codecs(void) {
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
    static const char *derive_hex =
        "02eb4a41a831cbbf254edbd7a8c0555143f68418490b4b190d70326165f7c9fa"
        "1244966f08e876cd0705815bff23a769df6cfd3fb6dd3561737fb2b63d50623f";

    uint64_t st[8];
    uint8_t dseed[32], dctx[16], dout[64], dexp[64];
    uint8_t pk_dig[32], salt[16], m_in[32];
    size_t i;

    /* Incremental SHAKE256 & OS CSPRNG smoke checks */
    {
        ohqc_shake256_ctx_t sctx;
        uint8_t s1[32], s2[32], rnd_buf[32];
        ohqc_shake256_init(&sctx);
        ohqc_shake256_absorb(&sctx, (const uint8_t *)"OHQC", 4U);
        ohqc_shake256_absorb(&sctx, (const uint8_t *)"-SHAKE", 6U);
        ohqc_shake256_finalize(&sctx);
        ohqc_shake256_squeeze(&sctx, s1, sizeof(s1));
        ohqc_shake256_zeroize(&sctx);
        ohqc_shake256(s2, sizeof(s2), (const uint8_t *)"OHQC-SHAKE", 10U);
        check_true("incremental SHAKE256 == one-shot", memcmp(s1, s2, 32U) == 0);
        check_true("ohqc_randombytes(32)", ohqc_randombytes(rnd_buf, sizeof(rnd_buf)) == 0);
        check_true("ohqc_randombytes(NULL,0)", ohqc_randombytes(NULL, 0U) == 0);
        check_true("ohqc_randombytes(NULL,8)", ohqc_randombytes(NULL, 8U) == -1);
    }

    /* OrigamiPermute512 KAT */
    memcpy(st, perm_in, sizeof(st));
    ohqc_origami_permute512(st);
    check_true("OrigamiPermute512 KAT", memcmp(st, perm_exp, sizeof(st)) == 0);
    ohqc_origami_permute512_inv(st);
    check_true("OrigamiPermute512Inv KAT", memcmp(st, perm_in, sizeof(st)) == 0);

    /* OrigamiDerive KAT & error checks */
    for (i = 0U; i < 32U; i++) {
        dseed[i] = (uint8_t)i;
        pk_dig[i] = (uint8_t)(0xA5U ^ (i * 7U));
        m_in[i] = (uint8_t)(0x3CU + i * 11U);
    }
    for (i = 0U; i < 16U; i++) {
        dctx[i] = (uint8_t)(100U + i);
        salt[i] = (uint8_t)(0x5AU ^ (i * 3U));
    }
    decode_hex(dexp, derive_hex, 64U);
    check_true("OrigamiDerive rc",
               ohqc_origami_derive(dout, 64U, "OHQC-KAT-DOM", dseed, 32U, dctx, 16U) == 0);
    check_true("OrigamiDerive KAT", memcmp(dout, dexp, 64U) == 0);
    check_true("OrigamiDerive NULL dom", ohqc_origami_derive(dout, 64U, NULL, dseed, 32U, dctx, 16U) == -1);

    /* OrigamiAONT / Inv round-trip across 16, 24, 32 B */
    {
        static const size_t m_lens[3] = {16U, 24U, 32U};
        static const char *const ptags[3] = {"OHQC-1", "OHQC-3", "OHQC-5"};
        uint8_t mp[32], m_back[32];
        size_t idx;
        for (idx = 0U; idx < 3U; idx++) {
            size_t mlen = m_lens[idx];
            check_true("OrigamiAONT rc",
                       ohqc_origami_aont(mp, m_in, mlen, ptags[idx], pk_dig, salt) == 0);
            check_true("OrigamiAONT != plaintext", memcmp(mp, m_in, mlen) != 0);
            check_true("OrigamiAONTInv rc",
                       ohqc_origami_aont_inv(m_back, mp, mlen, ptags[idx], pk_dig, salt) == 0);
            check_true("OrigamiAONT roundtrip", memcmp(m_back, m_in, mlen) == 0);
        }
        check_true("OrigamiAONT bad len", ohqc_origami_aont(mp, m_in, 20U, "OHQC-1", pk_dig, salt) == -1);
        check_true("OrigamiAONTInv bad len", ohqc_origami_aont_inv(m_back, mp, 20U, "OHQC-1", pk_dig, salt) == -1);
    }

    /* GF(2^8) field axioms */
    check_true("gf256_inv(0) == 0", ohqc_gf256_inv(0U) == 0U);
    for (i = 1U; i < 256U; i++) {
        uint8_t a = (uint8_t)i;
        uint8_t inv = ohqc_gf256_inv(a);
        uint8_t b = (uint8_t)((i * 37U + 19U) & 0xFFU);
        uint8_t c = (uint8_t)((i * 73U + 5U) & 0xFFU);
        if (ohqc_gf256_mul(a, inv) != 1U ||
            ohqc_gf256_mul(a, b) != ohqc_gf256_mul(b, a) ||
            (ohqc_gf256_mul(a, (uint8_t)(b ^ c)) != (uint8_t)(ohqc_gf256_mul(a, b) ^ ohqc_gf256_mul(a, c)))) {
            check_true("GF(2^8) field axioms", 0);
            break;
        }
    }

    /* Full-degree polynomial multiplication overflow & cyclic reduction check */
    {
        static const struct {
            size_t n;
            size_t w;
            uint64_t top_mask;
        } rings[3] = {
            {OHQC1_N, OHQC1_WORDS, OHQC1_TOP_MASK},
            {OHQC3_N, OHQC3_WORDS, OHQC3_TOP_MASK},
            {OHQC5_N, OHQC5_WORDS, OHQC5_TOP_MASK}
        };
        static uint64_t pa[OHQC5_WORDS], pb[OHQC5_WORDS], pc_got[OHQC5_WORDS], pc_exp[OHQC5_WORDS];
        size_t r_idx;

        for (r_idx = 0U; r_idx < 3U; r_idx++) {
            size_t w = rings[r_idx].w;
            size_t n = rings[r_idx].n;
            uint64_t tmask = rings[r_idx].top_mask;

            /* All-ones maximum degree polynomials (triggers worst-case degree 2n - 2) */
            for (i = 0U; i < w; i++) {
                pa[i] = 0xFFFFFFFFFFFFFFFFULL;
                pb[i] = 0xFFFFFFFFFFFFFFFFULL ^ ((uint64_t)i * 0x9E3779B97F4A7C15ULL);
            }
            pa[w - 1U] &= tmask;
            pb[w - 1U] &= tmask;

            ohqc_dispatch_poly_mul_mod(pc_got, pa, pb, w, n);
            ref_poly_mul_mod_bit_oracle(pc_exp, pa, pb, w, n);
            check_true("PolyMulMod full-degree bit-oracle parity",
                       memcmp(pc_got, pc_exp, w * sizeof(uint64_t)) == 0);
        }
    }

    /* RS + FHT-128 error-correction & rejection boundary test */
    {
        uint8_t cw[OHQC5_N1];
        uint8_t rx[OHQC5_N1];
        uint8_t dec[OHQC5_K];
        uint64_t rm_words[OHQC5_V_WORDS];
        uint32_t ok;

        ohqc_dispatch_rs_encode(cw, m_in, OHQC1_N1, OHQC1_K, OHQC1_DELTA, ohqc_rs_gen15);
        memcpy(rx, cw, OHQC1_N1);
        for (i = 0U; i < OHQC1_DELTA; i++) {
            rx[i * 3U] ^= (uint8_t)(0xA1U + i * 5U);
        }
        ok = ohqc_dispatch_rs_decode_ct(dec, rx, OHQC1_N1, OHQC1_K, OHQC1_DELTA);
        check_true("RS decode delta errors ok", ok == 1U && memcmp(dec, m_in, OHQC1_K) == 0);

        memcpy(rx, cw, OHQC1_N1);
        for (i = 0U; i < OHQC1_DELTA + 1U; i++) {
            rx[i * 2U] ^= (uint8_t)(0x55U + i * 3U);
        }
        ok = ohqc_dispatch_rs_decode_ct(dec, rx, OHQC1_N1, OHQC1_K, OHQC1_DELTA);
        check_true("RS decode delta+1 errors rejected", ok == 0U || memcmp(dec, m_in, OHQC1_K) != 0);

        /* FHT-128 RM(1,7) decode check */
        for (i = 0U; i < OHQC1_N1; i++) {
            uint32_t b = (uint32_t)cw[i];
            uint64_t w0 = (0ULL - (uint64_t)((b >> 7U) & 1U))
                        ^ ((0ULL - (uint64_t)((b >> 0U) & 1U)) & 0xAAAAAAAAAAAAAAAAULL)
                        ^ ((0ULL - (uint64_t)((b >> 1U) & 1U)) & 0xCCCCCCCCCCCCCCCCULL)
                        ^ ((0ULL - (uint64_t)((b >> 2U) & 1U)) & 0xF0F0F0F0F0F0F0F0ULL)
                        ^ ((0ULL - (uint64_t)((b >> 3U) & 1U)) & 0xFF00FF00FF00FF00ULL)
                        ^ ((0ULL - (uint64_t)((b >> 4U) & 1U)) & 0xFFFF0000FFFF0000ULL)
                        ^ ((0ULL - (uint64_t)((b >> 5U) & 1U)) & 0xFFFFFFFF00000000ULL);
            uint64_t w1 = w0 ^ (0ULL - (uint64_t)((b >> 6U) & 1U));
            size_t d;
            for (d = 0U; d < OHQC1_M_DUP; d++) {
                rm_words[(i * OHQC1_M_DUP + d) * 2U + 0U] = w0 ^ 0x0001000200040008ULL;
                rm_words[(i * OHQC1_M_DUP + d) * 2U + 1U] = w1 ^ 0x0010002000400080ULL;
            }
        }
        ohqc_dispatch_fht128_decode(rx, NULL, rm_words, OHQC1_N1, OHQC1_M_DUP);
        check_true("FHT-128 noisy RM(1,7) recovery", memcmp(rx, cw, OHQC1_N1) == 0);
    }

    /* Mandatory Primitive Invariants 1 & 2:
     *   (1) First-order non-affinity: f(a) ^ f(b) ^ f(c) ^ f(a ^ b ^ c) != 0
     *   (2) Domain/framing boundary shifts, chunk swaps, trailing-zero extensions,
     *       and sponge/counter rate-boundary output lengths. */
    {
        /* 1a. OrigamiPermute512 non-affinity */
        uint64_t pa[8], pb[8], pc[8], pd[8];
        uint64_t diff64 = 0ULL;
        for (i = 0U; i < 8U; i++) {
            pa[i] = 0x1122334455667788ULL ^ ((uint64_t)i * 0x9E3779B97F4A7C15ULL);
            pb[i] = 0xA5A5F0F03C3C6969ULL + ((uint64_t)i * 0xBF58476D1CE4E5B9ULL);
            pc[i] = 0x0F1E2D3C4B5A6978ULL ^ ((uint64_t)i * 0x94D049BB133111EBULL);
            pd[i] = pa[i] ^ pb[i] ^ pc[i];
        }
        ohqc_origami_permute512(pa);
        ohqc_origami_permute512(pb);
        ohqc_origami_permute512(pc);
        ohqc_origami_permute512(pd);
        for (i = 0U; i < 8U; i++) {
            diff64 |= pa[i] ^ pb[i] ^ pc[i] ^ pd[i];
        }
        check_true("OrigamiPermute512 non-affine", diff64 != 0ULL);
    }

    {
        /* 1b. OrigamiDerive non-affinity in seed and in ctx */
        uint8_t sa[32], sb[32], sc[32], sd[32];
        uint8_t oa[64], ob[64], oc[64], od[64];
        uint32_t acc_or = 0U;
        for (i = 0U; i < 32U; i++) {
            sa[i] = (uint8_t)(0x11U + i * 3U);
            sb[i] = (uint8_t)(0x87U ^ (uint32_t)(i * 13U));
            sc[i] = (uint8_t)(0x4BU + i * 29U);
            sd[i] = (uint8_t)((uint32_t)sa[i] ^ (uint32_t)sb[i] ^ (uint32_t)sc[i]);
        }
        check_true("OrigamiDerive seed non-affine rc",
                   ohqc_origami_derive(oa, 64U, "OHQC-AFF-SEED", sa, 32U, dctx, 16U) == 0 &&
                   ohqc_origami_derive(ob, 64U, "OHQC-AFF-SEED", sb, 32U, dctx, 16U) == 0 &&
                   ohqc_origami_derive(oc, 64U, "OHQC-AFF-SEED", sc, 32U, dctx, 16U) == 0 &&
                   ohqc_origami_derive(od, 64U, "OHQC-AFF-SEED", sd, 32U, dctx, 16U) == 0);
        for (i = 0U; i < 64U; i++) {
            acc_or |= (uint32_t)oa[i] ^ (uint32_t)ob[i] ^ (uint32_t)oc[i] ^ (uint32_t)od[i];
        }
        check_true("OrigamiDerive non-affine in seed", acc_or != 0U);

        acc_or = 0U;
        check_true("OrigamiDerive ctx non-affine rc",
                   ohqc_origami_derive(oa, 64U, "OHQC-AFF-CTX", dseed, 32U, sa, 32U) == 0 &&
                   ohqc_origami_derive(ob, 64U, "OHQC-AFF-CTX", dseed, 32U, sb, 32U) == 0 &&
                   ohqc_origami_derive(oc, 64U, "OHQC-AFF-CTX", dseed, 32U, sc, 32U) == 0 &&
                   ohqc_origami_derive(od, 64U, "OHQC-AFF-CTX", dseed, 32U, sd, 32U) == 0);
        for (i = 0U; i < 64U; i++) {
            acc_or |= (uint32_t)oa[i] ^ (uint32_t)ob[i] ^ (uint32_t)oc[i] ^ (uint32_t)od[i];
        }
        check_true("OrigamiDerive non-affine in ctx", acc_or != 0U);
    }

    {
        /* 1c. OrigamiAONT non-affinity across 16, 24, 32 B */
        static const size_t m_lens[3] = {16U, 24U, 32U};
        static const char *const ptags[3] = {"OHQC-1", "OHQC-3", "OHQC-5"};
        uint8_t ma[32], mb[32], mc[32], md[32];
        uint8_t ya[32], yb[32], yc[32], yd[32];
        size_t idx;
        for (i = 0U; i < 32U; i++) {
            ma[i] = (uint8_t)(0x21U + i * 7U);
            mb[i] = (uint8_t)(0xC3U ^ (uint32_t)(i * 19U));
            mc[i] = (uint8_t)(0x5EU + i * 37U);
            md[i] = (uint8_t)((uint32_t)ma[i] ^ (uint32_t)mb[i] ^ (uint32_t)mc[i]);
        }
        for (idx = 0U; idx < 3U; idx++) {
            size_t mlen = m_lens[idx];
            uint32_t acc_or = 0U;
            check_true("OrigamiAONT non-affine rc",
                       ohqc_origami_aont(ya, ma, mlen, ptags[idx], pk_dig, salt) == 0 &&
                       ohqc_origami_aont(yb, mb, mlen, ptags[idx], pk_dig, salt) == 0 &&
                       ohqc_origami_aont(yc, mc, mlen, ptags[idx], pk_dig, salt) == 0 &&
                       ohqc_origami_aont(yd, md, mlen, ptags[idx], pk_dig, salt) == 0);
            for (i = 0U; i < mlen; i++) {
                acc_or |= (uint32_t)ya[i] ^ (uint32_t)yb[i] ^ (uint32_t)yc[i] ^ (uint32_t)yd[i];
            }
            check_true("OrigamiAONT non-affine", acc_or != 0U);
        }
    }

    {
        /* 1d. origami_acc non-affinity (varying u, varying v, and varying key rho) & framing */
        uint8_t ua[96], ub[96], uc[96], ud[96];
        uint8_t va[96], vb[96], vc[96], vd[96];
        uint64_t ra[8], rb[8], rc_k[8], rd[8];
        uint64_t ta[8], tb[8], tc_t[8], td[8];
        uint64_t diff64;

        for (i = 0U; i < 96U; i++) {
            ua[i] = (uint8_t)(0x15U + i * 5U);
            ub[i] = (uint8_t)(0x9AU ^ (uint32_t)(i * 17U));
            uc[i] = (uint8_t)(0x63U + i * 31U);
            ud[i] = (uint8_t)((uint32_t)ua[i] ^ (uint32_t)ub[i] ^ (uint32_t)uc[i]);
            va[i] = (uint8_t)(0x77U + i * 9U);
            vb[i] = (uint8_t)(0xE1U ^ (uint32_t)(i * 23U));
            vc[i] = (uint8_t)(0x2CU + i * 41U);
            vd[i] = (uint8_t)((uint32_t)va[i] ^ (uint32_t)vb[i] ^ (uint32_t)vc[i]);
        }
        for (i = 0U; i < 8U; i++) {
            ra[i] = 0x243F6A8885A308D3ULL ^ ((uint64_t)i * 0x9E3779B97F4A7C15ULL);
            rb[i] = 0x13198A2E03707344ULL + ((uint64_t)i * 0xBF58476D1CE4E5B9ULL);
            rc_k[i] = 0xA4093822299F31D0ULL ^ ((uint64_t)i * 0x94D049BB133111EBULL);
            rd[i] = ra[i] ^ rb[i] ^ rc_k[i];
        }

        ohqc_origami_acc_eval(ta, ua, 96U, va, 64U, ra);
        ohqc_origami_acc_eval(tb, ub, 96U, va, 64U, ra);
        ohqc_origami_acc_eval(tc_t, uc, 96U, va, 64U, ra);
        ohqc_origami_acc_eval(td, ud, 96U, va, 64U, ra);
        diff64 = 0ULL;
        for (i = 0U; i < 8U; i++) {
            diff64 |= ta[i] ^ tb[i] ^ tc_t[i] ^ td[i];
        }
        check_true("origami_acc non-affine in u", diff64 != 0ULL);

        ohqc_origami_acc_eval(ta, ua, 64U, va, 96U, ra);
        ohqc_origami_acc_eval(tb, ua, 64U, vb, 96U, ra);
        ohqc_origami_acc_eval(tc_t, ua, 64U, vc, 96U, ra);
        ohqc_origami_acc_eval(td, ua, 64U, vd, 96U, ra);
        diff64 = 0ULL;
        for (i = 0U; i < 8U; i++) {
            diff64 |= ta[i] ^ tb[i] ^ tc_t[i] ^ td[i];
        }
        check_true("origami_acc non-affine in v", diff64 != 0ULL);

        ohqc_origami_acc_eval(ta, ua, 64U, va, 64U, ra);
        ohqc_origami_acc_eval(tb, ua, 64U, va, 64U, rb);
        ohqc_origami_acc_eval(tc_t, ua, 64U, va, 64U, rc_k);
        ohqc_origami_acc_eval(td, ua, 64U, va, 64U, rd);
        diff64 = 0ULL;
        for (i = 0U; i < 8U; i++) {
            diff64 |= ta[i] ^ tb[i] ^ tc_t[i] ^ td[i];
        }
        check_true("origami_acc non-affine in rho", diff64 != 0ULL);

        /* Boundary shift between u and v in origami_acc */
        memcpy(ub, ua, 64U);
        memcpy(ub + 64U, va, 32U);
        ohqc_origami_acc_eval(ta, ub, 64U, ub + 64U, 32U, ra);
        ohqc_origami_acc_eval(tb, ub, 32U, ub + 32U, 64U, ra);
        check_true("origami_acc (u,v) boundary shift distinct", memcmp(ta, tb, sizeof(ta)) != 0);
    }

    {
        /* 2. OrigamiDerive boundary shifts, chunk swaps, trailing-zero extensions, & sponge rate boundaries */
        static const size_t rate_lens[] = {0U, 1U, 31U, 32U, 33U, 64U, 127U, 128U, 129U, 136U, 137U, 255U, 256U, 257U};
        uint8_t msg[160];
        uint8_t swapped[160];
        uint8_t zbuf[160];
        uint8_t o1[300], o2[300];

        for (i = 0U; i < sizeof(msg); i++) {
            msg[i] = (uint8_t)(0x31U + (i * 17U));
        }

        /* 2a. (dom, seed, ctx) boundary shifts */
        check_true("derive split dom/seed rc",
                   ohqc_origami_derive(o1, 64U, "OHQC-AB", &msg[0], 32U, &msg[32], 32U) == 0 &&
                   ohqc_origami_derive(o2, 64U, "OHQC-A", (const uint8_t *)"B0123456789abcdef0123456789abcdef", 33U, &msg[32], 32U) == 0);
        check_true("derive split dom/seed distinct", memcmp(o1, o2, 64U) != 0);

        msg[0] = (uint8_t)'B';
        check_true("derive exact byte shift dom->seed",
                   ohqc_origami_derive(o1, 64U, "OHQC-AB", &msg[1], 31U, &msg[32], 32U) == 0 &&
                   ohqc_origami_derive(o2, 64U, "OHQC-A", &msg[0], 32U, &msg[32], 32U) == 0 &&
                   memcmp(o1, o2, 64U) != 0);

        check_true("derive exact byte shift seed->ctx",
                   ohqc_origami_derive(o1, 64U, "OHQC-SPLIT", &msg[0], 32U, &msg[32], 32U) == 0 &&
                   ohqc_origami_derive(o2, 64U, "OHQC-SPLIT", &msg[0], 24U, &msg[24], 40U) == 0 &&
                   memcmp(o1, o2, 64U) != 0);

        /* 2b. 32-byte and 64-byte chunk swaps in seed and ctx */
        memcpy(swapped, msg, sizeof(msg));
        memcpy(&swapped[0], &msg[32], 32U);
        memcpy(&swapped[32], &msg[0], 32U);
        check_true("derive seed chunk-swap distinct",
                   ohqc_origami_derive(o1, 64U, "OHQC-SWAP", msg, 64U, dctx, 16U) == 0 &&
                   ohqc_origami_derive(o2, 64U, "OHQC-SWAP", swapped, 64U, dctx, 16U) == 0 &&
                   memcmp(o1, o2, 64U) != 0);
        check_true("derive ctx chunk-swap distinct",
                   ohqc_origami_derive(o1, 64U, "OHQC-SWAP", dseed, 32U, msg, 160U) == 0 &&
                   ohqc_origami_derive(o2, 64U, "OHQC-SWAP", dseed, 32U, swapped, 160U) == 0 &&
                   memcmp(o1, o2, 64U) != 0);

        /* 2c. Trailing 0x00 extensions across 32 B Origami rate & 136 B SHAKE256 rate */
        memset(zbuf, 0, sizeof(zbuf));
        memcpy(zbuf, dseed, 32U);
        check_true("derive seed trailing-zero 32 vs 33 distinct",
                   ohqc_origami_derive(o1, 64U, "OHQC-ZEROEXT", zbuf, 32U, dctx, 16U) == 0 &&
                   ohqc_origami_derive(o2, 64U, "OHQC-ZEROEXT", zbuf, 33U, dctx, 16U) == 0 &&
                   memcmp(o1, o2, 64U) != 0);
        check_true("derive seed trailing-zero 32 vs 64 distinct",
                   ohqc_origami_derive(o1, 64U, "OHQC-ZEROEXT", zbuf, 32U, dctx, 16U) == 0 &&
                   ohqc_origami_derive(o2, 64U, "OHQC-ZEROEXT", zbuf, 64U, dctx, 16U) == 0 &&
                   memcmp(o1, o2, 64U) != 0);

        memset(zbuf, 0, sizeof(zbuf));
        check_true("derive ctx trailing-zero 0 vs 1 distinct",
                   ohqc_origami_derive(o1, 64U, "OHQC-ZEROEXT", dseed, 32U, NULL, 0U) == 0 &&
                   ohqc_origami_derive(o2, 64U, "OHQC-ZEROEXT", dseed, 32U, zbuf, 1U) == 0 &&
                   memcmp(o1, o2, 64U) != 0);
        check_true("derive ctx trailing-zero 32 vs 64 distinct",
                   ohqc_origami_derive(o1, 64U, "OHQC-ZEROEXT", dseed, 32U, zbuf, 32U) == 0 &&
                   ohqc_origami_derive(o2, 64U, "OHQC-ZEROEXT", dseed, 32U, zbuf, 64U) == 0 &&
                   memcmp(o1, o2, 64U) != 0);
        check_true("derive ctx trailing-zero 136 vs 137 distinct",
                   ohqc_origami_derive(o1, 64U, "OHQC-ZEROEXT", dseed, 32U, zbuf, 136U) == 0 &&
                   ohqc_origami_derive(o2, 64U, "OHQC-ZEROEXT", dseed, 32U, zbuf, 137U) == 0 &&
                   memcmp(o1, o2, 64U) != 0);

        /* 2d. Sponge & counter rate-boundary output lengths (0, 1, 31, 32, 33, 64, 136, 137, 255, 256, 257):
         *     Verify no buffer overrun, output-length domain separation, and exact purec parity. */
        {
            ohqc_tier_t saved_tier = ohqc_tier_code();
            size_t l_idx;
            for (l_idx = 0U; l_idx < sizeof(rate_lens) / sizeof(rate_lens[0]); l_idx++) {
                size_t olen = rate_lens[l_idx];
                memset(o1, 0xA5, sizeof(o1));
                memset(o2, 0x5A, sizeof(o2));
                check_true("derive rate_len active tier rc",
                           ohqc_origami_derive(o1, olen, "OHQC-RATE-BOUND", msg, 137U, &msg[9], 65U) == 0);
                check_true("derive rate_len no overrun", o1[olen] == 0xA5U && o1[olen + 1U] == 0xA5U);

                (void)ohqc_set_tier_code(OHQC_TIER_PUREC);
                check_true("derive rate_len purec rc",
                           ohqc_origami_derive(o2, olen, "OHQC-RATE-BOUND", msg, 137U, &msg[9], 65U) == 0);
                (void)ohqc_set_tier_code(saved_tier);
                if (olen > 0U) {
                    check_true("derive rate_len active == purec", memcmp(o1, o2, olen) == 0);
                }
            }
            /* Output-length domain separation: Derive(32)[0..31] != Derive(33)[0..31] */
            (void)ohqc_origami_derive(o1, 32U, "OHQC-OUTLEN-DOM", dseed, 32U, dctx, 16U);
            (void)ohqc_origami_derive(o2, 33U, "OHQC-OUTLEN-DOM", dseed, 32U, dctx, 16U);
            check_true("derive out_len domain separation", memcmp(o1, o2, 32U) != 0);
        }
    }
}

/* =========================================================================
 * 2. Canonical KEM KATs, Tamper Tests, Non-Canonical PK, & Wrappers
 * ========================================================================= */

static void test_kem_kats_and_wrappers(void) {
    static uint8_t pk_buf[OHQC5_PUBLIC_KEY_SIZE];
    static uint8_t bad_pk[OHQC5_PUBLIC_KEY_SIZE];
    static uint8_t ct_buf[OHQC5_CIPHERTEXT_SIZE];
    static uint8_t ct_mod[OHQC5_CIPHERTEXT_SIZE];
    static ohqc1_pk_t pk1_exp;
    static ohqc1_sk_t sk1_exp;
    static ohqc3_pk_t pk3_exp;
    static ohqc3_sk_t sk3_exp;
    static ohqc5_pk_t pk5_exp;
    static ohqc5_sk_t sk5_exp;

    uint8_t dk_seed[32], dk_out[32], coins[48];
    uint8_t ss_enc[32], ss_dec[32], ss_exp[32];
    uint8_t sha_got[32], sha_exp[32];
    uint8_t head_exp[32], tail_exp[16];
    size_t v_idx;

    for (v_idx = 0U; v_idx < 6U; v_idx++) {
        const kem_kat_vec_t *v = &g_kem_kats[v_idx];
        size_t pk_len = (v->level == 1) ? OHQC1_PUBLIC_KEY_SIZE :
                        ((v->level == 3) ? OHQC3_PUBLIC_KEY_SIZE : OHQC5_PUBLIC_KEY_SIZE);
        size_t ct_len = (v->level == 1) ? OHQC1_CIPHERTEXT_SIZE :
                        ((v->level == 3) ? OHQC3_CIPHERTEXT_SIZE : OHQC5_CIPHERTEXT_SIZE);
        size_t u_len  = (v->level == 1) ? OHQC1_U_BYTES :
                        ((v->level == 3) ? OHQC3_U_BYTES : OHQC5_U_BYTES);
        size_t c_len  = (v->level == 1) ? OHQC1_COINS_SIZE :
                        ((v->level == 3) ? OHQC3_COINS_SIZE : OHQC5_COINS_SIZE);

        decode_hex(dk_seed, v->dk_seed_hex, 32U);
        decode_hex(coins, v->coins_hex, c_len);
        decode_hex(ss_exp, v->ss_hex, 32U);

        /* 1. Seed-based KeyGen + Encaps + Decaps */
        if (v->level == 1) {
            check_true("ohqc1_keygen_derand", ohqc1_keygen_derand(pk_buf, dk_out, dk_seed) == 0);
            check_true("ohqc1_encaps_derand", ohqc1_encaps_derand(ct_buf, ss_enc, pk_buf, coins) == 0);
            check_true("ohqc1_decaps_seed", ohqc1_decaps_seed(ss_dec, ct_buf, dk_out) == 0);
        } else if (v->level == 3) {
            check_true("ohqc3_keygen_derand", ohqc3_keygen_derand(pk_buf, dk_out, dk_seed) == 0);
            check_true("ohqc3_encaps_derand", ohqc3_encaps_derand(ct_buf, ss_enc, pk_buf, coins) == 0);
            check_true("ohqc3_decaps_seed", ohqc3_decaps_seed(ss_dec, ct_buf, dk_out) == 0);
        } else {
            check_true("ohqc5_keygen_derand", ohqc5_keygen_derand(pk_buf, dk_out, dk_seed) == 0);
            check_true("ohqc5_encaps_derand", ohqc5_encaps_derand(ct_buf, ss_enc, pk_buf, coins) == 0);
            check_true("ohqc5_decaps_seed", ohqc5_decaps_seed(ss_dec, ct_buf, dk_out) == 0);
        }

        /* Verify PK SHA-256, head32, tail16 */
        test_sha256(sha_got, pk_buf, pk_len);
        decode_hex(sha_exp, v->pk_sha256_hex, 32U);
        decode_hex(head_exp, v->pk_head32_hex, 32U);
        decode_hex(tail_exp, v->pk_tail16_hex, 16U);
        check_true("KAT pk_sha256", memcmp(sha_got, sha_exp, 32U) == 0);
        check_true("KAT pk_head32", memcmp(pk_buf, head_exp, 32U) == 0);
        check_true("KAT pk_tail16", memcmp(&pk_buf[pk_len - 16U], tail_exp, 16U) == 0);

        /* Verify CT SHA-256, head32, tail16, and SS */
        test_sha256(sha_got, ct_buf, ct_len);
        decode_hex(sha_exp, v->ct_sha256_hex, 32U);
        decode_hex(head_exp, v->ct_head32_hex, 32U);
        decode_hex(tail_exp, v->ct_tail16_hex, 16U);
        check_true("KAT ct_sha256", memcmp(sha_got, sha_exp, 32U) == 0);
        check_true("KAT ct_head32", memcmp(ct_buf, head_exp, 32U) == 0);
        check_true("KAT ct_tail16", memcmp(&ct_buf[ct_len - 16U], tail_exp, 16U) == 0);
        check_true("KAT ss_enc", memcmp(ss_enc, ss_exp, 32U) == 0);
        check_true("KAT ss_dec", memcmp(ss_dec, ss_exp, 32U) == 0);

        /* 2. Pre-expanded API parity & tamper vectors */
        if (v->level == 1) {
            uint8_t ct2[OHQC1_CIPHERTEXT_SIZE], ss2[32];
            check_true("ohqc1_pk_parse", ohqc1_pk_parse(&pk1_exp, pk_buf) == 0);
            check_true("ohqc1_sk_expand", ohqc1_sk_expand(&sk1_exp, dk_seed) == 0);
            check_true("ohqc1_encaps_pk_derand", ohqc1_encaps_pk_derand(ct2, ss2, &pk1_exp, coins) == 0);
            check_true("ohqc1 expanded ct/ss match",
                       memcmp(ct2, ct_buf, ct_len) == 0 && memcmp(ss2, ss_exp, 32U) == 0);
            check_true("ohqc1_decaps expanded", ohqc1_decaps(ss2, ct_buf, &sk1_exp) == 0 && memcmp(ss2, ss_exp, 32U) == 0);

            /* Tamper u[0] */
            memcpy(ct_mod, ct_buf, ct_len);
            ct_mod[0] ^= 0x01U;
            decode_hex(ss_exp, v->ss_tamper_u_hex, 32U);
            check_true("KAT1 tamper_u", ohqc1_decaps(ss_dec, ct_mod, &sk1_exp) == 0 && memcmp(ss_dec, ss_exp, 32U) == 0);

            /* Non-canonical u[u_bytes - 1] */
            memcpy(ct_mod, ct_buf, ct_len);
            ct_mod[u_len - 1U] ^= 0x80U;
            decode_hex(ss_exp, v->ss_noncanon_u_hex, 32U);
            check_true("KAT1 noncanon_u", ohqc1_decaps(ss_dec, ct_mod, &sk1_exp) == 0 && memcmp(ss_dec, ss_exp, 32U) == 0);

            /* Tamper salt[-1] */
            memcpy(ct_mod, ct_buf, ct_len);
            ct_mod[ct_len - 1U] ^= 0x01U;
            decode_hex(ss_exp, v->ss_tamper_salt_hex, 32U);
            check_true("KAT1 tamper_salt", ohqc1_decaps(ss_dec, ct_mod, &sk1_exp) == 0 && memcmp(ss_dec, ss_exp, 32U) == 0);

            /* Non-canonical PK rejection */
            memcpy(bad_pk, pk_buf, pk_len);
            bad_pk[pk_len - 1U] ^= 0x80U;
            check_true("KAT1 bad pk_parse rejected", ohqc1_pk_parse(&pk1_exp, bad_pk) == -1);
            check_true("KAT1 bad encaps_derand rejected", ohqc1_encaps_derand(ct_mod, ss_dec, bad_pk, coins) == -1);
            check_true("KAT1 bad pqclean enc rejected", PQCLEAN_OHQC1_CLEAN_crypto_kem_enc(ct_mod, ss_dec, bad_pk) == -1);

            ohqc1_sk_zeroize(&sk1_exp);
        } else if (v->level == 3) {
            uint8_t ct2[OHQC3_CIPHERTEXT_SIZE], ss2[32];
            check_true("ohqc3_pk_parse", ohqc3_pk_parse(&pk3_exp, pk_buf) == 0);
            check_true("ohqc3_sk_expand", ohqc3_sk_expand(&sk3_exp, dk_seed) == 0);
            check_true("ohqc3_encaps_pk_derand", ohqc3_encaps_pk_derand(ct2, ss2, &pk3_exp, coins) == 0);
            check_true("ohqc3 expanded ct/ss match",
                       memcmp(ct2, ct_buf, ct_len) == 0 && memcmp(ss2, ss_exp, 32U) == 0);
            check_true("ohqc3_decaps expanded", ohqc3_decaps(ss2, ct_buf, &sk3_exp) == 0 && memcmp(ss2, ss_exp, 32U) == 0);

            memcpy(ct_mod, ct_buf, ct_len);
            ct_mod[0] ^= 0x01U;
            decode_hex(ss_exp, v->ss_tamper_u_hex, 32U);
            check_true("KAT3 tamper_u", ohqc3_decaps(ss_dec, ct_mod, &sk3_exp) == 0 && memcmp(ss_dec, ss_exp, 32U) == 0);

            memcpy(ct_mod, ct_buf, ct_len);
            ct_mod[u_len - 1U] ^= 0x80U;
            decode_hex(ss_exp, v->ss_noncanon_u_hex, 32U);
            check_true("KAT3 noncanon_u", ohqc3_decaps(ss_dec, ct_mod, &sk3_exp) == 0 && memcmp(ss_dec, ss_exp, 32U) == 0);

            memcpy(ct_mod, ct_buf, ct_len);
            ct_mod[ct_len - 1U] ^= 0x01U;
            decode_hex(ss_exp, v->ss_tamper_salt_hex, 32U);
            check_true("KAT3 tamper_salt", ohqc3_decaps(ss_dec, ct_mod, &sk3_exp) == 0 && memcmp(ss_dec, ss_exp, 32U) == 0);

            memcpy(bad_pk, pk_buf, pk_len);
            bad_pk[pk_len - 1U] ^= 0x80U;
            check_true("KAT3 bad pk_parse rejected", ohqc3_pk_parse(&pk3_exp, bad_pk) == -1);
            check_true("KAT3 bad encaps_derand rejected", ohqc3_encaps_derand(ct_mod, ss_dec, bad_pk, coins) == -1);
            check_true("KAT3 bad pqclean enc rejected", PQCLEAN_OHQC3_CLEAN_crypto_kem_enc(ct_mod, ss_dec, bad_pk) == -1);

            ohqc3_sk_zeroize(&sk3_exp);
        } else {
            uint8_t ct2[OHQC5_CIPHERTEXT_SIZE], ss2[32];
            check_true("ohqc5_pk_parse", ohqc5_pk_parse(&pk5_exp, pk_buf) == 0);
            check_true("ohqc5_sk_expand", ohqc5_sk_expand(&sk5_exp, dk_seed) == 0);
            check_true("ohqc5_encaps_pk_derand", ohqc5_encaps_pk_derand(ct2, ss2, &pk5_exp, coins) == 0);
            check_true("ohqc5 expanded ct/ss match",
                       memcmp(ct2, ct_buf, ct_len) == 0 && memcmp(ss2, ss_exp, 32U) == 0);
            check_true("ohqc5_decaps expanded", ohqc5_decaps(ss2, ct_buf, &sk5_exp) == 0 && memcmp(ss2, ss_exp, 32U) == 0);

            memcpy(ct_mod, ct_buf, ct_len);
            ct_mod[0] ^= 0x01U;
            decode_hex(ss_exp, v->ss_tamper_u_hex, 32U);
            check_true("KAT5 tamper_u", ohqc5_decaps(ss_dec, ct_mod, &sk5_exp) == 0 && memcmp(ss_dec, ss_exp, 32U) == 0);

            memcpy(ct_mod, ct_buf, ct_len);
            ct_mod[u_len - 1U] ^= 0x80U;
            decode_hex(ss_exp, v->ss_noncanon_u_hex, 32U);
            check_true("KAT5 noncanon_u", ohqc5_decaps(ss_dec, ct_mod, &sk5_exp) == 0 && memcmp(ss_dec, ss_exp, 32U) == 0);

            memcpy(ct_mod, ct_buf, ct_len);
            ct_mod[ct_len - 1U] ^= 0x01U;
            decode_hex(ss_exp, v->ss_tamper_salt_hex, 32U);
            check_true("KAT5 tamper_salt", ohqc5_decaps(ss_dec, ct_mod, &sk5_exp) == 0 && memcmp(ss_dec, ss_exp, 32U) == 0);

            memcpy(bad_pk, pk_buf, pk_len);
            bad_pk[pk_len - 1U] ^= 0x80U;
            check_true("KAT5 bad pk_parse rejected", ohqc5_pk_parse(&pk5_exp, bad_pk) == -1);
            check_true("KAT5 bad encaps_derand rejected", ohqc5_encaps_derand(ct_mod, ss_dec, bad_pk, coins) == -1);
            check_true("KAT5 bad pqclean enc rejected", PQCLEAN_OHQC5_CLEAN_crypto_kem_enc(ct_mod, ss_dec, bad_pk) == -1);

            ohqc5_sk_zeroize(&sk5_exp);
        }
    }

    /* 3. Randomized OS CSPRNG + PQClean + SUPERCOP wrappers round-trip */
    check_true("PQClean OHQC-1 roundtrip",
               PQCLEAN_OHQC1_CLEAN_crypto_kem_keypair(pk_buf, dk_out) == 0 &&
               PQCLEAN_OHQC1_CLEAN_crypto_kem_enc(ct_buf, ss_enc, pk_buf) == 0 &&
               PQCLEAN_OHQC1_CLEAN_crypto_kem_dec(ss_dec, ct_buf, dk_out) == 0 &&
               memcmp(ss_enc, ss_dec, 32U) == 0);
    check_true("PQClean OHQC-3 roundtrip",
               PQCLEAN_OHQC3_CLEAN_crypto_kem_keypair(pk_buf, dk_out) == 0 &&
               PQCLEAN_OHQC3_CLEAN_crypto_kem_enc(ct_buf, ss_enc, pk_buf) == 0 &&
               PQCLEAN_OHQC3_CLEAN_crypto_kem_dec(ss_dec, ct_buf, dk_out) == 0 &&
               memcmp(ss_enc, ss_dec, 32U) == 0);
    check_true("PQClean OHQC-5 roundtrip",
               PQCLEAN_OHQC5_CLEAN_crypto_kem_keypair(pk_buf, dk_out) == 0 &&
               PQCLEAN_OHQC5_CLEAN_crypto_kem_enc(ct_buf, ss_enc, pk_buf) == 0 &&
               PQCLEAN_OHQC5_CLEAN_crypto_kem_dec(ss_dec, ct_buf, dk_out) == 0 &&
               memcmp(ss_enc, ss_dec, 32U) == 0);

    check_true("SUPERCOP OHQC-1 roundtrip",
               supercop_ohqc1_keypair(pk_buf, dk_out) == 0 &&
               supercop_ohqc1_enc(ct_buf, ss_enc, pk_buf) == 0 &&
               supercop_ohqc1_dec(ss_dec, ct_buf, dk_out) == 0 &&
               memcmp(ss_enc, ss_dec, 32U) == 0);
    check_true("SUPERCOP OHQC-3 roundtrip",
               supercop_ohqc3_keypair(pk_buf, dk_out) == 0 &&
               supercop_ohqc3_enc(ct_buf, ss_enc, pk_buf) == 0 &&
               supercop_ohqc3_dec(ss_dec, ct_buf, dk_out) == 0 &&
               memcmp(ss_enc, ss_dec, 32U) == 0);
    check_true("SUPERCOP OHQC-5 roundtrip",
               supercop_ohqc5_keypair(pk_buf, dk_out) == 0 &&
               supercop_ohqc5_enc(ct_buf, ss_enc, pk_buf) == 0 &&
               supercop_ohqc5_dec(ss_dec, ct_buf, dk_out) == 0 &&
               memcmp(ss_enc, ss_dec, 32U) == 0);
}

static void test_api_guards_and_internal_edges(void) {
    static uint8_t pk_buf[OHQC5_PUBLIC_KEY_SIZE];
    static uint8_t ct_buf[OHQC5_CIPHERTEXT_SIZE];
    static ohqc1_pk_t pk1_s;
    static ohqc1_sk_t sk1_s;
    static ohqc3_pk_t pk3_s;
    static ohqc3_sk_t sk3_s;
    static ohqc5_pk_t pk5_s;
    static ohqc5_sk_t sk5_s;
    static uint64_t poly_a[961], poly_b[961], poly_c[961], poly_ref[200];
    static uint8_t long_dom[260];

    uint8_t dk_buf[32] = {0U};
    const uint8_t seed_buf[32] = {0x55U};
    const uint8_t coins_buf[48] = {0xAAU};
    uint8_t ss_a[32] = {0U}, ss_b[32] = {0U};
    const uint8_t msg_buf[32] = {0U};
    uint8_t cw_buf[90] = {0U}, rx_buf[8] = {0U};
    uint64_t st[8] = {1ULL, 2ULL, 3ULL, 4ULL, 5ULL, 6ULL, 7ULL, 8ULL};
    ohqc_shake256_ctx_t sctx;
    size_t i;

    for (i = 0U; i < 258U; i++) {
        long_dom[i] = (uint8_t)'d';
    }
    long_dom[258] = 0U;

    /* CPU feature probe helpers & zeroize/randombytes guards */
    (void)ohqc_cpu_has_pclmul();
    (void)ohqc_cpu_has_avx2();
    (void)ohqc_cpu_has_avx512();
    (void)ohqc_cpu_has_arm64_pmull();
    ohqc_zeroize(NULL, 0U);
    ohqc_zeroize(ss_a, 0U);
    check_true("ohqc_randombytes(NULL,0)", ohqc_randombytes(NULL, 0U) == 0);
    check_true("ohqc_randombytes(NULL,8)", ohqc_randombytes(NULL, 8U) == -1);

    /* Level 1, 3, 5 NULL-pointer guards and sk_zeroize(NULL) */
    ohqc1_sk_zeroize(NULL);
    ohqc3_sk_zeroize(NULL);
    ohqc5_sk_zeroize(NULL);
    check_true("ohqc1 NULL guards",
               ohqc1_keygen_derand(NULL, dk_buf, seed_buf) == -1 &&
               ohqc1_keygen(NULL, dk_buf) == -1 &&
               ohqc1_encaps_derand(NULL, ss_a, pk_buf, coins_buf) == -1 &&
               ohqc1_encaps(NULL, ss_a, pk_buf) == -1 &&
               ohqc1_decaps_seed(NULL, ct_buf, dk_buf) == -1 &&
               ohqc1_pk_parse(NULL, pk_buf) == -1 &&
               ohqc1_sk_expand(NULL, seed_buf) == -1 &&
               ohqc1_encaps_pk(NULL, ss_a, &pk1_s) == -1 &&
               ohqc1_encaps_pk_derand(NULL, ss_a, &pk1_s, coins_buf) == -1 &&
               ohqc1_decaps(NULL, ct_buf, &sk1_s) == -1);
    check_true("ohqc3 NULL guards",
               ohqc3_keygen_derand(NULL, dk_buf, seed_buf) == -1 &&
               ohqc3_keygen(NULL, dk_buf) == -1 &&
               ohqc3_encaps_derand(NULL, ss_a, pk_buf, coins_buf) == -1 &&
               ohqc3_encaps(NULL, ss_a, pk_buf) == -1 &&
               ohqc3_decaps_seed(NULL, ct_buf, dk_buf) == -1 &&
               ohqc3_pk_parse(NULL, pk_buf) == -1 &&
               ohqc3_sk_expand(NULL, seed_buf) == -1 &&
               ohqc3_encaps_pk(NULL, ss_a, &pk3_s) == -1 &&
               ohqc3_encaps_pk_derand(NULL, ss_a, &pk3_s, coins_buf) == -1 &&
               ohqc3_decaps(NULL, ct_buf, &sk3_s) == -1);
    check_true("ohqc5 NULL guards",
               ohqc5_keygen_derand(NULL, dk_buf, seed_buf) == -1 &&
               ohqc5_keygen(NULL, dk_buf) == -1 &&
               ohqc5_encaps_derand(NULL, ss_a, pk_buf, coins_buf) == -1 &&
               ohqc5_encaps(NULL, ss_a, pk_buf) == -1 &&
               ohqc5_decaps_seed(NULL, ct_buf, dk_buf) == -1 &&
               ohqc5_pk_parse(NULL, pk_buf) == -1 &&
               ohqc5_sk_expand(NULL, seed_buf) == -1 &&
               ohqc5_encaps_pk(NULL, ss_a, &pk5_s) == -1 &&
               ohqc5_encaps_pk_derand(NULL, ss_a, &pk5_s, coins_buf) == -1 &&
               ohqc5_decaps(NULL, ct_buf, &sk5_s) == -1);

    /* Direct randomized encaps_pk roundtrips */
    check_true("ohqc1_encaps_pk roundtrip",
               ohqc1_sk_expand(&sk1_s, seed_buf) == 0 &&
               ohqc1_pk_parse(&pk1_s, sk1_s.pk_bytes) == 0 &&
               ohqc1_encaps_pk(ct_buf, ss_a, &pk1_s) == 0 &&
               ohqc1_decaps(ss_b, ct_buf, &sk1_s) == 0 &&
               memcmp(ss_a, ss_b, 32U) == 0);
    ohqc1_sk_zeroize(&sk1_s);

    check_true("ohqc3_encaps_pk roundtrip",
               ohqc3_sk_expand(&sk3_s, seed_buf) == 0 &&
               ohqc3_pk_parse(&pk3_s, sk3_s.pk_bytes) == 0 &&
               ohqc3_encaps_pk(ct_buf, ss_a, &pk3_s) == 0 &&
               ohqc3_decaps(ss_b, ct_buf, &sk3_s) == 0 &&
               memcmp(ss_a, ss_b, 32U) == 0);
    ohqc3_sk_zeroize(&sk3_s);

    check_true("ohqc5_encaps_pk roundtrip",
               ohqc5_sk_expand(&sk5_s, seed_buf) == 0 &&
               ohqc5_pk_parse(&pk5_s, sk5_s.pk_bytes) == 0 &&
               ohqc5_encaps_pk(ct_buf, ss_a, &pk5_s) == 0 &&
               ohqc5_decaps(ss_b, ct_buf, &sk5_s) == 0 &&
               memcmp(ss_a, ss_b, 32U) == 0);
    ohqc5_sk_zeroize(&sk5_s);

    /* Origami primitives NULL & length guards */
    ohqc_origami_permute512(NULL);
    ohqc_origami_permute512_inv(NULL);
    check_true("origami_derive guards",
               ohqc_origami_derive(ss_a, 32U, NULL, seed_buf, 32U, NULL, 0U) == -1 &&
               ohqc_origami_derive(ss_a, 32U, (const char *)long_dom, seed_buf, 32U, NULL, 0U) == -1 &&
               ohqc_origami_derive(NULL, 32U, "dom", seed_buf, 32U, NULL, 0U) == -1 &&
               ohqc_origami_derive(ss_a, 32U, "dom", NULL, 32U, NULL, 0U) == -1 &&
               ohqc_origami_derive(ss_a, 32U, "dom", seed_buf, 32U, NULL, 16U) == -1 &&
               ohqc_origami_derive(NULL, 0U, "dom", NULL, 0U, NULL, 0U) == 0);
    check_true("origami_aont guards",
               ohqc_origami_aont(NULL, msg_buf, 16U, "OHQC-1", dk_buf, coins_buf) == -1 &&
               ohqc_origami_aont(ss_a, msg_buf, 15U, "OHQC-1", dk_buf, coins_buf) == -1 &&
               ohqc_origami_aont_inv(NULL, msg_buf, 16U, "OHQC-1", dk_buf, coins_buf) == -1 &&
               ohqc_origami_aont_inv(ss_a, msg_buf, 15U, "OHQC-1", dk_buf, coins_buf) == -1);

    /* SHAKE256 sponge edge guards (auto-finalize on squeeze, zero-length absorb/squeeze) */
    ohqc_shake256_init(&sctx);
    ohqc_shake256_absorb(&sctx, NULL, 0U);
    ohqc_shake256_squeeze(&sctx, ss_a, 8U);
    ohqc_shake256_squeeze(&sctx, NULL, 0U);
    ohqc_shake256_finalize(&sctx);
    ohqc_shake256_zeroize(&sctx);

    /* Internal dispatch zero/small-size and multi-chunk Karatsuba guards */
    ohqc_dispatch_origami_absorb_blocks(st, NULL, 0U);
    ohqc_dispatch_origami_counter_xor(st, NULL, 0ULL, 0U);
    ohqc_dispatch_scatter_support(NULL, 0U, NULL, NULL, 0U);
    ohqc_scatter_support_purec(poly_c, 0U, 4U, NULL, NULL, 0U);
    ohqc_dispatch_fht128_decode(rx_buf, NULL, poly_c, 0U, 3U);
    ohqc_dispatch_fht128_decode(rx_buf, NULL, poly_c, 1U, 0U);
    memset(poly_c, 0, 128U * sizeof(uint64_t));
    ohqc_dispatch_fht128_decode(rx_buf, NULL, poly_c, 1U, 64U);
    check_true("fht128 m_dup=64 fallback", rx_buf[0] == 0U);
    ohqc_dispatch_rs_encode(cw_buf, msg_buf, 0U, 0U, 0U, ohqc_rs_gen15);
    ohqc_dispatch_poly_mul_mod(poly_c, poly_a, poly_b, 0U, 0U);
    poly_c[0] = 0xDEADBEEFULL;
    ohqc_dispatch_poly_mul_mod(poly_c, poly_a, poly_b, 961U, 61503U);
    check_true("poly_mul_mod w=961 out-of-range zeroed", poly_c[0] == 0ULL);

    memset(poly_a, 0, sizeof(poly_a));
    memset(poly_b, 0, sizeof(poly_b));
    poly_a[0] = 3ULL;
    poly_b[0] = 5ULL;
    ohqc_dispatch_poly_mul_mod(poly_c, poly_a, poly_b, 8U, 511U);
    check_true("poly_mul_mod w=8 fallback", poly_c[0] == 15ULL);

    for (i = 0U; i < 200U; i++) {
        poly_a[i] = 0x9E3779B97F4A7C15ULL * (uint64_t)(i + 1U);
        poly_b[i] = 0xD1B54A32D192ED03ULL * (uint64_t)(i + 7U);
    }
    poly_a[199] &= 0x7FFFFFFFFFFFFFFFULL;
    poly_b[199] &= 0x7FFFFFFFFFFFFFFFULL;
    ohqc_poly_mul_mod_purec(poly_ref, poly_a, poly_b, 200U, 12799U);
    ohqc_dispatch_poly_mul_mod(poly_c, poly_a, poly_b, 200U, 12799U);
    check_true("poly_mul_mod w=200 chunk=6 parity",
               memcmp(poly_c, poly_ref, 200U * sizeof(uint64_t)) == 0);
}

/* =========================================================================
 * 2b. Adversarial & Boundary Unit Tests for Coalesced Monotone Butterfly Scatter
 * ========================================================================= */

static void ref_scatter_direct_sweep(
    uint64_t *words_out, size_t w_start, size_t w_count,
    const uint32_t *w_idx, const uint64_t *bit_masks, size_t omega) {
    size_t i, k;
    for (i = 0U; i < w_count; i++) {
        uint32_t w = (uint32_t)(w_start + i);
        uint64_t acc = 0ULL;
        for (k = 0U; k < omega; k++) {
            if (w_idx[k] == w) {
                acc |= bit_masks[k];
            }
        }
        words_out[i] = acc;
    }
}

static void sort_u32_simple(uint32_t *a, size_t n) {
    size_t i, j;
    for (i = 0U; i < n; i++) {
        for (j = i + 1U; j < n; j++) {
            if (a[i] > a[j]) {
                uint32_t t = a[i];
                a[i] = a[j];
                a[j] = t;
            }
        }
    }
}

static void verify_scatter_case(
    const char *label, size_t w_count,
    const uint32_t *w_idx, const uint64_t *bit_masks, size_t omega) {
    uint64_t want[1032];
    uint64_t got[1032];

    ref_scatter_direct_sweep(want, 0U, w_count, w_idx, bit_masks, omega);

    memset(got, 0xA5, w_count * sizeof(uint64_t));
    ohqc_scatter_support_purec(got, 0U, w_count, w_idx, bit_masks, omega);
    check_true(label, memcmp(got, want, w_count * sizeof(uint64_t)) == 0);

    memset(got, 0x5A, w_count * sizeof(uint64_t));
    ohqc_dispatch_scatter_support(got, w_count, w_idx, bit_masks, omega);
    check_true(label, memcmp(got, want, w_count * sizeof(uint64_t)) == 0);
}

static void test_scatter_support_butterfly_adversarial(void) {
    static const size_t w_sizes[] = {
        1U, 3U, 4U, 15U, 16U, 31U, 32U, 33U,
        277U, 511U, 512U, 513U, 561U, 901U, 1024U, 1025U
    };
    static const struct {
        size_t n_bits;
        size_t w_count;
        size_t omegas[8];
        size_t n_omegas;
    } dims[3] = {
        {17669U, 277U, {66U, 67U, 73U, 75U, 76U, 0U, 0U, 0U}, 5U},
        {35851U, 561U, {100U, 101U, 109U, 114U, 116U, 0U, 0U, 0U}, 5U},
        {57637U, 901U, {131U, 132U, 141U, 149U, 150U, 152U, 256U, 260U}, 8U}
    };
    uint32_t w_idx[264];
    uint64_t bm[264];
    uint32_t pos[264];
    uint64_t tail_want[16];
    uint64_t tail_got[16];
    uint64_t rng = 0x243F6A8885A308D3ULL;
    size_t s, b, k, j, trial;

    /* 1. Boundary word counts, empty omega, bit 0 of word 0, top bit of w_count-1, 64-way word collision */
    for (s = 0U; s < sizeof(w_sizes) / sizeof(w_sizes[0]); s++) {
        size_t wc = w_sizes[s];
        uint32_t mid = (uint32_t)(wc / 2U);

        verify_scatter_case("scatter empty omega", wc, NULL, NULL, 0U);

        w_idx[0] = 0U;
        bm[0] = 1ULL;
        verify_scatter_case("scatter bit0 word0", wc, w_idx, bm, 1U);

        w_idx[0] = (uint32_t)(wc - 1U);
        bm[0] = 1ULL << 63U;
        verify_scatter_case("scatter topbit lastword", wc, w_idx, bm, 1U);

        w_idx[0] = 0U;
        bm[0] = 1ULL;
        for (b = 0U; b < 64U; b++) {
            w_idx[1U + b] = mid;
            bm[1U + b] = 1ULL << (unsigned int)b;
        }
        w_idx[65] = (uint32_t)(wc - 1U);
        bm[65] = 1ULL << 63U;
        verify_scatter_case("scatter extremes + 64-way collision", wc, w_idx, bm, 66U);
    }

    /* 2. All 150 support bits colliding in a single word (0, 255, 256, mid, w_count-1) + non-zero w_start tail */
    for (s = 0U; s < 3U; s++) {
        size_t wc = dims[s].w_count;
        uint32_t targets[5];
        targets[0] = 0U;
        targets[1] = 255U;
        targets[2] = 256U;
        targets[3] = (uint32_t)(wc / 2U);
        targets[4] = (uint32_t)(wc - 1U);
        for (j = 0U; j < 5U; j++) {
            for (k = 0U; k < 150U; k++) {
                w_idx[k] = targets[j];
                bm[k] = 1ULL << (unsigned int)(k & 63U);
            }
            verify_scatter_case("scatter 150-way single-word collision", wc, w_idx, bm, 150U);
        }

        /* Explicit non-zero w_start tail window check for SIMD tail dispatch */
        for (k = 0U; k < 16U; k++) {
            w_idx[k] = (uint32_t)(wc - 16U + k);
            bm[k] = 0x8000000000000001ULL ^ ((uint64_t)(k + 1U) << 17U);
        }
        ref_scatter_direct_sweep(tail_want, wc - 13U, 13U, w_idx, bm, 16U);
        memset(tail_got, 0xCC, sizeof(tail_got));
        ohqc_scatter_support_purec(tail_got, wc - 13U, 13U, w_idx, bm, 16U);
        check_true("scatter non-zero w_start tail",
                   memcmp(tail_got, tail_want, 13U * sizeof(uint64_t)) == 0);
    }

    /* 3. 500 random sorted vectors across OHQC-1/3/5 dimensions against reference direct sweep */
    for (trial = 0U; trial < 500U; trial++) {
        size_t d_idx = trial % 3U;
        size_t nb = dims[d_idx].n_bits;
        size_t wc = dims[d_idx].w_count;
        size_t om = dims[d_idx].omegas[(trial / 3U) % dims[d_idx].n_omegas];
        for (k = 0U; k < om; k++) {
            uint32_t m = (uint32_t)(nb - om + k);
            uint32_t r;
            rng ^= rng << 13U;
            rng ^= rng >> 7U;
            rng ^= rng << 17U;
            r = (uint32_t)(rng % (uint64_t)(m + 1U));
            for (j = 0U; j < k; j++) {
                if (pos[j] == r) {
                    r = m;
                    break;
                }
            }
            pos[k] = r;
        }
        sort_u32_simple(pos, om);
        for (k = 0U; k < om; k++) {
            w_idx[k] = pos[k] >> 6U;
            bm[k] = 1ULL << (unsigned int)(pos[k] & 63U);
        }
        verify_scatter_case("scatter 500 random sorted parity", wc, w_idx, bm, om);
    }
}

/* =========================================================================
 * 3. Pairwise Cross-Tier Parity Matrix
 * ========================================================================= */

static void test_pairwise_tier_matrix(void) {
    const char *tiers[8];
    size_t n_tiers = ohqc_available_tiers(tiers, 8U);
    static uint8_t pk_a[OHQC5_PUBLIC_KEY_SIZE], pk_b[OHQC5_PUBLIC_KEY_SIZE];
    static uint8_t ct_a[OHQC5_CIPHERTEXT_SIZE], ct_b[OHQC5_CIPHERTEXT_SIZE];
    uint8_t dk_a[32], dk_b[32], ss_a[32], ss_b[32];
    uint8_t seed[32], coins[48];
    size_t i, j;

    for (i = 0U; i < 32U; i++) {
        seed[i] = (uint8_t)(0x31U + i * 5U);
    }
    for (i = 0U; i < 48U; i++) {
        coins[i] = (uint8_t)(0x77U + i * 9U);
    }

    for (i = 0U; i < n_tiers; i++) {
        for (j = 0U; j < n_tiers; j++) {
            check_true("set tier A", ohqc_set_tier(tiers[i]) == 0);
            check_true("tier A keygen5", ohqc5_keygen_derand(pk_a, dk_a, seed) == 0);
            check_true("tier A encaps5", ohqc5_encaps_derand(ct_a, ss_a, pk_a, coins) == 0);

            check_true("set tier B", ohqc_set_tier(tiers[j]) == 0);
            check_true("tier B keygen5", ohqc5_keygen_derand(pk_b, dk_b, seed) == 0);
            check_true("tier B encaps5", ohqc5_encaps_derand(ct_b, ss_b, pk_a, coins) == 0);

            check_true("cross-tier pk5 match", memcmp(pk_a, pk_b, OHQC5_PUBLIC_KEY_SIZE) == 0);
            check_true("cross-tier ct5 match", memcmp(ct_a, ct_b, OHQC5_CIPHERTEXT_SIZE) == 0);
            check_true("cross-tier ss5 match", memcmp(ss_a, ss_b, 32U) == 0);
            check_true("cross-tier decaps5 match",
                       ohqc5_decaps_seed(ss_b, ct_a, dk_a) == 0 && memcmp(ss_a, ss_b, 32U) == 0);
        }
    }
}

static void rm17_encode_byte_ref(uint8_t b_val, uint64_t *w0_out, uint64_t *w1_out) {
    uint32_t b = (uint32_t)b_val;
    uint64_t w0 = (0ULL - (uint64_t)((b >> 7U) & 1U))
                ^ ((0ULL - (uint64_t)((b >> 0U) & 1U)) & 0xAAAAAAAAAAAAAAAAULL)
                ^ ((0ULL - (uint64_t)((b >> 1U) & 1U)) & 0xCCCCCCCCCCCCCCCCULL)
                ^ ((0ULL - (uint64_t)((b >> 2U) & 1U)) & 0xF0F0F0F0F0F0F0F0ULL)
                ^ ((0ULL - (uint64_t)((b >> 3U) & 1U)) & 0xFF00FF00FF00FF00ULL)
                ^ ((0ULL - (uint64_t)((b >> 4U) & 1U)) & 0xFFFF0000FFFF0000ULL)
                ^ ((0ULL - (uint64_t)((b >> 5U) & 1U)) & 0xFFFFFFFF00000000ULL);
    *w0_out = w0;
    *w1_out = w0 ^ (0ULL - (uint64_t)((b >> 6U) & 1U));
}

static void test_fht128_syndrome_tiebreak_coset_equivariance(void) {
    static const uint8_t partners[31] = {
        0x01U, 0x02U, 0x03U, 0x04U, 0x07U, 0x08U, 0x0FU, 0x10U,
        0x15U, 0x1FU, 0x20U, 0x2AU, 0x33U, 0x3FU, 0x40U, 0x48U,
        0x4FU, 0x7EU, 0x7FU, 0x80U, 0x81U, 0x82U, 0x96U, 0xAAU,
        0xC0U, 0xC8U, 0xCFU, 0xE1U, 0xF0U, 0xFEU, 0xFFU
    };
    static const size_t m_dups[3] = { 2U, 3U, 5U };
    static uint64_t cw0[256], cw1[256];
    static uint64_t err_words[128][10];
    static uint64_t v_words[256U * 2U * 5U];
    uint32_t supp[640];
    uint8_t rx_ref[256], rx_got[256];
    const char *tiers[8];
    size_t n_tiers = ohqc_available_tiers(tiers, 8U);
    size_t b_idx, m_idx, p_idx, e_idx, t_idx, rep, bit;
    int coset_ok = 1;
    int tier_ok = 1;

    for (b_idx = 0U; b_idx < 256U; b_idx++) {
        rm17_encode_byte_ref((uint8_t)b_idx, &cw0[b_idx], &cw1[b_idx]);
    }

    for (m_idx = 0U; m_idx < 3U; m_idx++) {
        size_t m_dup = m_dups[m_idx];
        size_t n_err = 0U;
        uint64_t rng;

        for (p_idx = 0U; p_idx < sizeof(partners); p_idx++) {
            uint8_t delta = partners[p_idx];
            uint64_t d0, d1, shuf_rng;
            size_t n_supp = 0U;
            size_t half, s_idx;

            if (delta == 0x80U && (m_dup & 1U) != 0U) {
                continue;
            }
            d0 = cw0[delta];
            d1 = cw1[delta];
            for (rep = 0U; rep < m_dup; rep++) {
                for (bit = 0U; bit < 64U; bit++) {
                    if (((d0 >> bit) & 1ULL) != 0ULL) {
                        supp[n_supp++] = (uint32_t)(rep * 128U + bit);
                    }
                }
                for (bit = 0U; bit < 64U; bit++) {
                    if (((d1 >> bit) & 1ULL) != 0ULL) {
                        supp[n_supp++] = (uint32_t)(rep * 128U + 64U + bit);
                    }
                }
            }
            shuf_rng = 0xD1B54A32D192ED03ULL ^ (uint64_t)(p_idx * 257U + m_dup);
            for (s_idx = n_supp - 1U; s_idx > 0U; s_idx--) {
                size_t swap_j;
                uint32_t tmp;
                shuf_rng ^= shuf_rng << 13U;
                shuf_rng ^= shuf_rng >> 7U;
                shuf_rng ^= shuf_rng << 17U;
                swap_j = (size_t)(shuf_rng % (uint64_t)(s_idx + 1U));
                tmp = supp[s_idx];
                supp[s_idx] = supp[swap_j];
                supp[swap_j] = tmp;
            }
            memset(err_words[n_err], 0, sizeof(err_words[n_err]));
            half = n_supp / 2U;
            for (s_idx = 0U; s_idx < half; s_idx++) {
                uint32_t pos = supp[s_idx];
                err_words[n_err][pos / 64U] |= 1ULL << (pos % 64U);
            }
            n_err++;
        }

        rng = 0x9E3779B97F4A7C15ULL ^ (uint64_t)m_dup;
        for (p_idx = 0U; p_idx < 64U; p_idx++) {
            size_t w_idx;
            memset(err_words[n_err], 0, sizeof(err_words[n_err]));
            for (w_idx = 0U; w_idx < 2U * m_dup; w_idx++) {
                uint64_t r0, r1, mask_w;
                rng ^= rng << 13U;
                rng ^= rng >> 7U;
                rng ^= rng << 17U;
                r0 = rng;
                rng ^= rng << 13U;
                rng ^= rng >> 7U;
                rng ^= rng << 17U;
                r1 = rng;
                mask_w = r0 & r1;
                if ((p_idx & 1U) != 0U) {
                    uint64_t r2, r3;
                    rng ^= rng << 13U;
                    rng ^= rng >> 7U;
                    rng ^= rng << 17U;
                    r2 = rng;
                    rng ^= rng << 13U;
                    rng ^= rng >> 7U;
                    rng ^= rng << 17U;
                    r3 = rng;
                    mask_w |= r2 & r3;
                }
                err_words[n_err][w_idx] = mask_w;
            }
            n_err++;
        }

        for (e_idx = 0U; e_idx < n_err; e_idx++) {
            uint8_t d0_byte;
            for (b_idx = 0U; b_idx < 256U; b_idx++) {
                size_t base = b_idx * 2U * m_dup;
                for (rep = 0U; rep < m_dup; rep++) {
                    v_words[base + 2U * rep] = cw0[b_idx] ^ err_words[e_idx][2U * rep];
                    v_words[base + 2U * rep + 1U] = cw1[b_idx] ^ err_words[e_idx][2U * rep + 1U];
                }
            }
            (void)ohqc_set_tier("purec");
            ohqc_dispatch_fht128_decode(rx_ref, NULL, v_words, 256U, m_dup);
            d0_byte = rx_ref[0];
            for (b_idx = 0U; b_idx < 256U; b_idx++) {
                if (rx_ref[b_idx] != (uint8_t)((uint8_t)b_idx ^ d0_byte)) {
                    coset_ok = 0;
                }
            }
            for (t_idx = 0U; t_idx < n_tiers; t_idx++) {
                (void)ohqc_set_tier(tiers[t_idx]);
                memset(rx_got, 0, sizeof(rx_got));
                ohqc_dispatch_fht128_decode(rx_got, NULL, v_words, 256U, m_dup);
                if (memcmp(rx_got, rx_ref, 256U) != 0) {
                    tier_ok = 0;
                }
            }
        }
    }

    check_true("FHT-128 syndrome tie-break 256-coset equivariance", coset_ok == 1);
    check_true("FHT-128 syndrome tie-break cross-tier parity", tier_ok == 1);
}

static void concat_encode_ref(
    uint64_t *w_out, uint8_t *cw_out, const uint8_t *msg,
    size_t n1, size_t k, size_t delta, size_t m_dup, const uint8_t *gen_poly) {
    size_t u, rep;
    ohqc_rs_encode_purec(cw_out, msg, n1, k, delta, gen_poly);
    for (u = 0U; u < n1; u++) {
        uint64_t r0, r1;
        rm17_encode_byte_ref(cw_out[u], &r0, &r1);
        for (rep = 0U; rep < m_dup; rep++) {
            w_out[(u * m_dup + rep) * 2U + 0U] = r0;
            w_out[(u * m_dup + rep) * 2U + 1U] = r1;
        }
    }
}

static void inject_low_margin_rm_flip(
    uint64_t *blk_words, size_t m_dup, uint8_t delta_b, size_t n_flips) {
    uint64_t d0, d1;
    size_t flipped = 0U;
    size_t rep, bit;

    rm17_encode_byte_ref(delta_b, &d0, &d1);
    for (rep = 0U; rep < m_dup && flipped < n_flips; rep++) {
        for (bit = 0U; bit < 64U && flipped < n_flips; bit++) {
            if (((d0 >> bit) & 1ULL) != 0ULL) {
                blk_words[2U * rep + 0U] ^= (1ULL << (unsigned int)bit);
                flipped++;
            }
        }
        for (bit = 0U; bit < 64U && flipped < n_flips; bit++) {
            if (((d1 >> bit) & 1ULL) != 0ULL) {
                blk_words[2U * rep + 1U] ^= (1ULL << (unsigned int)bit);
                flipped++;
            }
        }
    }
}

/* (a) Soft-Margin GMD-RS rescuing 16..28+ low-margin RM(1,7) block errors
 *     strictly beyond the hard-decision RS radius t = 15 / 16 / 29 across all tiers. */
static void test_gmd_rs_beyond_hard_radius(void) {
    static const struct {
        size_t n1;
        size_t k;
        size_t delta;
        size_t m_dup;
        const uint8_t *gen_poly;
        size_t err_min;
        size_t err_max;
    } cases[3] = {
        {OHQC1_N1, OHQC1_K, OHQC1_DELTA, OHQC1_M_DUP, ohqc_rs_gen15, 16U, 28U},
        {OHQC3_N1, OHQC3_K, OHQC3_DELTA, OHQC3_M_DUP, ohqc_rs_gen16, 17U, 30U},
        {OHQC5_N1, OHQC5_K, OHQC5_DELTA, OHQC5_M_DUP, ohqc_rs_gen29, 30U, 56U}
    };
    static uint64_t w_words[OHQC5_V_WORDS];
    const char *tiers[8];
    size_t n_tiers = ohqc_available_tiers(tiers, 8U);
    uint8_t msg[OHQC5_K] = {0U}, cw[OHQC5_N1] = {0U}, rx[OHQC5_N1] = {0U};
    uint8_t hard_dec[OHQC5_K] = {0U}, gmd_dec[OHQC5_K] = {0U};
    uint16_t margins[OHQC5_N1] = {0U};
    size_t c_idx, e_cnt, t_idx, i;
    int all_ok = 1;

    for (c_idx = 0U; c_idx < 3U; c_idx++) {
        size_t n1 = cases[c_idx].n1;
        size_t k = cases[c_idx].k;
        size_t delta = cases[c_idx].delta;
        size_t m_dup = cases[c_idx].m_dup;
        const uint8_t *gen = cases[c_idx].gen_poly;
        size_t flip_low = 32U * m_dup + 1U;

        for (i = 0U; i < k; i++) {
            msg[i] = (uint8_t)(0x4BU + i * 19U + c_idx * 31U);
        }

        for (e_cnt = cases[c_idx].err_min; e_cnt <= cases[c_idx].err_max; e_cnt++) {
            concat_encode_ref(w_words, cw, msg, n1, k, delta, m_dup, gen);

            /* Add light 3-bit noise on clean blocks and low-margin (margin == 4) hard errors on e_cnt blocks */
            for (i = 0U; i < n1; i++) {
                size_t blk_off = ((i * 13U + e_cnt) % n1);
                if (i < e_cnt) {
                    uint8_t db = (uint8_t)(1U + ((i * 11U + c_idx) % 126U));
                    inject_low_margin_rm_flip(&w_words[blk_off * 2U * m_dup], m_dup, db, flip_low);
                } else {
                    w_words[blk_off * 2U * m_dup] ^= 0x0001000200040000ULL;
                }
            }

            for (t_idx = 0U; t_idx < n_tiers; t_idx++) {
                size_t sym_errs = 0U;
                uint32_t h_ok, g_ok;
                (void)ohqc_set_tier(tiers[t_idx]);
                ohqc_dispatch_fht128_decode(rx, margins, w_words, n1, m_dup);
                for (i = 0U; i < n1; i++) {
                    if (rx[i] != cw[i]) {
                        sym_errs++;
                    }
                }
                if (sym_errs != e_cnt) {
                    all_ok = 0;
                }

                /* Hard-decision RS must NOT recover e_cnt > delta symbol errors */
                memset(hard_dec, 0, sizeof(hard_dec));
                h_ok = ohqc_dispatch_rs_decode_ct(hard_dec, rx, n1, k, delta);
                if (h_ok == 1U && memcmp(hard_dec, msg, k) == 0) {
                    all_ok = 0;
                }

                /* Soft-Margin GMD-RS MUST rescue all e_cnt low-margin errors */
                memset(gmd_dec, 0, sizeof(gmd_dec));
                g_ok = ohqc_dispatch_gmd_rs_decode_ct(
                    gmd_dec, rx, margins, w_words, n1, k, delta, m_dup, gen);
                if (g_ok != 1U || memcmp(gmd_dec, msg, k) != 0) {
                    all_ok = 0;
                }
            }
        }
    }
    check_true("GMD-RS rescues 16..28 (OHQC-1/3) & 30..56 (OHQC-5) low-margin errors beyond hard radius",
               all_ok == 1);
}

/* (b) High-erasure s = two_d (30, 32, 58) pure-erasure interpolation
 *     and concatenated binary-distance miscorrection immunity across all tiers. */
static void test_gmd_rs_pure_erasure_and_miscorrection(void) {
    static const struct {
        size_t n1;
        size_t k;
        size_t delta;
        size_t m_dup;
        const uint8_t *gen_poly;
    } specs[3] = {
        {OHQC1_N1, OHQC1_K, OHQC1_DELTA, OHQC1_M_DUP, ohqc_rs_gen15},
        {OHQC3_N1, OHQC3_K, OHQC3_DELTA, OHQC3_M_DUP, ohqc_rs_gen16},
        {OHQC5_N1, OHQC5_K, OHQC5_DELTA, OHQC5_M_DUP, ohqc_rs_gen29}
    };
    static uint64_t w_words[OHQC5_V_WORDS];
    static uint64_t w_alt[OHQC5_V_WORDS];
    const char *tiers[8];
    size_t n_tiers = ohqc_available_tiers(tiers, 8U);
    uint8_t msg[OHQC5_K] = {0U}, msg_alt[OHQC5_K] = {0U}, cw[OHQC5_N1] = {0U}, cw_alt[OHQC5_N1] = {0U};
    uint8_t rx[OHQC5_N1] = {0U}, rx_ref[OHQC5_N1] = {0U}, dec[OHQC5_K] = {0U}, dec_ref[OHQC5_K] = {0U};
    uint16_t margins[OHQC5_N1] = {0U}, margins_ref[OHQC5_N1] = {0U};
    size_t s_idx, t_idx, i;
    int pure_erasure_ok = 1;
    int miscorr_ok = 1;

    for (s_idx = 0U; s_idx < 3U; s_idx++) {
        size_t n1 = specs[s_idx].n1;
        size_t k = specs[s_idx].k;
        size_t delta = specs[s_idx].delta;
        size_t two_d = 2U * delta;
        size_t m_dup = specs[s_idx].m_dup;
        const uint8_t *gen = specs[s_idx].gen_poly;
        size_t flip_low = 32U * m_dup + 1U;

        for (i = 0U; i < k; i++) {
            msg[i] = (uint8_t)(0x91U ^ (uint32_t)(i * 23U + s_idx * 7U));
            msg_alt[i] = (uint8_t)(msg[i] ^ ((i == 0U) ? 0x5AU : 0x00U));
        }

        /* 1. Pure-erasure s = two_d (30, 32, 58) interpolation:
         *    Corrupt exactly two_d non-contiguous blocks with low-margin hard errors (margin == 4).
         *    Every s < two_d trial has two_d - s un-erased errors > (two_d - s)/2 and fails;
         *    ONLY the s = two_d trial (rem = 0, l_err = 0) interpolates msg from the k clean blocks. */
        concat_encode_ref(w_words, cw, msg, n1, k, delta, m_dup, gen);
        for (i = 0U; i < two_d; i++) {
            size_t blk = ((i * 13U + 5U) % n1);
            /* Ensure two_d distinct positions (gcd(13, 46)=1, gcd(13, 56)=1, gcd(13, 90)=1) */
            uint8_t db = (uint8_t)(1U + ((i * 17U) % 126U));
            inject_low_margin_rm_flip(&w_words[blk * 2U * m_dup], m_dup, db, flip_low);
        }

        for (t_idx = 0U; t_idx < n_tiers; t_idx++) {
            size_t sym_errs = 0U;
            uint32_t ok;
            (void)ohqc_set_tier(tiers[t_idx]);
            ohqc_dispatch_fht128_decode(rx, margins, w_words, n1, m_dup);
            for (i = 0U; i < n1; i++) {
                if (rx[i] != cw[i]) {
                    sym_errs++;
                }
            }
            if (sym_errs != two_d) {
                pure_erasure_ok = 0;
            }
            memset(dec, 0, sizeof(dec));
            ok = ohqc_dispatch_gmd_rs_decode_ct(
                dec, rx, margins, w_words, n1, k, delta, m_dup, gen);
            if (ok != 1U || memcmp(dec, msg, k) != 0) {
                pure_erasure_ok = 0;
            }
        }

        /* 2. Miscorrection immunity via concatenated Dup_m-RM(1,7) distance scoring:
         *    Start from valid RS codeword cw_alt, then overwrite n1 - (delta - 1) blocks with
         *    high-confidence cw (msg) blocks and leave (delta - 1) blocks hard-decoded as cw_alt
         *    plus (two_d - (delta - 1)) blocks of cw_alt at low margin == 4 so rx lies within
         *    hard radius (delta - 1) of cw_alt in RS symbol metric if high-margin cw blocks were
         *    fewer, OR craft rx directly at RS distance delta from cw_alt (high binary distance)
         *    while low-margin erasures lead to msg (low binary distance to w_words)! */
        concat_encode_ref(w_words, cw, msg, n1, k, delta, m_dup, gen);
        concat_encode_ref(w_alt, cw_alt, msg_alt, n1, k, delta, m_dup, gen);
        {
            /* cw and cw_alt differ in >= two_d + 1 >= 31 positions.
             * On (two_d - 2) differing positions, push w_words just across the RM threshold
             * (32*m_dup + 1 bit flips, margin == 4) so hard rx[u] == cw_alt[u], while keeping
             * binary distance to Encode(msg) much smaller than to Encode(cw_alt).
             * At small s, BM miscorrects rx toward cw_alt (since rx agrees with cw_alt on
             * all but <= delta positions when two_d - 2 >= n1 - delta? For OHQC-5: n1=90, two_d=58,
             * if cw and cw_alt differ in 59 blocks and 56 of them are flipped to margin-4 cw_alt,
             * rx is at RS distance 3 <= 29 from cw_alt! So s = 0 BM outputs msg_alt with trial_ok == 1!).
             * Meanwhile binary distance of w_words to Encode(msg): 56 * (32*m_dup + 1), whereas
             * binary distance to Encode(msg_alt): 56 * (32*m_dup - 1) + 3 * (64*m_dup) (strictly larger
             * by 192*m_dup - 112 = 848 bits on OHQC-5, 464 bits on OHQC-1!).
             * Thus s = 0 miscorrects to msg_alt, s = 56 recovers msg, and GMD-RS distance scoring
             * MUST reject the s = 0 miscorrection and select msg! */
            size_t diff_cnt = 0U;
            size_t target_flips = two_d - 2U;
            for (i = 0U; i < n1; i++) {
                if (cw[i] != cw_alt[i] && diff_cnt < target_flips) {
                    uint8_t db = (uint8_t)(cw[i] ^ cw_alt[i]);
                    if (db == 0x80U) {
                        /* RM(0x80) has weight 128*m_dup; flip 64*m_dup + 1 bits */
                        inject_low_margin_rm_flip(&w_words[i * 2U * m_dup], m_dup, db, 64U * m_dup + 1U);
                    } else {
                        inject_low_margin_rm_flip(&w_words[i * 2U * m_dup], m_dup, db, flip_low);
                    }
                    diff_cnt++;
                }
            }

            (void)ohqc_set_tier("purec");
            ohqc_dispatch_fht128_decode(rx_ref, margins_ref, w_words, n1, m_dup);
            /* Confirm hard-decision RS at s = 0 genuinely miscorrects when rx is within delta of cw_alt */
            {
                uint8_t s0_dec[OHQC5_K];
                uint32_t s0_ok = ohqc_rs_decode_ct_purec(s0_dec, rx_ref, n1, k, delta);
                size_t rem_diffs = 0U;
                for (i = 0U; i < n1; i++) {
                    if (rx_ref[i] != cw_alt[i]) {
                        rem_diffs++;
                    }
                }
                if (rem_diffs <= delta && (s0_ok != 1U || memcmp(s0_dec, msg_alt, k) != 0)) {
                    miscorr_ok = 0;
                }
            }
            if (ohqc_dispatch_gmd_rs_decode_ct(
                    dec_ref, rx_ref, margins_ref, w_words, n1, k, delta, m_dup, gen) != 1U ||
                memcmp(dec_ref, msg, k) != 0) {
                miscorr_ok = 0;
            }

            for (t_idx = 0U; t_idx < n_tiers; t_idx++) {
                uint32_t ok;
                (void)ohqc_set_tier(tiers[t_idx]);
                ohqc_dispatch_fht128_decode(rx, margins, w_words, n1, m_dup);
                if (memcmp(rx, rx_ref, n1) != 0 ||
                    memcmp(margins, margins_ref, n1 * sizeof(uint16_t)) != 0) {
                    miscorr_ok = 0;
                }
                memset(dec, 0, sizeof(dec));
                ok = ohqc_dispatch_gmd_rs_decode_ct(
                    dec, rx, margins, w_words, n1, k, delta, m_dup, gen);
                if (ok != 1U || memcmp(dec, msg, k) != 0) {
                    miscorr_ok = 0;
                }
            }
        }
    }

    check_true("GMD-RS pure-erasure s = two_d (30, 32, 58) interpolation across tiers",
               pure_erasure_ok == 1);
    check_true("GMD-RS concatenated binary-distance miscorrection immunity across tiers",
               miscorr_ok == 1);
}

/* (c) Randomized coset-equivariance differential test:
 *     Decode_GMD(Encode(m) ^ e') == m ^ Decode_GMD(e')
 *     across multi-way Walsh ties (margin == 0), H[u] == 0 zero-spectrum blocks (m_dup = 2),
 *     beyond-hard-radius errors, and dense beyond-radius noise across all tiers. */
static void test_gmd_rs_coset_equivariance(void) {
    static const struct {
        size_t n1;
        size_t k;
        size_t delta;
        size_t m_dup;
        const uint8_t *gen_poly;
    } configs[4] = {
        {OHQC1_N1, OHQC1_K, OHQC1_DELTA, OHQC1_M_DUP, ohqc_rs_gen15},
        {OHQC1_N1, OHQC1_K, OHQC1_DELTA, 2U,          ohqc_rs_gen15}, /* m_dup=2 admits H[u]==0 for all u */
        {OHQC3_N1, OHQC3_K, OHQC3_DELTA, OHQC3_M_DUP, ohqc_rs_gen16},
        {OHQC5_N1, OHQC5_K, OHQC5_DELTA, OHQC5_M_DUP, ohqc_rs_gen29}
    };
    static uint64_t err_vec[OHQC5_V_WORDS];
    static uint64_t cw_vec[OHQC5_V_WORDS];
    static uint64_t noisy_vec[OHQC5_V_WORDS];
    const char *tiers[8];
    size_t n_tiers = ohqc_available_tiers(tiers, 8U);
    uint8_t msg[OHQC5_K] = {0U}, cw_bytes[OHQC5_N1] = {0U};
    uint8_t rx_e[OHQC5_N1] = {0U}, rx_m[OHQC5_N1] = {0U}, rx_tier[OHQC5_N1] = {0U};
    uint16_t mar_e[OHQC5_N1] = {0U}, mar_m[OHQC5_N1] = {0U}, mar_tier[OHQC5_N1] = {0U};
    uint8_t dec_e[OHQC5_K] = {0U}, dec_m[OHQC5_K] = {0U}, dec_tier[OHQC5_K] = {0U};
    uint64_t rng = 0x6A09E667F3BCC908ULL;
    size_t cfg_idx, trial, t_idx, u, i;
    int equivariance_ok = 1;
    int parity_ok = 1;

    for (cfg_idx = 0U; cfg_idx < 4U; cfg_idx++) {
        size_t n1 = configs[cfg_idx].n1;
        size_t k = configs[cfg_idx].k;
        size_t delta = configs[cfg_idx].delta;
        size_t m_dup = configs[cfg_idx].m_dup;
        const uint8_t *gen = configs[cfg_idx].gen_poly;
        size_t v_words_len = n1 * 2U * m_dup;

        for (trial = 0U; trial < 24U; trial++) {
            uint32_t ok_e, ok_m;

            /* Random message m and its concatenated codeword Encode(m) */
            for (i = 0U; i < k; i++) {
                rng ^= rng << 13U;
                rng ^= rng >> 7U;
                rng ^= rng << 17U;
                msg[i] = (uint8_t)(rng & 0xFFULL);
            }
            concat_encode_ref(cw_vec, cw_bytes, msg, n1, k, delta, m_dup, gen);
            memset(err_vec, 0, v_words_len * sizeof(uint64_t));

            for (u = 0U; u < n1; u++) {
                uint64_t *blk = &err_vec[u * 2U * m_dup];
                size_t mode = (trial + u) % 5U;

                if (m_dup == 2U && mode == 0U) {
                    /* All-zero Walsh spectrum H[0..127] == 0 (margin == 0, 128-way tie):
                     * replication 1 is exact bitwise complement of replication 0. */
                    rng ^= rng << 13U;
                    rng ^= rng >> 7U;
                    rng ^= rng << 17U;
                    blk[0] = rng;
                    rng ^= rng << 13U;
                    rng ^= rng >> 7U;
                    rng ^= rng << 17U;
                    blk[1] = rng;
                    blk[2] = ~blk[0];
                    blk[3] = ~blk[1];
                } else if (mode == 1U) {
                    /* Exact 2-way Walsh tie (margin == 0): flip exactly 32 * m_dup bits of RM(db) */
                    uint8_t db = (uint8_t)(1U + ((u * 7U + trial) % 126U));
                    inject_low_margin_rm_flip(blk, m_dup, db, 32U * m_dup);
                } else if (mode == 2U) {
                    /* Exact 4-way Walsh tie (margin == 0): first quarter 0x00, second RM(0x01),
                     * third RM(0x02), fourth RM(0x03) across each replication -> |H|==32*m_dup on 4 peaks! */
                    size_t rep;
                    for (rep = 0U; rep < m_dup; rep++) {
                        /* Bits 0..31 = 0, bits 32..63 = 0xAAAA..., bits 64..95 = 0xCCCC..., bits 96..127 = 0x6666... */
                        blk[2U * rep + 0U] = 0xAAAAAAAA00000000ULL;
                        blk[2U * rep + 1U] = 0x66666666CCCCCCCCULL;
                    }
                } else if (mode == 3U) {
                    /* Dense beyond-radius arbitrary random noise */
                    size_t w;
                    for (w = 0U; w < 2U * m_dup; w++) {
                        rng ^= rng << 13U;
                        rng ^= rng >> 7U;
                        rng ^= rng << 17U;
                        blk[w] = rng;
                    }
                } else {
                    /* Sparse / medium noise */
                    size_t w;
                    for (w = 0U; w < 2U * m_dup; w++) {
                        uint64_t a, b;
                        rng ^= rng << 13U;
                        rng ^= rng >> 7U;
                        rng ^= rng << 17U;
                        a = rng;
                        rng ^= rng << 13U;
                        rng ^= rng >> 7U;
                        rng ^= rng << 17U;
                        b = rng;
                        blk[w] = a & b;
                    }
                }
            }

            for (i = 0U; i < v_words_len; i++) {
                noisy_vec[i] = cw_vec[i] ^ err_vec[i];
            }

            (void)ohqc_set_tier("purec");
            ohqc_dispatch_fht128_decode(rx_e, mar_e, err_vec, n1, m_dup);
            ok_e = ohqc_dispatch_gmd_rs_decode_ct(
                dec_e, rx_e, mar_e, err_vec, n1, k, delta, m_dup, gen);

            ohqc_dispatch_fht128_decode(rx_m, mar_m, noisy_vec, n1, m_dup);
            ok_m = ohqc_dispatch_gmd_rs_decode_ct(
                dec_m, rx_m, mar_m, noisy_vec, n1, k, delta, m_dup, gen);

            /* Margins must be invariant under codeword translation, and when m_dup=2 & mode==0, mar==0 */
            if (ok_e != 1U || ok_m != 1U ||
                memcmp(mar_e, mar_m, n1 * sizeof(uint16_t)) != 0) {
                equivariance_ok = 0;
            }
            for (u = 0U; u < n1; u++) {
                if (rx_m[u] != (uint8_t)(cw_bytes[u] ^ rx_e[u])) {
                    equivariance_ok = 0;
                }
                if (m_dup == 2U && ((trial + u) % 5U) == 0U && mar_e[u] != 0U) {
                    equivariance_ok = 0;
                }
                if (((trial + u) % 5U) == 1U && mar_e[u] != 0U) {
                    equivariance_ok = 0;
                }
                if (((trial + u) % 5U) == 2U && mar_e[u] != 0U) {
                    equivariance_ok = 0;
                }
            }
            for (i = 0U; i < k; i++) {
                if (dec_m[i] != (uint8_t)(msg[i] ^ dec_e[i])) {
                    equivariance_ok = 0;
                }
            }

            /* Differential parity across all available hardware tiers */
            for (t_idx = 0U; t_idx < n_tiers; t_idx++) {
                uint32_t ok_t;
                (void)ohqc_set_tier(tiers[t_idx]);
                memset(rx_tier, 0, sizeof(rx_tier));
                memset(mar_tier, 0, sizeof(mar_tier));
                memset(dec_tier, 0, sizeof(dec_tier));
                ohqc_dispatch_fht128_decode(rx_tier, mar_tier, noisy_vec, n1, m_dup);
                ok_t = ohqc_dispatch_gmd_rs_decode_ct(
                    dec_tier, rx_tier, mar_tier, noisy_vec, n1, k, delta, m_dup, gen);
                if (ok_t != ok_m ||
                    memcmp(rx_tier, rx_m, n1) != 0 ||
                    memcmp(mar_tier, mar_m, n1 * sizeof(uint16_t)) != 0 ||
                    memcmp(dec_tier, dec_m, k) != 0) {
                    parity_ok = 0;
                }
            }
        }
    }

    check_true("GMD-RS coset equivariance Decode_GMD(Encode(m)^e') == m ^ Decode_GMD(e')",
               equivariance_ok == 1);
    check_true("GMD-RS coset equivariance & soft-margin cross-tier differential parity",
               parity_ok == 1);
}

/* =========================================================================
 * 4. Multi-Threaded pthread Concurrency Test
 * ========================================================================= */

#if OHQC_HAS_PTHREAD_TEST
typedef struct {
    const ohqc1_pk_t *shared_pk;
    const ohqc1_sk_t *shared_sk;
    uint32_t tid;
    int failed;
} thread_ctx_t;

static void *worker_thread_fn(void *arg) {
    thread_ctx_t *ctx = (thread_ctx_t *)arg;
    uint8_t coins[OHQC1_COINS_SIZE];
    uint8_t ct[OHQC1_CIPHERTEXT_SIZE];
    uint8_t ss1[32], ss2[32];
    size_t iter, k;

    for (iter = 0U; iter < 8U; iter++) {
        for (k = 0U; k < sizeof(coins); k++) {
            coins[k] = (uint8_t)(((size_t)ctx->tid * 37U) ^ (iter * 13U) ^ (k * 7U));
        }
        if (ohqc1_encaps_pk_derand(ct, ss1, ctx->shared_pk, coins) != 0) {
            ctx->failed = 1;
            return NULL;
        }
        if (ohqc1_decaps(ss2, ct, ctx->shared_sk) != 0 || memcmp(ss1, ss2, 32U) != 0) {
            ctx->failed = 1;
            return NULL;
        }
        ct[0] ^= 0x01U;
        if (ohqc1_decaps(ss2, ct, ctx->shared_sk) != 0 || memcmp(ss1, ss2, 32U) == 0) {
            ctx->failed = 1;
            return NULL;
        }
    }
    return NULL;
}

static void test_multithreaded_concurrency(void) {
    static ohqc1_pk_t shared_pk;
    static ohqc1_sk_t shared_sk;
    uint8_t seed[32];
    pthread_t th[4];
    thread_ctx_t ctx[4];
    pthread_attr_t attr;
    size_t i;

    for (i = 0U; i < 32U; i++) {
        seed[i] = (uint8_t)(0x42U + i);
    }
    check_true("mt sk_expand", ohqc1_sk_expand(&shared_sk, seed) == 0);
    check_true("mt pk_parse", ohqc1_pk_parse(&shared_pk, shared_sk.pk_bytes) == 0);

    (void)pthread_attr_init(&attr);
    (void)pthread_attr_setstacksize(&attr, (size_t)1024U * 1024U);

    for (i = 0U; i < 4U; i++) {
        ctx[i].shared_pk = &shared_pk;
        ctx[i].shared_sk = &shared_sk;
        ctx[i].tid = (uint32_t)i;
        ctx[i].failed = 0;
        check_true("pthread_create", pthread_create(&th[i], &attr, worker_thread_fn, &ctx[i]) == 0);
    }
    for (i = 0U; i < 4U; i++) {
        (void)pthread_join(th[i], NULL);
        check_true("mt worker ok", ctx[i].failed == 0);
    }
    (void)pthread_attr_destroy(&attr);
    ohqc1_sk_zeroize(&shared_sk);
}
#endif

/* =========================================================================
 * 5. Cross-KAT Dumper (--dump-kat [tier])
 * ========================================================================= */

static void print_hex_kv(const char *label, const uint8_t *buf, size_t len) {
    static const char hex_chars[16] = {
        '0', '1', '2', '3', '4', '5', '6', '7',
        '8', '9', 'a', 'b', 'c', 'd', 'e', 'f'
    };
    size_t i;
    printf("%s=", label);
    for (i = 0U; i < len; i++) {
        uint32_t b = (uint32_t)buf[i];
        (void)putchar(hex_chars[(b >> 4U) & 0x0FU]);
        (void)putchar(hex_chars[b & 0x0FU]);
    }
    (void)putchar('\n');
}

static int dump_kat_for_tier(const char *tier_arg) {
    static uint8_t pk[OHQC5_PUBLIC_KEY_SIZE];
    static uint8_t ct[OHQC5_CIPHERTEXT_SIZE];
    uint8_t dk[32], coins[48], ss[32], sha[32];
    uint64_t st[8];
    uint8_t st_le[64];
    uint8_t dseed[32], dctx[16], dout[64];
    size_t i, v_idx;

    if (tier_arg != NULL && tier_arg[0] != '\0') {
        if (ohqc_set_tier(tier_arg) != 0) {
            return 2;
        }
    }

    for (i = 0U; i < 8U; i++) {
        st[i] = 0x0123456789ABCDEFULL ^ ((uint64_t)i * 0x9E3779B97F4A7C15ULL);
    }
    ohqc_origami_permute512(st);
    for (i = 0U; i < 8U; i++) {
        ohqc_store_le64(&st_le[i * 8U], st[i]);
    }
    print_hex_kv("OrigamiPermute512", st_le, 64U);

    for (i = 0U; i < 32U; i++) {
        dseed[i] = (uint8_t)i;
    }
    for (i = 0U; i < 16U; i++) {
        dctx[i] = (uint8_t)(100U + i);
    }
    (void)ohqc_origami_derive(dout, 64U, "OHQC-KAT-DOM", dseed, 32U, dctx, 16U);
    print_hex_kv("OrigamiDerive64", dout, 64U);

    for (v_idx = 0U; v_idx < 6U; v_idx++) {
        const kem_kat_vec_t *v = &g_kem_kats[v_idx];
        char key[64];
        size_t pk_len = (v->level == 1) ? OHQC1_PUBLIC_KEY_SIZE :
                        ((v->level == 3) ? OHQC3_PUBLIC_KEY_SIZE : OHQC5_PUBLIC_KEY_SIZE);
        size_t ct_len = (v->level == 1) ? OHQC1_CIPHERTEXT_SIZE :
                        ((v->level == 3) ? OHQC3_CIPHERTEXT_SIZE : OHQC5_CIPHERTEXT_SIZE);
        size_t c_len  = (v->level == 1) ? OHQC1_COINS_SIZE :
                        ((v->level == 3) ? OHQC3_COINS_SIZE : OHQC5_COINS_SIZE);

        decode_hex(dk, v->dk_seed_hex, 32U);
        decode_hex(coins, v->coins_hex, c_len);

        if (v->level == 1) {
            (void)ohqc1_keygen_derand(pk, dk, dk);
            (void)ohqc1_encaps_derand(ct, ss, pk, coins);
        } else if (v->level == 3) {
            (void)ohqc3_keygen_derand(pk, dk, dk);
            (void)ohqc3_encaps_derand(ct, ss, pk, coins);
        } else {
            (void)ohqc5_keygen_derand(pk, dk, dk);
            (void)ohqc5_encaps_derand(ct, ss, pk, coins);
        }

        test_sha256(sha, pk, pk_len);
        (void)snprintf(key, sizeof(key), "OHQC%d_%d_PK_SHA256", v->level, v->index);
        print_hex_kv(key, sha, 32U);

        test_sha256(sha, ct, ct_len);
        (void)snprintf(key, sizeof(key), "OHQC%d_%d_CT_SHA256", v->level, v->index);
        print_hex_kv(key, sha, 32U);

        (void)snprintf(key, sizeof(key), "OHQC%d_%d_SS", v->level, v->index);
        print_hex_kv(key, ss, 32U);
    }

    printf("_meta_tier=%s\n", ohqc_tier());
    printf("_meta_tier_code=%d\n", (int)ohqc_tier_code());
    return 0;
}

/* =========================================================================
 * 6. Benchmark Suite (--bench [--tier=<name>])
 * ========================================================================= */

static double bench_now_ns(void) {
#if defined(_WIN32)
    LARGE_INTEGER freq, cnt;
    (void)QueryPerformanceFrequency(&freq);
    (void)QueryPerformanceCounter(&cnt);
    return ((double)cnt.QuadPart * 1e9) / (double)freq.QuadPart;
#else
    struct timespec ts;
    (void)clock_gettime(CLOCK_MONOTONIC, &ts);
    return (double)ts.tv_sec * 1e9 + (double)ts.tv_nsec;
#endif
}

#if defined(__x86_64__) || defined(_M_X64)
#define OHQC_HAS_RDTSC 1
static uint64_t bench_cycles(void) {
#if defined(_MSC_VER)
    _mm_lfence();
    return __rdtsc();
#else
    uint32_t lo, hi;
    __asm__ __volatile__("lfence\n\trdtsc" : "=a"(lo), "=d"(hi) : : "memory");
    return ((uint64_t)hi << 32U) | (uint64_t)lo;
#endif
}
#else
#define OHQC_HAS_RDTSC 0
static uint64_t bench_cycles(void) {
    return 0ULL;
}
#endif

#define OHQC_BENCH_OP(label, min_iters, call_expr) \
    do { \
        size_t iters_ = (min_iters); \
        double ns_elapsed_ = 0.0; \
        uint64_t cyc_elapsed_ = 0ULL; \
        for (;;) { \
            size_t i_; \
            double t0_ = bench_now_ns(); \
            uint64_t c0_ = bench_cycles(); \
            for (i_ = 0U; i_ < iters_; i_++) { \
                call_expr; \
            } \
            cyc_elapsed_ = bench_cycles() - c0_; \
            ns_elapsed_ = bench_now_ns() - t0_; \
            if (ns_elapsed_ >= 1.5e8 || iters_ >= (1U << 24U)) { \
                break; \
            } \
            if (ns_elapsed_ < 1.5e7) { \
                iters_ *= 8U; \
            } else { \
                iters_ *= 2U; \
            } \
        } \
        if (ns_elapsed_ > 0.0) { \
            double ns_op_ = ns_elapsed_ / (double)iters_; \
            double ops_s_ = 1e9 / ns_op_; \
            if (OHQC_HAS_RDTSC) { \
                double cyc_op_ = (double)cyc_elapsed_ / (double)iters_; \
                printf("  %-24s : %10.2f ns/op | %10.1f cycles/op | %9.1f ops/s\n", \
                       (label), ns_op_, cyc_op_, ops_s_); \
            } else { \
                double est_cyc_ = ns_op_ * 3.0; \
                printf("  %-24s : %10.2f ns/op | %10.1f cycles/op (3.0GHz) | %9.1f ops/s\n", \
                       (label), ns_op_, est_cyc_, ops_s_); \
            } \
        } \
    } while (0)

static void run_benchmarks(void) {
    static uint8_t pk1[OHQC1_PUBLIC_KEY_SIZE], ct1[OHQC1_CIPHERTEXT_SIZE];
    static uint8_t pk3[OHQC3_PUBLIC_KEY_SIZE], ct3[OHQC3_CIPHERTEXT_SIZE];
    static uint8_t pk5[OHQC5_PUBLIC_KEY_SIZE], ct5[OHQC5_CIPHERTEXT_SIZE];
    static ohqc1_pk_t epk1;
    static ohqc1_sk_t esk1;
    static ohqc3_pk_t epk3;
    static ohqc3_sk_t esk3;
    static ohqc5_pk_t epk5;
    static ohqc5_sk_t esk5;
    static uint64_t poly_a[OHQC5_WORDS], poly_b[OHQC5_WORDS], poly_c[OHQC5_WORDS];
    static uint8_t rx_buf[OHQC5_N1], msg_buf[OHQC5_K];
    uint16_t margins_buf[OHQC5_N1];

    uint64_t st[8] = {1ULL, 2ULL, 3ULL, 4ULL, 5ULL, 6ULL, 7ULL, 8ULL};
    uint8_t seed[32] = {0x11U};
    uint8_t dk[32] = {0U};
    uint8_t coins[48] = {0x22U};
    uint8_t ss[32] = {0U};
    size_t i;

    for (i = 0U; i < OHQC5_WORDS; i++) {
        poly_a[i] = 0x9E3779B97F4A7C15ULL * (uint64_t)(i + 1U);
        poly_b[i] = 0xD1B54A32D192ED03ULL * (uint64_t)(i + 3U);
    }
    poly_a[OHQC1_WORDS - 1U] &= OHQC1_TOP_MASK;
    poly_b[OHQC1_WORDS - 1U] &= OHQC1_TOP_MASK;

    (void)ohqc1_keygen_derand(pk1, dk, seed);
    (void)ohqc1_pk_parse(&epk1, pk1);
    (void)ohqc1_sk_expand(&esk1, seed);
    (void)ohqc1_encaps_pk_derand(ct1, ss, &epk1, coins);

    (void)ohqc3_keygen_derand(pk3, dk, seed);
    (void)ohqc3_pk_parse(&epk3, pk3);
    (void)ohqc3_sk_expand(&esk3, seed);
    (void)ohqc3_encaps_pk_derand(ct3, ss, &epk3, coins);

    (void)ohqc5_keygen_derand(pk5, dk, seed);
    (void)ohqc5_pk_parse(&epk5, pk5);
    (void)ohqc5_sk_expand(&esk5, seed);
    (void)ohqc5_encaps_pk_derand(ct5, ss, &epk5, coins);

    ohqc_dispatch_rs_encode(rx_buf, coins, OHQC1_N1, OHQC1_K, OHQC1_DELTA, ohqc_rs_gen15);

    printf("Benchmarking OHQC v%s [active tier: %s]\n", ohqc_version(), ohqc_tier());

    OHQC_BENCH_OP("OrigamiPermute512", 16384U, ohqc_origami_permute512(st));
    OHQC_BENCH_OP("PolyMulMod_OHQC1", 512U,
                  ohqc_dispatch_poly_mul_mod(poly_c, poly_a, poly_b, OHQC1_WORDS, OHQC1_N));
    OHQC_BENCH_OP("PolyMulMod_OHQC3", 256U,
                  ohqc_dispatch_poly_mul_mod(poly_c, poly_a, poly_b, OHQC3_WORDS, OHQC3_N));
    OHQC_BENCH_OP("PolyMulMod_OHQC5", 128U,
                  ohqc_dispatch_poly_mul_mod(poly_c, poly_a, poly_b, OHQC5_WORDS, OHQC5_N));
    OHQC_BENCH_OP("FHT128Decode_OHQC1", 2048U,
                  ohqc_dispatch_fht128_decode(rx_buf, margins_buf, poly_a, OHQC1_N1, OHQC1_M_DUP));
    OHQC_BENCH_OP("GMDRSDecodeCT_OHQC1", 512U,
                  g_bench_sink ^= (uint8_t)ohqc_dispatch_gmd_rs_decode_ct(
                      msg_buf, rx_buf, margins_buf, poly_a,
                      OHQC1_N1, OHQC1_K, OHQC1_DELTA, OHQC1_M_DUP, ohqc_rs_gen15));
    OHQC_BENCH_OP("RSDecodeCT_OHQC1", 2048U,
                  g_bench_sink ^= (uint8_t)ohqc_dispatch_rs_decode_ct(msg_buf, rx_buf, OHQC1_N1, OHQC1_K, OHQC1_DELTA));

    OHQC_BENCH_OP("OHQC-1_KeyGen", 32U, (void)ohqc1_keygen_derand(pk1, dk, seed));
    OHQC_BENCH_OP("OHQC-1_Encaps", 32U, (void)ohqc1_encaps_derand(ct1, ss, pk1, coins));
    OHQC_BENCH_OP("OHQC-1_EncapsPK", 32U, (void)ohqc1_encaps_pk_derand(ct1, ss, &epk1, coins));
    OHQC_BENCH_OP("OHQC-1_Decaps", 32U, (void)ohqc1_decaps(ss, ct1, &esk1));
    OHQC_BENCH_OP("OHQC-1_DecapsSeed", 16U, (void)ohqc1_decaps_seed(ss, ct1, seed));

    OHQC_BENCH_OP("OHQC-3_KeyGen", 16U, (void)ohqc3_keygen_derand(pk3, dk, seed));
    OHQC_BENCH_OP("OHQC-3_Encaps", 16U, (void)ohqc3_encaps_derand(ct3, ss, pk3, coins));
    OHQC_BENCH_OP("OHQC-3_EncapsPK", 16U, (void)ohqc3_encaps_pk_derand(ct3, ss, &epk3, coins));
    OHQC_BENCH_OP("OHQC-3_Decaps", 16U, (void)ohqc3_decaps(ss, ct3, &esk3));
    OHQC_BENCH_OP("OHQC-3_DecapsSeed", 8U, (void)ohqc3_decaps_seed(ss, ct3, seed));

    OHQC_BENCH_OP("OHQC-5_KeyGen", 8U, (void)ohqc5_keygen_derand(pk5, dk, seed));
    OHQC_BENCH_OP("OHQC-5_Encaps", 8U, (void)ohqc5_encaps_derand(ct5, ss, pk5, coins));
    OHQC_BENCH_OP("OHQC-5_EncapsPK", 8U, (void)ohqc5_encaps_pk_derand(ct5, ss, &epk5, coins));
    OHQC_BENCH_OP("OHQC-5_Decaps", 8U, (void)ohqc5_decaps(ss, ct5, &esk5));
    OHQC_BENCH_OP("OHQC-5_DecapsSeed", 4U, (void)ohqc5_decaps_seed(ss, ct5, seed));

    g_bench_sink ^= (uint8_t)(st[0] ^ poly_c[0] ^ ss[0]);
    ohqc1_sk_zeroize(&esk1);
    ohqc3_sk_zeroize(&esk3);
    ohqc5_sk_zeroize(&esk5);
}

/* =========================================================================
 * 7. Main Entry Point
 * ========================================================================= */

int main(int argc, char **argv) {
    static const ohqc_tier_t all_tiers[5] = {
        OHQC_TIER_PUREC,
        OHQC_TIER_PCLMUL,
        OHQC_TIER_AVX2,
        OHQC_TIER_AVX512,
        OHQC_TIER_ARM64
    };
    const char *avail[8];
    size_t num_avail, t;
    int i;

    (void)setvbuf(stdout, NULL, _IONBF, 0);

    if (argc >= 2 && strcmp(argv[1], "--dump-kat") == 0) {
        const char *tier_arg = (argc >= 3 && strncmp(argv[2], "--", 2) != 0) ? argv[2] : NULL;
        return dump_kat_for_tier(tier_arg);
    }

    if (argc >= 2 && strcmp(argv[1], "--bench") == 0) {
        for (i = 2; i < argc; i++) {
            const char *tname = argv[i];
            if (strncmp(tname, "--tier=", 7) == 0) {
                tname += 7;
            }
            if (strncmp(tname, "--", 2) != 0) {
                if (ohqc_set_tier(tname) != 0) {
                    (void)fprintf(stderr, "Unsupported tier: %s\n", tname);
                    return 2;
                }
            }
        }
        run_benchmarks();
        return 0;
    }

    if (argc >= 2 && strncmp(argv[1], "--tier=", 7) == 0) {
        if (ohqc_set_tier(argv[1] + 7) != 0) {
            return 2;
        }
        run_benchmarks();
        return 0;
    }

    /* 1. Version & Tier Introspection Checks */
    check_true("ohqc_version == 0.2.1", strcmp(ohqc_version(), "0.2.1") == 0);
    check_true("OHQC_VERSION == 0.2.1", strcmp(OHQC_VERSION, "0.2.1") == 0);
    check_true("OHQC_VERSION_MAJOR == 0", OHQC_VERSION_MAJOR == 0);
    check_true("OHQC_VERSION_MINOR == 2", OHQC_VERSION_MINOR == 2);
    check_true("OHQC_VERSION_PATCH == 1", OHQC_VERSION_PATCH == 1);

    num_avail = ohqc_available_tiers(avail, 8U);
    check_true("ohqc_available_tiers >= 1", num_avail >= 1U && ohqc_available_tiers(NULL, 0U) == num_avail);

    for (i = 0; i <= 5; i++) {
        ohqc_tier_t tc = (ohqc_tier_t)i;
        int rc = ohqc_set_tier_code(tc);
        if (ohqc_tier_supported(tc)) {
            check_true("ohqc_set_tier_code supported", rc == 0);
        } else {
            check_true("ohqc_set_tier_code unsupported", rc == -1);
        }
    }
    check_true("ohqc_set_tier_code(-1)", ohqc_set_tier_code((ohqc_tier_t)-1) == -1);
    check_true("ohqc_set_tier_code(99)", ohqc_set_tier_code((ohqc_tier_t)99) == -1);
    check_true("ohqc_set_tier(purec)", ohqc_set_tier("purec") == 0 && strcmp(ohqc_tier(), "purec") == 0);
    check_true("ohqc_set_tier(purego)", ohqc_set_tier("purego") == 0 && strcmp(ohqc_tier(), "purec") == 0);
    check_true("ohqc_set_tier(SCALAR)", ohqc_set_tier("  SCALAR ") == 0 && strcmp(ohqc_tier(), "purec") == 0);
    check_true("ohqc_use_hardware_acceleration(purec) == false", !ohqc_use_hardware_acceleration());
    check_true("ohqc_set_tier(invalid)", ohqc_set_tier("nonexistent") == -1);
    check_true("ohqc_set_tier(too_long)",
               ohqc_set_tier("0123456789012345678901234567890123456789") == -1);
    (void)ohqc_set_tier("arm64");
    check_true("ohqc_set_tier(NULL)", ohqc_set_tier(NULL) == -1);
    check_true("ohqc_set_tier(whitespace)", ohqc_set_tier("  \t\n ") == -1);

#if !defined(_WIN32)
    (void)setenv("OHQC_FORCE_TIER", "purec", 1);
    check_true("env OHQC_FORCE_TIER=purec",
               ohqc_set_tier("auto") == 0 && ohqc_tier_code() == OHQC_TIER_PUREC);
    (void)setenv("OHQC_FORCE_TIER", "invalid_tier_xyz", 1);
    check_true("env OHQC_FORCE_TIER=invalid fallback", ohqc_set_tier("auto") == 0);
    (void)unsetenv("OHQC_FORCE_TIER");

    (void)setenv("OHQC_TIER", "purec", 1);
    check_true("env OHQC_TIER=purec",
               ohqc_set_tier("auto") == 0 && ohqc_tier_code() == OHQC_TIER_PUREC);
    (void)unsetenv("OHQC_TIER");
#endif

    (void)ohqc_set_tier("auto");
    printf("OHQC v%s | Active hardware tier: %s (hw_accel=%d)\n",
           ohqc_version(), ohqc_tier(), ohqc_use_hardware_acceleration() ? 1 : 0);

    /* 2. Full KAT + Codec + Wrapper Suite Across Every Available Tier */
    for (t = 0U; t < sizeof(all_tiers) / sizeof(all_tiers[0]); t++) {
        ohqc_tier_t tier = all_tiers[t];
        if (!ohqc_tier_supported(tier)) {
            continue;
        }
        check_true("set tier", ohqc_set_tier_code(tier) == 0);
        printf("Testing tier: %-8s ... ", ohqc_tier());
        (void)fflush(stdout);
        check_true("ohqc_selftest", ohqc_selftest() == 0);
        test_primitives_and_codecs();
        test_kem_kats_and_wrappers();
        test_api_guards_and_internal_edges();
        test_scatter_support_butterfly_adversarial();
        printf("OK\n");
    }

    /* 3. Pairwise Cross-Tier Matrix, Soft-Margin GMD-RS Tests & Multi-Threaded Concurrency */
    test_pairwise_tier_matrix();
    test_fht128_syndrome_tiebreak_coset_equivariance();
    printf("FHT-128 syndrome tie-break coset equivariance & cross-tier parity ... OK\n");
    test_gmd_rs_beyond_hard_radius();
    printf("Soft-Margin GMD-RS beyond-hard-radius rescue ... OK\n");
    test_gmd_rs_pure_erasure_and_miscorrection();
    printf("Soft-Margin GMD-RS s=two_d pure-erasure & miscorrection immunity ... OK\n");
    test_gmd_rs_coset_equivariance();
    printf("Soft-Margin GMD-RS coset equivariance & cross-tier differential parity ... OK\n");

#if OHQC_HAS_PTHREAD_TEST
    (void)ohqc_set_tier_code(OHQC_TIER_AUTO);
    test_multithreaded_concurrency();
    printf("Multi-threaded pthread concurrency ... OK\n");
#endif

    (void)ohqc_set_tier_code(OHQC_TIER_AUTO);
    if (g_failures != 0) {
        (void)fprintf(stderr, "FAILED: %d check(s) failed.\n", g_failures);
        return 1;
    }
    printf("ALL TESTS PASSED.\n");
    return 0;
}
