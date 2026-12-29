/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 *
 * OHQC (Origami-Hardened Hamming Quasi-Cyclic Post-Quantum KEM: OHQC-1,
 * OHQC-3, OHQC-5) C99 public interface: elevated max-key / quantum-balanced
 * Hamming weights (73/76, 109/116, 141/152) at zero wire-byte overhead vs
 * FIPS 207 HQC, constant-time coset-equivariant Soft-Margin GMD-RS decoding,
 * 320-bit division-free Robert Floyd fixed-weight sampling, Origami-512
 * dual-stream symmetric schedule, wide-block OrigamiAONT pre-conditioning,
 * and dual blinded Fujisaki-Okamoto ciphertext verification.
 */

#ifndef OHQC_H
#define OHQC_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#if defined(__clang__) && !defined(__cplusplus) && (!defined(__STDC_VERSION__) || __STDC_VERSION__ < 199901L)
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wc99-extensions"
#endif

#if !defined(OHQC_API)
#if defined(_WIN32) || defined(__CYGWIN__)
#if defined(OHQC_SHARED_EXPORTS)
#define OHQC_API __declspec(dllexport)
#else
#define OHQC_API
#endif
#elif (defined(__GNUC__) && __GNUC__ >= 4) || defined(__clang__)
#define OHQC_API __attribute__((visibility("default")))
#else
#define OHQC_API
#endif
#endif

/* =========================================================================
 * 1. Version & Size Constants
 * ========================================================================= */

#define OHQC_VERSION                    "0.2.1"
#define OHQC_VERSION_STRING             "0.2.1"
#define OHQC_VERSION_MAJOR              0
#define OHQC_VERSION_MINOR              2
#define OHQC_VERSION_PATCH              1

/* Common seed, digest, salt, and shared-secret sizes (bytes) */
#define OHQC_SECRET_KEY_SEED_SIZE       32
#define OHQC_DK_SEED_SIZE               32
#define OHQC_SHARED_SECRET_SIZE         32
#define OHQC_SS_SIZE                    32
#define OHQC_SALT_SIZE                  16
#define OHQC_PK_DIGEST_SIZE             32
#define OHQC_BLIND_SEED_SIZE            32

/* OHQC-1 (NIST Security Category 1: n = 17669, omega = 73, omega_r = omega_e = 76, Certified Model-2 GMD-RS DFR <= 2^-138.52) */
#define OHQC1_N                         17669
#define OHQC1_WORDS                     277
#define OHQC1_TOP_BITS                  5
#define OHQC1_TOP_MASK                  0x1FULL
#define OHQC1_U_BYTES                   2209
#define OHQC1_OMEGA                     73
#define OHQC1_OMEGA_R                   76
#define OHQC1_OMEGA_E                   76
#define OHQC1_N1                        46
#define OHQC1_K                         16
#define OHQC1_DELTA                     15
#define OHQC1_M_DUP                     3
#define OHQC1_N2                        384
#define OHQC1_V_WORDS                   276
#define OHQC1_V_BYTES                   2208
#define OHQC1_PUBLIC_KEY_SIZE           2241
#define OHQC1_PK_SIZE                   2241
#define OHQC1_CIPHERTEXT_SIZE           4433
#define OHQC1_CT_SIZE                   4433
#define OHQC1_SECRET_KEY_SEED_SIZE      32
#define OHQC1_DK_SEED_SIZE              32
#define OHQC1_SHARED_SECRET_SIZE        32
#define OHQC1_SS_SIZE                   32
#define OHQC1_SALT_SIZE                 16
#define OHQC1_COINS_SIZE                32
#define OHQC1_ENCAPS_COINS_SIZE         32

/* OHQC-3 (NIST Security Category 3: n = 35851, omega = 109, omega_r = omega_e = 116, Certified Model-2 GMD-RS DFR <= 2^-204.57) */
#define OHQC3_N                         35851
#define OHQC3_WORDS                     561
#define OHQC3_TOP_BITS                  11
#define OHQC3_TOP_MASK                  0x7FFULL
#define OHQC3_U_BYTES                   4482
#define OHQC3_OMEGA                     109
#define OHQC3_OMEGA_R                   116
#define OHQC3_OMEGA_E                   116
#define OHQC3_N1                        56
#define OHQC3_K                         24
#define OHQC3_DELTA                     16
#define OHQC3_M_DUP                     5
#define OHQC3_N2                        640
#define OHQC3_V_WORDS                   560
#define OHQC3_V_BYTES                   4480
#define OHQC3_PUBLIC_KEY_SIZE           4514
#define OHQC3_PK_SIZE                   4514
#define OHQC3_CIPHERTEXT_SIZE           8978
#define OHQC3_CT_SIZE                   8978
#define OHQC3_SECRET_KEY_SEED_SIZE      32
#define OHQC3_DK_SEED_SIZE              32
#define OHQC3_SHARED_SECRET_SIZE        32
#define OHQC3_SS_SIZE                   32
#define OHQC3_SALT_SIZE                 16
#define OHQC3_COINS_SIZE                40
#define OHQC3_ENCAPS_COINS_SIZE         40

