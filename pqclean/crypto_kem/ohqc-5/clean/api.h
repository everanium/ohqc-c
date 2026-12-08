/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#ifndef PQCLEAN_OHQC5_CLEAN_API_H
#define PQCLEAN_OHQC5_CLEAN_API_H

#include <stddef.h>
#include <stdint.h>

#define PQCLEAN_OHQC5_CLEAN_CRYPTO_SECRETKEYBYTES  32
#define PQCLEAN_OHQC5_CLEAN_CRYPTO_PUBLICKEYBYTES  7237
#define PQCLEAN_OHQC5_CLEAN_CRYPTO_CIPHERTEXTBYTES 14421
#define PQCLEAN_OHQC5_CLEAN_CRYPTO_BYTES           32
#define PQCLEAN_OHQC5_CLEAN_CRYPTO_ALGNAME         "OHQC-5"
#define PQCLEAN_OHQC5_CLEAN_CRYPTO_VERSION         "0.1.0"

#define PQCLEAN_OHQC_5_CLEAN_CRYPTO_SECRETKEYBYTES  PQCLEAN_OHQC5_CLEAN_CRYPTO_SECRETKEYBYTES
#define PQCLEAN_OHQC_5_CLEAN_CRYPTO_PUBLICKEYBYTES  PQCLEAN_OHQC5_CLEAN_CRYPTO_PUBLICKEYBYTES
#define PQCLEAN_OHQC_5_CLEAN_CRYPTO_CIPHERTEXTBYTES PQCLEAN_OHQC5_CLEAN_CRYPTO_CIPHERTEXTBYTES
#define PQCLEAN_OHQC_5_CLEAN_CRYPTO_BYTES           PQCLEAN_OHQC5_CLEAN_CRYPTO_BYTES
#define PQCLEAN_OHQC_5_CLEAN_CRYPTO_ALGNAME         PQCLEAN_OHQC5_CLEAN_CRYPTO_ALGNAME
#define PQCLEAN_OHQC_5_CLEAN_CRYPTO_VERSION         PQCLEAN_OHQC5_CLEAN_CRYPTO_VERSION

int PQCLEAN_OHQC5_CLEAN_crypto_kem_keypair_derand(
    uint8_t *pk, uint8_t *sk, const uint8_t *coins);

int PQCLEAN_OHQC5_CLEAN_crypto_kem_keypair(
    uint8_t *pk, uint8_t *sk);

int PQCLEAN_OHQC5_CLEAN_crypto_kem_enc_derand(
    uint8_t *ct, uint8_t *ss, const uint8_t *pk, const uint8_t *coins);

int PQCLEAN_OHQC5_CLEAN_crypto_kem_enc(
    uint8_t *ct, uint8_t *ss, const uint8_t *pk);

int PQCLEAN_OHQC5_CLEAN_crypto_kem_dec(
    uint8_t *ss, const uint8_t *ct, const uint8_t *sk);

#define PQCLEAN_OHQC_5_CLEAN_crypto_kem_keypair_derand PQCLEAN_OHQC5_CLEAN_crypto_kem_keypair_derand
#define PQCLEAN_OHQC_5_CLEAN_crypto_kem_keypair        PQCLEAN_OHQC5_CLEAN_crypto_kem_keypair
#define PQCLEAN_OHQC_5_CLEAN_crypto_kem_enc_derand     PQCLEAN_OHQC5_CLEAN_crypto_kem_enc_derand
#define PQCLEAN_OHQC_5_CLEAN_crypto_kem_enc            PQCLEAN_OHQC5_CLEAN_crypto_kem_enc
#define PQCLEAN_OHQC_5_CLEAN_crypto_kem_dec            PQCLEAN_OHQC5_CLEAN_crypto_kem_dec

#endif /* PQCLEAN_OHQC5_CLEAN_API_H */
