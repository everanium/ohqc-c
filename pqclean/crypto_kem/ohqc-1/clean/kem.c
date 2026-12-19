/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#include <stddef.h>
#include <stdint.h>
#include "api.h"
#include "../../../../ohqc.h"

#if defined(PQCLEAN_HAS_RANDOMBYTES)
extern int randombytes(uint8_t *output, size_t n);
#endif

int PQCLEAN_OHQC1_CLEAN_crypto_kem_keypair_derand(
    uint8_t *pk, uint8_t *sk, const uint8_t *coins) {
    return ohqc1_keygen_derand(pk, sk, coins);
}

int PQCLEAN_OHQC1_CLEAN_crypto_kem_keypair(uint8_t *pk, uint8_t *sk) {
#if defined(PQCLEAN_HAS_RANDOMBYTES)
    uint8_t seed[OHQC1_SECRET_KEY_SEED_SIZE];
    int rc;
    if (randombytes(seed, sizeof(seed)) != 0) {
        ohqc_zeroize(seed, sizeof(seed));
        return -1;
    }
    rc = ohqc1_keygen_derand(pk, sk, seed);
    ohqc_zeroize(seed, sizeof(seed));
    return rc;
#else
    return ohqc1_keygen(pk, sk);
#endif
}

int PQCLEAN_OHQC1_CLEAN_crypto_kem_enc_derand(
    uint8_t *ct, uint8_t *ss, const uint8_t *pk, const uint8_t *coins) {
    return ohqc1_encaps_derand(ct, ss, pk, coins);
}

int PQCLEAN_OHQC1_CLEAN_crypto_kem_enc(
    uint8_t *ct, uint8_t *ss, const uint8_t *pk) {
#if defined(PQCLEAN_HAS_RANDOMBYTES)
    uint8_t coins[OHQC1_COINS_SIZE];
    int rc;
    if (randombytes(coins, sizeof(coins)) != 0) {
        ohqc_zeroize(coins, sizeof(coins));
        return -1;
    }
    rc = ohqc1_encaps_derand(ct, ss, pk, coins);
    ohqc_zeroize(coins, sizeof(coins));
    return rc;
#else
    return ohqc1_encaps(ct, ss, pk);
#endif
}

int PQCLEAN_OHQC1_CLEAN_crypto_kem_dec(
    uint8_t *ss, const uint8_t *ct, const uint8_t *sk) {
    return ohqc1_decaps_seed(ss, ct, sk);
}