/* OHQC-5 (NIST Security Category 5: n = 57637, omega = 141, omega_r = omega_e = 152, Certified Model-2 GMD-RS DFR <= 2^-263.31) */
#define OHQC5_N                         57637
#define OHQC5_WORDS                     901
#define OHQC5_TOP_BITS                  37
#define OHQC5_TOP_MASK                  0x1FFFFFFFFFULL
#define OHQC5_U_BYTES                   7205
#define OHQC5_OMEGA                     141
#define OHQC5_OMEGA_R                   152
#define OHQC5_OMEGA_E                   152
#define OHQC5_N1                        90
#define OHQC5_K                         32
#define OHQC5_DELTA                     29
#define OHQC5_M_DUP                     5
#define OHQC5_N2                        640
#define OHQC5_V_WORDS                   900
#define OHQC5_V_BYTES                   7200
#define OHQC5_PUBLIC_KEY_SIZE           7237
#define OHQC5_PK_SIZE                   7237
#define OHQC5_CIPHERTEXT_SIZE           14421
#define OHQC5_CT_SIZE                   14421
#define OHQC5_SECRET_KEY_SEED_SIZE      32
#define OHQC5_DK_SEED_SIZE              32
#define OHQC5_SHARED_SECRET_SIZE        32
#define OHQC5_SS_SIZE                   32
#define OHQC5_SALT_SIZE                 16
#define OHQC5_COINS_SIZE                48
#define OHQC5_ENCAPS_COINS_SIZE         48

/* =========================================================================
 * 2. CPU Dispatch, Tier Control, SelfTest, CSPRNG & Zeroize
 * ========================================================================= */

typedef enum {
    OHQC_TIER_AUTO   = 0,
    OHQC_TIER_PUREC  = 1,
    OHQC_TIER_PCLMUL = 2,
    OHQC_TIER_AVX2   = 3,
    OHQC_TIER_AVX512 = 4,
    OHQC_TIER_ARM64  = 5
} ohqc_tier_t;

/* Returns the library semantic version string ("0.2.1"). */
OHQC_API const char *ohqc_version(void);

/* Returns the name of the active dispatch tier ("avx512", "avx2", "pclmul",
 * "arm64", or "purec"). */
OHQC_API const char *ohqc_tier(void);

/* Returns the active dispatch tier enum value. */
OHQC_API ohqc_tier_t ohqc_tier_code(void);

/* Populates out[0..count-1] with the names of all tiers supported on the
 * current CPU (up to max_out entries) and returns the total number of
 * supported tiers. Safe to call with out == NULL to query the count. */
OHQC_API size_t ohqc_available_tiers(const char **out, size_t max_out);

/* Overrides the active dispatch tier by name ("auto", "purec", "purego",
 * "scalar", "gpr", "pclmul", "sse41", "avx2", "vex", "vpclmulavx2",
 * "avx512", "arm64", "neon", "pmull", "sve", "sve2").
 * Returns 0 on success, -1 if unsupported or invalid. */
OHQC_API int ohqc_set_tier(const char *name);

/* Overrides the active dispatch tier by enum code.
 * Returns 0 on success, -1 if unsupported or invalid. */
OHQC_API int ohqc_set_tier_code(ohqc_tier_t id);

/* Returns true if the specified tier is supported on the current CPU. */
OHQC_API bool ohqc_tier_supported(ohqc_tier_t tier);

/* Returns true if hardware acceleration is available and currently active
 * (ohqc_tier_code() != OHQC_TIER_PUREC). */
OHQC_API bool ohqc_use_hardware_acceleration(void);

/* Runs deterministic Known-Answer Tests (KATs) across Origami primitives and
 * OHQC-1/3/5 on the active dispatch tier and zeroizes all temporary buffers
 * before returning. Returns 0 on success, -1 on failure. */
OHQC_API int ohqc_selftest(void);

