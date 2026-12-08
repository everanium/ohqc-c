/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#include <stddef.h>
#include "api.h"
#include "../../../../ohqc.h"

#if defined(SUPERCOP_HAS_RANDOMBYTES)
extern void randombytes(unsigned char *x, unsigned long long xlen);
#endif

int crypto_kem_keypair(unsigned char *pk, unsigned char *sk) {
#if defined(SUPERCOP_HAS_RANDOMBYTES)
    unsigned char seed[OHQC1_SECRET_KEY_SEED_SIZE];
    int rc;
    randombytes(seed, (unsigned long long)sizeof(seed));
    rc = ohqc1_keygen_derand(pk, sk, seed);
    ohqc_zeroize(seed, sizeof(seed));
    return rc;
#else
    return ohqc1_keygen(pk, sk);
#endif
}

int crypto_kem_enc(
    unsigned char *c,
    unsigned char *k,
    const unsigned char *pk) {
#if defined(SUPERCOP_HAS_RANDOMBYTES)
    unsigned char coins[OHQC1_COINS_SIZE];
    int rc;
    randombytes(coins, (unsigned long long)sizeof(coins));
    rc = ohqc1_encaps_derand(c, k, pk, coins);
    ohqc_zeroize(coins, sizeof(coins));
    return rc;
#else
    return ohqc1_encaps(c, k, pk);
#endif
}

int crypto_kem_dec(
    unsigned char *k,
    const unsigned char *c,
    const unsigned char *sk) {
    return ohqc1_decaps_seed(k, c, sk);
}
