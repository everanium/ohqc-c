## Public API Reference (`ohqc.h`)

Complete ISO C99 / C11 / C++ (`extern "C"`) reference for all exported macros, constants, types, structures, functions, PQClean wrappers, and SUPERCOP (eBACS) wrappers in `libohqc` ([`ohqc.h`](ohqc.h)).
For construction details, parameter sets, hardware dispatch tiers, and build instructions, see [`README.md`](README.md).
Companion Go + Plan 9 Assembly reference library: **[everanium/ohqc](https://github.com/everanium/ohqc)**.

---

## Table of Contents

1. [Types, Structures, and Constants](#1-types-structures-and-constants)
2. [Runtime Dispatch, Self-Test, CSPRNG, and Memory Zeroization](#2-runtime-dispatch-self-test-csprng-and-memory-zeroization)
3. [Key-Encapsulation Mechanism APIs (OHQC-1, OHQC-3, OHQC-5)](#3-key-encapsulation-mechanism-apis-ohqc-1-ohqc-3-ohqc-5)
4. [Low-Level Origami and Finite-Field Primitives](#4-low-level-origami-and-finite-field-primitives)
5. [PQClean and SUPERCOP C99 Wrappers (`pqclean/`, `supercop/`)](#5-pqclean-and-supercop-c99-wrappers-pqclean-supercop)
6. [Zeroization, Canonicality, and ABI Guarantees](#6-zeroization-canonicality-and-abi-guarantees)
7. [Usage Examples](#7-usage-examples)

---

### 1. Types, Structures, and Constants

#### 1.1 Version & Visibility Macros

| Macro | Value | Description |
| :--- | :---: | :--- |
| `OHQC_VERSION` | `"0.2.1"` | Null-terminated semantic version string |
| `OHQC_VERSION_STRING` | `"0.2.1"` | Alias for `OHQC_VERSION` |
| `OHQC_VERSION_MAJOR` | `0` | Major version number |
| `OHQC_VERSION_MINOR` | `2` | Minor version number |
| `OHQC_VERSION_PATCH` | `1` | Patch version number |
| `OHQC_API` | platform-specific | Shared-library symbol export attribute (`__attribute__((visibility("default")))` or `__declspec(dllexport)`); `libohqc.so` exports strictly `ohqc*` symbols |

#### 1.2 Parameter and Wire-Size Constants

| Macro (`N` in {1, 3, 5}) | OHQC-1 | OHQC-3 | OHQC-5 | Description |
| :--- | :---: | :---: | :---: | :--- |
| `OHQCN_N` | 17,669 | 35,851 | 57,637 | Prime ring degree n (ord_n(2) = n - 1) |
| `OHQCN_WORDS` | 277 | 561 | 901 | 64-bit word count W = (n + 63) / 64 |
| `OHQCN_TOP_BITS` / `OHQCN_TOP_MASK` | 5 / `0x1F` | 11 / `0x7FF` | 37 / `0x1FFFFFFFFF` | Valid bit count and mask in `words[W - 1]` |
| `OHQCN_U_BYTES` | 2,209 | 4,482 | 7,205 | Packed ring polynomial byte length (n + 7) / 8 |
| `OHQCN_V_WORDS` / `OHQCN_V_BYTES` | 276 / 2,208 | 560 / 4,480 | 900 / 7,200 | Truncated ciphertext v word and byte length (W - 1 words) |
| `OHQCN_OMEGA` | 73 | 109 | 141 | Elevated secret key Hamming weight omega (x, y) |
| `OHQCN_OMEGA_R` / `OHQCN_OMEGA_E` | 76 / 76 | 116 / 116 | 152 / 152 | Elevated ephemeral encryption weights omega_r (r1, r2) and omega_e (e) |
| `OHQCN_N1` / `OHQCN_K` / `OHQCN_DELTA` | 46 / 16 / 15 | 56 / 24 / 16 | 90 / 32 / 29 | Outer Reed-Solomon [n1, k, 2*delta + 1] parameters (16 / 17 / 30 even GMD-RS erasure trials) |
| `OHQCN_M_DUP` / `OHQCN_N2` | 3 / 384 | 5 / 640 | 5 / 640 | Inner Dup_m-RM(1,7) multiplicity and block length in bits |
| `OHQCN_PUBLIC_KEY_SIZE` (`OHQCN_PK_SIZE`) | 2,241 | 4,514 | 7,237 | Serialized public key size (seed_pk[32] \|\| s[UBytes]) |
| `OHQCN_CIPHERTEXT_SIZE` (`OHQCN_CT_SIZE`) | 4,433 | 8,978 | 14,421 | Serialized ciphertext size (u[UBytes] \|\| v[vBytes] \|\| salt[16]) |
| `OHQCN_SECRET_KEY_SEED_SIZE` (`OHQCN_DK_SEED_SIZE`) | 32 | 32 | 32 | Compact decapsulation key seed size (`OHQC_SECRET_KEY_SEED_SIZE`) |
| `OHQCN_SHARED_SECRET_SIZE` (`OHQCN_SS_SIZE`) | 32 | 32 | 32 | Encapsulated shared secret size (`OHQC_SHARED_SECRET_SIZE`) |
| `OHQCN_SALT_SIZE` | 16 | 16 | 16 | Per-ciphertext public salt size (`OHQC_SALT_SIZE`) |
| `OHQCN_COINS_SIZE` (`OHQCN_ENCAPS_COINS_SIZE`) | 32 | 40 | 48 | Deterministic encapsulation randomness size (m[k] \|\| salt[16]) |

#### 1.3 Dispatch Tier Enumeration (`ohqc_tier_t`)

| Enumerator | Value | Canonical String | Accepted Aliases (`ohqc_set_tier`) | Hardware Requirement |
| :--- | :---: | :---: | :--- | :--- |
| `OHQC_TIER_AUTO` | 0 | (auto) | `"auto"` | Selects highest supported hardware tier |
| `OHQC_TIER_PUREC` | 1 | `"purec"` | `"purec"`, `"purego"`, `"scalar"`, `"gpr"` | Portable constant-time C99 (always available) |
| `OHQC_TIER_PCLMUL` | 2 | `"pclmul"` | `"pclmul"`, `"sse41"` | x86-64 SSE4.1 + PCLMULQDQ |
| `OHQC_TIER_AVX2` | 3 | `"avx2"` | `"avx2"`, `"vex"`, `"vpclmulavx2"` | x86-64 AVX + AVX2 + PCLMULQDQ (+ optional VEX VPCLMULQDQ / VEX GFNI) + OS XSAVE YMM |
| `OHQC_TIER_AVX512` | 4 | `"avx512"` | `"avx512"` | x86-64 AVX-512F/BW/DQ/VL + VPCLMULQDQ + GFNI + OS XSAVE ZMM |
| `OHQC_TIER_ARM64` | 5 | `"arm64"` | `"arm64"`, `"neon"`, `"pmull"`, `"sve"`, `"sve2"` | ARM64 NEON + PMULL (FEAT_PMULL) |

Environment variables checked at startup (in priority order): `OHQC_FORCE_TIER`, `OHQC_TIER`.

#### 1.4 Pre-Expanded Key Structures (`ohqc1_pk_t`..`ohqc5_pk_t`, `ohqc1_sk_t`..`ohqc5_sk_t`)

Value-type structs (containing zero heap pointers; safe to allocate statically, on the stack, or on the heap and share concurrently across reader threads once initialized):
- `ohqc1_pk_t`, `ohqc3_pk_t`, `ohqc5_pk_t`: Cache unpacked `h[W]`, `s[W]`, `pk_bytes`, and `pk_digest[32]` validated by `ohqc1_pk_parse`, `ohqc3_pk_parse`, and `ohqc5_pk_parse`.
- `ohqc1_sk_t`, `ohqc3_sk_t`, `ohqc5_sk_t`: Cache expanded `h[W]`, `s[W]`, secret sparse polynomials `x[W]`, `y[W]`, `pk_bytes`, `pk_digest[32]`, implicit-rejection secret `z[32]`, and accumulator blinding seed `blind_seed[32]`. Always scrub via `ohqc1_sk_zeroize`, `ohqc3_sk_zeroize`, or `ohqc5_sk_zeroize` before disposal.

---

### 2. Runtime Dispatch, Self-Test, CSPRNG, and Memory Zeroization

| Function | C Prototype (`ohqc.h`) | Description |
| :--- | :--- | :--- |
| `ohqc_version` | `const char *ohqc_version(void)` | Returns `"0.2.1"` |
| `ohqc_tier` | `const char *ohqc_tier(void)` | Returns active dispatch tier name (`"avx512"`, `"avx2"`, `"pclmul"`, `"arm64"`, or `"purec"`) |
| `ohqc_tier_code` | `ohqc_tier_t ohqc_tier_code(void)` | Returns active `ohqc_tier_t` value (`OHQC_TIER_PUREC`..`OHQC_TIER_ARM64`) |
| `ohqc_available_tiers` | `size_t ohqc_available_tiers(const char **out, size_t max_out)` | Populates `out[0..count-1]` with supported tier names on the host CPU (up to `max_out` entries) and returns total supported tier count (safe with `out == NULL`) |
| `ohqc_set_tier` | `int ohqc_set_tier(const char *name)` | Overrides active tier by name (case/whitespace-insensitive); returns 0 on success, -1 if invalid or unsupported |
| `ohqc_set_tier_code` | `int ohqc_set_tier_code(ohqc_tier_t id)` | Overrides active tier by `ohqc_tier_t` (`OHQC_TIER_AUTO` restores auto-detection); returns 0 on success, -1 if invalid or unsupported |
| `ohqc_tier_supported` | `bool ohqc_tier_supported(ohqc_tier_t tier)` | Returns `true` if `tier` is supported by the host CPU and OS SIMD state |
| `ohqc_use_hardware_acceleration` | `bool ohqc_use_hardware_acceleration(void)` | Returns `true` when hardware acceleration is supported and currently active (`ohqc_tier_code() != OHQC_TIER_PUREC`) |
| `ohqc_selftest` | `int ohqc_selftest(void)` | Deterministic Known-Answer Self-Test across `ohqc_origami_permute512` / `ohqc_origami_permute512_inv`, `ohqc_origami_derive`, GF(2^8) inversion, and OHQC-1/3/5 KeyGen, Encaps, Soft-Margin GMD-RS Decaps, and tamper implicit rejection (0 on pass, -1 on failure) |
| `ohqc_zeroize` | `void ohqc_zeroize(void *ptr, size_t len)` | DSE-resistant memory zeroization + caller-saved volatile register clobber (safe when `ptr == NULL` or `len == 0`) |
| `ohqc_randombytes` | `int ohqc_randombytes(uint8_t *buf, size_t len)` | Cross-platform OS CSPRNG (`getrandom` / `/dev/urandom`, `BCryptGenRandom`, `arc4random_buf`); returns 0 on success, -1 on failure |

---

### 3. Key-Encapsulation Mechanism APIs (OHQC-1, OHQC-3, OHQC-5)

All `int`-returning KEM functions return 0 on success and -1 on error (`NULL` pointer, non-canonical public key high bits, or OS CSPRNG failure). Decapsulation uses implicit rejection: malformed or tampered ciphertexts return 0 and write a deterministic pseudorandom rejection key derived from `(pk_digest, z, ct)` into `ss` in constant time.

#### 3.1 Seed-Based One-Shot KEM API

For `N` in {1, 3, 5}:

| Function | C Prototype (`ohqc.h`) | Description |
| :--- | :--- | :--- |
| `ohqcN_keygen_derand` | `int ohqcN_keygen_derand(uint8_t pk[OHQCN_PUBLIC_KEY_SIZE], uint8_t dk_seed[32], const uint8_t seed[32])` | Deterministic keypair generation from a 32-byte `seed` (`dk_seed` may alias `seed`) |
| `ohqcN_keygen` | `int ohqcN_keygen(uint8_t pk[OHQCN_PUBLIC_KEY_SIZE], uint8_t dk_seed[32])` | Randomized keypair generation sampling 32 bytes from `ohqc_randombytes` |
| `ohqcN_encaps_derand` | `int ohqcN_encaps_derand(uint8_t ct[OHQCN_CIPHERTEXT_SIZE], uint8_t ss[32], const uint8_t pk[OHQCN_PUBLIC_KEY_SIZE], const uint8_t coins[OHQCN_COINS_SIZE])` | Validates canonicality of `pk` and deterministically encapsulates `ss` using `coins` (m[k] \|\| salt[16]); returns -1 if `pk` has non-zero unused top bits |
| `ohqcN_encaps` | `int ohqcN_encaps(uint8_t ct[OHQCN_CIPHERTEXT_SIZE], uint8_t ss[32], const uint8_t pk[OHQCN_PUBLIC_KEY_SIZE])` | Validates canonicality of `pk`, samples fresh `coins` via `ohqc_randombytes`, and encapsulates `ss` |
| `ohqcN_decaps_seed` | `int ohqcN_decaps_seed(uint8_t ss[32], const uint8_t ct[OHQCN_CIPHERTEXT_SIZE], const uint8_t dk_seed[32])` | Expands `dk_seed`, decapsulates `ct` in constant time via Soft-Margin GMD-RS, unconditional FO re-encryption, and dual blinded accumulators, and scrubs temporary key state |

#### 3.2 Pre-Expanded High-Throughput KEM API

For `N` in {1, 3, 5}:

| Function | C Prototype (`ohqc.h`) | Description |
| :--- | :--- | :--- |
| `ohqcN_pk_parse` | `int ohqcN_pk_parse(ohqcN_pk_t *out_pk, const uint8_t pk_bytes[OHQCN_PUBLIC_KEY_SIZE])` | Enforces strict canonicality on unused high bits of s, expands h from `seed_pk`, unpacks s, and caches `pk_digest`; returns -1 (and wipes `out_pk`) if non-canonical |
| `ohqcN_sk_expand` | `int ohqcN_sk_expand(ohqcN_sk_t *out_sk, const uint8_t dk_seed[32])` | Expands `dk_seed` into cached `(h, s, x, y, pk_bytes, pk_digest, z, blind_seed)` for high-throughput decapsulation |
| `ohqcN_encaps_pk_derand` | `int ohqcN_encaps_pk_derand(uint8_t ct[OHQCN_CIPHERTEXT_SIZE], uint8_t ss[32], const ohqcN_pk_t *pk, const uint8_t coins[OHQCN_COINS_SIZE])` | Deterministic encapsulation using a pre-parsed `ohqcN_pk_t` (skips repeated h expansion and `pk_digest` hashing) |
| `ohqcN_encaps_pk` | `int ohqcN_encaps_pk(uint8_t ct[OHQCN_CIPHERTEXT_SIZE], uint8_t ss[32], const ohqcN_pk_t *pk)` | Randomized encapsulation using a pre-parsed `ohqcN_pk_t` and `ohqc_randombytes` |
| `ohqcN_decaps` | `int ohqcN_decaps(uint8_t ss[32], const uint8_t ct[OHQCN_CIPHERTEXT_SIZE], const ohqcN_sk_t *sk)` | Constant-time Soft-Margin GMD-RS decapsulation using a pre-expanded `ohqcN_sk_t` (thread-safe for concurrent readers sharing `const ohqcN_sk_t *`) |
| `ohqcN_sk_zeroize` | `void ohqcN_sk_zeroize(ohqcN_sk_t *sk)` | Scrubs all fields of `*sk` via `ohqc_zeroize` |

---

### 4. Low-Level Origami and Finite-Field Primitives

| Function | C Prototype (`ohqc.h`) | Description |
| :--- | :--- | :--- |
| `ohqc_origami_permute512` | `void ohqc_origami_permute512(uint64_t state[8])` | Evaluates the 16-round 512-bit Origami-512 bijection in place on 8 `uint64_t` words |
| `ohqc_origami_permute512_inv` | `void ohqc_origami_permute512_inv(uint64_t state[8])` | Evaluates the exact 16-round inverse Origami-512 bijection in place via 64-step 2-adic Hensel lifting |
| `ohqc_origami_derive` | `int ohqc_origami_derive(uint8_t *out, size_t out_len, const char *domain_tag, const uint8_t *seed, size_t seed_len, const uint8_t *ctx, size_t ctx_len)` | Coupled SHAKE256 ⊕ Origami-512 domain-separated XOF (`strlen(domain_tag) <= 255`); streams arbitrarily large `seed`/`ctx` without heap allocation (0 on success, -1 on invalid arguments) |
| `ohqc_origami_aont` | `int ohqc_origami_aont(uint8_t *out, const uint8_t *m, size_t m_len, const char *param_tag, const uint8_t pk_digest[32], const uint8_t salt[16])` | Forward public-key-bound salted OrigamiAONT bijection for `m_len` in {16, 24, 32} bytes (`out` may alias `m`; returns 0 on success, -1 on invalid length or `NULL`) |
| `ohqc_origami_aont_inv` | `int ohqc_origami_aont_inv(uint8_t *out, const uint8_t *mp, size_t mp_len, const char *param_tag, const uint8_t pk_digest[32], const uint8_t salt[16])` | Inverse OrigamiAONT bijection for `mp_len` in {16, 24, 32} bytes (`out` may alias `mp`; returns 0 on success, -1 on invalid length or `NULL`) |
| `ohqc_gf256_mul` | `uint8_t ohqc_gf256_mul(uint8_t a, uint8_t b)` | Constant-time product in GF(2^8) = GF(2)[z] / (z^8 + z^4 + z^3 + z + 1) (`0x11B`) |
| `ohqc_gf256_inv` | `uint8_t ohqc_gf256_inv(uint8_t a)` | Constant-time multiplicative inverse a^254 in GF(2^8) modulo `0x11B` (0 -> 0) |

---

### 5. PQClean and SUPERCOP C99 Wrappers (`pqclean/`, `supercop/`)

#### 5.1 PQClean C99 Wrappers (`pqclean/crypto_kem/ohqc-{1,3,5}/clean/`)

| PQClean Directory | Primary Prefix (`<NS>`) | Alias Prefix (`<ALT_NS>`) | `CRYPTO_ALGNAME` | SK / PK / CT / SS |
| :--- | :--- | :--- | :---: | :---: |
| `pqclean/crypto_kem/ohqc-1/clean/` | `PQCLEAN_OHQC1_CLEAN` | `PQCLEAN_OHQC_1_CLEAN` | `"OHQC-1"` | 32 / 2,241 / 4,433 / 32 B |
| `pqclean/crypto_kem/ohqc-3/clean/` | `PQCLEAN_OHQC3_CLEAN` | `PQCLEAN_OHQC_3_CLEAN` | `"OHQC-3"` | 32 / 4,514 / 8,978 / 32 B |
| `pqclean/crypto_kem/ohqc-5/clean/` | `PQCLEAN_OHQC5_CLEAN` | `PQCLEAN_OHQC_5_CLEAN` | `"OHQC-5"` | 32 / 7,237 / 14,421 / 32 B |

Each `api.h` defines `_CRYPTO_SECRETKEYBYTES`, `_CRYPTO_PUBLICKEYBYTES`, `_CRYPTO_CIPHERTEXTBYTES`, `_CRYPTO_BYTES`, `_CRYPTO_ALGNAME`, `_CRYPTO_VERSION` (`"0.2.1"`), and 5 functions (`0` on success, `-1` on invalid public key):
```c
int <NS>_crypto_kem_keypair_derand(uint8_t *pk, uint8_t *sk, const uint8_t *coins);
int <NS>_crypto_kem_keypair(uint8_t *pk, uint8_t *sk);
int <NS>_crypto_kem_enc_derand(uint8_t *ct, uint8_t *ss, const uint8_t *pk, const uint8_t *coins);
int <NS>_crypto_kem_enc(uint8_t *ct, uint8_t *ss, const uint8_t *pk);
int <NS>_crypto_kem_dec(uint8_t *ss, const uint8_t *ct, const uint8_t *sk);
```
Define `PQCLEAN_HAS_RANDOMBYTES` when linking against PQClean's external `int randombytes(uint8_t *, size_t)`; otherwise `ohqc_randombytes` is used automatically.

#### 5.2 SUPERCOP (eBACS) C99 Wrappers (`supercop/crypto_kem/ohqc{1,3,5}/ref/`)

| SUPERCOP Directory | Interface | Underlying `libohqc` Functions | SK / PK / CT / SS |
| :--- | :---: | :--- | :---: |
| `supercop/crypto_kem/ohqc1/ref/` | `crypto_kem` | `ohqc1_keygen`, `ohqc1_encaps`, `ohqc1_decaps_seed` | 32 / 2,241 / 4,433 / 32 B |
| `supercop/crypto_kem/ohqc3/ref/` | `crypto_kem` | `ohqc3_keygen`, `ohqc3_encaps`, `ohqc3_decaps_seed` | 32 / 4,514 / 8,978 / 32 B |
| `supercop/crypto_kem/ohqc5/ref/` | `crypto_kem` | `ohqc5_keygen`, `ohqc5_encaps`, `ohqc5_decaps_seed` | 32 / 7,237 / 14,421 / 32 B |

Each `api.h` defines `CRYPTO_SECRETKEYBYTES`, `CRYPTO_PUBLICKEYBYTES`, `CRYPTO_CIPHERTEXTBYTES`, `CRYPTO_BYTES`, `CRYPTO_VERSION` (`"0.2.1"`), and:
```c
int crypto_kem_keypair(unsigned char *pk, unsigned char *sk);
int crypto_kem_enc(unsigned char *c, unsigned char *k, const unsigned char *pk);
int crypto_kem_dec(unsigned char *k, const unsigned char *c, const unsigned char *sk);
```
Define `SUPERCOP_HAS_RANDOMBYTES` when linking against SUPERCOP's `void randombytes(unsigned char *, unsigned long long)`; otherwise `ohqc_randombytes` is used automatically.

---

### 6. Zeroization, Canonicality, and ABI Guarantees

1. **Strict Wire Canonicality**: Both public keys (s[UBytes - 1]) and ciphertexts (u[UBytes - 1]) carry 8 - (n & 7) unused high bits (`0xE0` for OHQC-1, `0xF8` for OHQC-3, `0xE0` for OHQC-5). `ohqcN_pk_parse`, `ohqcN_encaps`, and `ohqcN_encaps_derand` strictly reject non-canonical public keys (returning -1), while `ohqcN_decaps` and `ohqcN_decaps_seed` fold `canon_ok` into the constant-time implicit-rejection mask without branching.
2. **Zero Dynamic Memory Allocation**: No function in `libohqc` calls `malloc`, `calloc`, `realloc`, or `free`. Multi-kilobyte transcripts stream directly through incremental SHAKE256 and Origami-512 sponges.
3. **Endianness & Word-Width Portability**: All byte/word serialization uses explicit Little-Endian load/store helpers (`ohqc_load_le32` / `ohqc_load_le64`), while 10-limb 32-bit `multiply_high_320`, constant-time SWAR `popcnt64_ct` (avoiding `__builtin_popcountll` lookup tables on soft-popcnt 32-bit targets), and `clmul64` execute in pure 32/64-bit C99 arithmetic with zero `__uint128_t` and zero hardware division reliance, producing bit-identical outputs across 32-bit (i386, arm, mips), 64-bit Little-Endian (x86_64, aarch64, riscv64, ppc64le, loongarch64), and 64-bit/32-bit Big-Endian (s390x, mips64, mips) targets.
4. **Post-Call Stack & Register Scrubbing**: All assembly kernels and composite C entry points wipe temporary secret buffers (including 6,080-byte 320-bit Floyd streams and Soft-Margin GMD-RS work arrays), scrub their software stack frame (`ohqc_wipe_kem_stack`), and clear volatile vector/GPR registers before returning (`ohqc_zeroize_test`).

---

### 7. Usage Examples

#### Seed-Based Deterministic & Randomized KEM (OHQC-3)

```c
#include "ohqc.h"

int example_seed_kem(void) {
    uint8_t pk[OHQC3_PUBLIC_KEY_SIZE];
    uint8_t dk_seed[OHQC3_SECRET_KEY_SEED_SIZE];
    uint8_t ct[OHQC3_CIPHERTEXT_SIZE];
    uint8_t ss_enc[OHQC3_SHARED_SECRET_SIZE];
    uint8_t ss_dec[OHQC3_SHARED_SECRET_SIZE];
    int rc = -1;

    if (ohqc3_keygen(pk, dk_seed) == 0 &&
        ohqc3_encaps(ct, ss_enc, pk) == 0 &&
        ohqc3_decaps_seed(ss_dec, ct, dk_seed) == 0) {
        rc = 0;
    }

    ohqc_zeroize(dk_seed, sizeof(dk_seed));
    ohqc_zeroize(ss_enc, sizeof(ss_enc));
    ohqc_zeroize(ss_dec, sizeof(ss_dec));
    return rc;
}
```