/* Scrubs len bytes at ptr with zeros in a manner resistant to dead-store
 * elimination (DSE). Safe to call with ptr == NULL or len == 0. */
OHQC_API void ohqc_zeroize(void *ptr, size_t len);

/* Fills buf[0..len-1] with cryptographically secure random bytes from the OS
 * CSPRNG (getrandom / /dev/urandom, BCryptGenRandom, arc4random_buf).
 * Returns 0 on success, -1 on failure. */
OHQC_API int ohqc_randombytes(uint8_t *buf, size_t len);

/* =========================================================================
 * 3. Pre-Expanded Public & Secret Key Structures
 * ========================================================================= */

typedef struct {
    uint64_t h[OHQC1_WORDS];
    uint64_t s[OHQC1_WORDS];
    uint8_t pk_bytes[OHQC1_PUBLIC_KEY_SIZE];
    uint8_t pk_digest[OHQC_PK_DIGEST_SIZE];
} ohqc1_pk_t;

typedef struct {
    uint64_t h[OHQC1_WORDS];
    uint64_t s[OHQC1_WORDS];
    uint64_t x[OHQC1_WORDS];
    uint64_t y[OHQC1_WORDS];
    uint8_t pk_bytes[OHQC1_PUBLIC_KEY_SIZE];
    uint8_t pk_digest[OHQC_PK_DIGEST_SIZE];
    uint8_t z[OHQC_SHARED_SECRET_SIZE];
    uint8_t blind_seed[OHQC_BLIND_SEED_SIZE];
} ohqc1_sk_t;

typedef struct {
    uint64_t h[OHQC3_WORDS];
    uint64_t s[OHQC3_WORDS];
    uint8_t pk_bytes[OHQC3_PUBLIC_KEY_SIZE];
    uint8_t pk_digest[OHQC_PK_DIGEST_SIZE];
} ohqc3_pk_t;

typedef struct {
    uint64_t h[OHQC3_WORDS];
    uint64_t s[OHQC3_WORDS];
    uint64_t x[OHQC3_WORDS];
    uint64_t y[OHQC3_WORDS];
    uint8_t pk_bytes[OHQC3_PUBLIC_KEY_SIZE];
    uint8_t pk_digest[OHQC_PK_DIGEST_SIZE];
    uint8_t z[OHQC_SHARED_SECRET_SIZE];
    uint8_t blind_seed[OHQC_BLIND_SEED_SIZE];
} ohqc3_sk_t;

typedef struct {
    uint64_t h[OHQC5_WORDS];
    uint64_t s[OHQC5_WORDS];
    uint8_t pk_bytes[OHQC5_PUBLIC_KEY_SIZE];
    uint8_t pk_digest[OHQC_PK_DIGEST_SIZE];
} ohqc5_pk_t;

typedef struct {
    uint64_t h[OHQC5_WORDS];
    uint64_t s[OHQC5_WORDS];
    uint64_t x[OHQC5_WORDS];
    uint64_t y[OHQC5_WORDS];
    uint8_t pk_bytes[OHQC5_PUBLIC_KEY_SIZE];
    uint8_t pk_digest[OHQC_PK_DIGEST_SIZE];
    uint8_t z[OHQC_SHARED_SECRET_SIZE];
    uint8_t blind_seed[OHQC_BLIND_SEED_SIZE];
} ohqc5_sk_t;

/* =========================================================================
 * 4. OHQC-1, OHQC-3, and OHQC-5 Key-Encapsulation Mechanism APIs
 *    All int-returning KEM functions return 0 on success and -1 on error.
 * ========================================================================= */

/* OHQC-1 */
OHQC_API int ohqc1_keygen_derand(
    uint8_t pk[OHQC1_PUBLIC_KEY_SIZE],
    uint8_t dk_seed[OHQC1_SECRET_KEY_SEED_SIZE],
    const uint8_t seed[OHQC1_SECRET_KEY_SEED_SIZE]);
OHQC_API int ohqc1_keygen(
    uint8_t pk[OHQC1_PUBLIC_KEY_SIZE],
    uint8_t dk_seed[OHQC1_SECRET_KEY_SEED_SIZE]);
OHQC_API int ohqc1_encaps_derand(
    uint8_t ct[OHQC1_CIPHERTEXT_SIZE],
    uint8_t ss[OHQC1_SHARED_SECRET_SIZE],
    const uint8_t pk[OHQC1_PUBLIC_KEY_SIZE],
    const uint8_t coins[OHQC1_COINS_SIZE]);
