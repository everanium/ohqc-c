/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#ifndef SUPERCOP_CRYPTO_KEM_OHQC5_API_H
#define SUPERCOP_CRYPTO_KEM_OHQC5_API_H

#define CRYPTO_SECRETKEYBYTES  32
#define CRYPTO_PUBLICKEYBYTES  7237
#define CRYPTO_CIPHERTEXTBYTES 14421
#define CRYPTO_BYTES           32
#define CRYPTO_VERSION         "0.1.0"

int crypto_kem_keypair(
    unsigned char *pk,
    unsigned char *sk);

int crypto_kem_enc(
    unsigned char *c,
    unsigned char *k,
    const unsigned char *pk);

int crypto_kem_dec(
    unsigned char *k,
    const unsigned char *c,
    const unsigned char *sk);

#endif /* SUPERCOP_CRYPTO_KEM_OHQC5_API_H */