OHQC_API int ohqc1_encaps(
    uint8_t ct[OHQC1_CIPHERTEXT_SIZE],
    uint8_t ss[OHQC1_SHARED_SECRET_SIZE],
    const uint8_t pk[OHQC1_PUBLIC_KEY_SIZE]);
OHQC_API int ohqc1_decaps_seed(
    uint8_t ss[OHQC1_SHARED_SECRET_SIZE],
    const uint8_t ct[OHQC1_CIPHERTEXT_SIZE],
    const uint8_t dk_seed[OHQC1_SECRET_KEY_SEED_SIZE]);

OHQC_API int ohqc1_pk_parse(
    ohqc1_pk_t *out_pk,
    const uint8_t pk_bytes[OHQC1_PUBLIC_KEY_SIZE]);
OHQC_API int ohqc1_sk_expand(
    ohqc1_sk_t *out_sk,
    const uint8_t dk_seed[OHQC1_SECRET_KEY_SEED_SIZE]);
OHQC_API int ohqc1_encaps_pk(
    uint8_t ct[OHQC1_CIPHERTEXT_SIZE],
    uint8_t ss[OHQC1_SHARED_SECRET_SIZE],
    const ohqc1_pk_t *pk);
OHQC_API int ohqc1_encaps_pk_derand(
    uint8_t ct[OHQC1_CIPHERTEXT_SIZE],
    uint8_t ss[OHQC1_SHARED_SECRET_SIZE],
    const ohqc1_pk_t *pk,
    const uint8_t coins[OHQC1_COINS_SIZE]);
OHQC_API int ohqc1_decaps(
    uint8_t ss[OHQC1_SHARED_SECRET_SIZE],
    const uint8_t ct[OHQC1_CIPHERTEXT_SIZE],
    const ohqc1_sk_t *sk);
OHQC_API void ohqc1_sk_zeroize(ohqc1_sk_t *sk);

/* OHQC-3 */
OHQC_API int ohqc3_keygen_derand(
    uint8_t pk[OHQC3_PUBLIC_KEY_SIZE],
    uint8_t dk_seed[OHQC3_SECRET_KEY_SEED_SIZE],
    const uint8_t seed[OHQC3_SECRET_KEY_SEED_SIZE]);
OHQC_API int ohqc3_keygen(
    uint8_t pk[OHQC3_PUBLIC_KEY_SIZE],
    uint8_t dk_seed[OHQC3_SECRET_KEY_SEED_SIZE]);
OHQC_API int ohqc3_encaps_derand(
    uint8_t ct[OHQC3_CIPHERTEXT_SIZE],
    uint8_t ss[OHQC3_SHARED_SECRET_SIZE],
    const uint8_t pk[OHQC3_PUBLIC_KEY_SIZE],
    const uint8_t coins[OHQC3_COINS_SIZE]);
OHQC_API int ohqc3_encaps(
    uint8_t ct[OHQC3_CIPHERTEXT_SIZE],
    uint8_t ss[OHQC3_SHARED_SECRET_SIZE],
    const uint8_t pk[OHQC3_PUBLIC_KEY_SIZE]);
OHQC_API int ohqc3_decaps_seed(
    uint8_t ss[OHQC3_SHARED_SECRET_SIZE],
    const uint8_t ct[OHQC3_CIPHERTEXT_SIZE],
    const uint8_t dk_seed[OHQC3_SECRET_KEY_SEED_SIZE]);

OHQC_API int ohqc3_pk_parse(
    ohqc3_pk_t *out_pk,
    const uint8_t pk_bytes[OHQC3_PUBLIC_KEY_SIZE]);
OHQC_API int ohqc3_sk_expand(
    ohqc3_sk_t *out_sk,
    const uint8_t dk_seed[OHQC3_SECRET_KEY_SEED_SIZE]);
OHQC_API int ohqc3_encaps_pk(
    uint8_t ct[OHQC3_CIPHERTEXT_SIZE],
    uint8_t ss[OHQC3_SHARED_SECRET_SIZE],
    const ohqc3_pk_t *pk);
OHQC_API int ohqc3_encaps_pk_derand(
    uint8_t ct[OHQC3_CIPHERTEXT_SIZE],
    uint8_t ss[OHQC3_SHARED_SECRET_SIZE],
    const ohqc3_pk_t *pk,
    const uint8_t coins[OHQC3_COINS_SIZE]);
OHQC_API int ohqc3_decaps(
    uint8_t ss[OHQC3_SHARED_SECRET_SIZE],
    const uint8_t ct[OHQC3_CIPHERTEXT_SIZE],
    const ohqc3_sk_t *sk);
OHQC_API void ohqc3_sk_zeroize(ohqc3_sk_t *sk);

/* OHQC-5 */
OHQC_API int ohqc5_keygen_derand(
    uint8_t pk[OHQC5_PUBLIC_KEY_SIZE],
    uint8_t dk_seed[OHQC5_SECRET_KEY_SEED_SIZE],
    const uint8_t seed[OHQC5_SECRET_KEY_SEED_SIZE]);
OHQC_API int ohqc5_keygen(
    uint8_t pk[OHQC5_PUBLIC_KEY_SIZE],
    uint8_t dk_seed[OHQC5_SECRET_KEY_SEED_SIZE]);
OHQC_API int ohqc5_encaps_derand(
    uint8_t ct[OHQC5_CIPHERTEXT_SIZE],
    uint8_t ss[OHQC5_SHARED_SECRET_SIZE],
    const uint8_t pk[OHQC5_PUBLIC_KEY_SIZE],
    const uint8_t coins[OHQC5_COINS_SIZE]);
OHQC_API int ohqc5_encaps(
    uint8_t ct[OHQC5_CIPHERTEXT_SIZE],
    uint8_t ss[OHQC5_SHARED_SECRET_SIZE],
    const uint8_t pk[OHQC5_PUBLIC_KEY_SIZE]);
OHQC_API int ohqc5_decaps_seed(
    uint8_t ss[OHQC5_SHARED_SECRET_SIZE],
    const uint8_t ct[OHQC5_CIPHERTEXT_SIZE],
    const uint8_t dk_seed[OHQC5_SECRET_KEY_SEED_SIZE]);

OHQC_API int ohqc5_pk_parse(
    ohqc5_pk_t *out_pk,
    const uint8_t pk_bytes[OHQC5_PUBLIC_KEY_SIZE]);
OHQC_API int ohqc5_sk_expand(
    ohqc5_sk_t *out_sk,
    const uint8_t dk_seed[OHQC5_SECRET_KEY_SEED_SIZE]);
OHQC_API int ohqc5_encaps_pk(
    uint8_t ct[OHQC5_CIPHERTEXT_SIZE],
    uint8_t ss[OHQC5_SHARED_SECRET_SIZE],
    const ohqc5_pk_t *pk);
OHQC_API int ohqc5_encaps_pk_derand(
    uint8_t ct[OHQC5_CIPHERTEXT_SIZE],
    uint8_t ss[OHQC5_SHARED_SECRET_SIZE],
    const ohqc5_pk_t *pk,
    const uint8_t coins[OHQC5_COINS_SIZE]);
OHQC_API int ohqc5_decaps(
    uint8_t ss[OHQC5_SHARED_SECRET_SIZE],
    const uint8_t ct[OHQC5_CIPHERTEXT_SIZE],
    const ohqc5_sk_t *sk);
OHQC_API void ohqc5_sk_zeroize(ohqc5_sk_t *sk);

/* =========================================================================
 * 5. Low-Level Origami & Finite-Field Primitives
 * ========================================================================= */

OHQC_API void ohqc_origami_permute512(uint64_t state[8]);
OHQC_API void ohqc_origami_permute512_inv(uint64_t state[8]);

OHQC_API int ohqc_origami_derive(
    uint8_t *out, size_t out_len,
    const char *domain_tag,
    const uint8_t *seed, size_t seed_len,
    const uint8_t *ctx, size_t ctx_len);

OHQC_API int ohqc_origami_aont(
    uint8_t *out,
    const uint8_t *m, size_t m_len,
    const char *param_tag,
    const uint8_t pk_digest[OHQC_PK_DIGEST_SIZE],
    const uint8_t salt[OHQC_SALT_SIZE]);

OHQC_API int ohqc_origami_aont_inv(
    uint8_t *out,
    const uint8_t *mp, size_t mp_len,
    const char *param_tag,
    const uint8_t pk_digest[OHQC_PK_DIGEST_SIZE],
    const uint8_t salt[OHQC_SALT_SIZE]);

OHQC_API uint8_t ohqc_gf256_mul(uint8_t a, uint8_t b);
OHQC_API uint8_t ohqc_gf256_inv(uint8_t a);

#if defined(__clang__) && !defined(__cplusplus) && (!defined(__STDC_VERSION__) || __STDC_VERSION__ < 199901L)
#pragma clang diagnostic pop
#endif

#ifdef __cplusplus
}
#endif

#endif /* OHQC_H */
