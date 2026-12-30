## OHQC: Origami-Hardened Hamming Quasi-Cyclic Post-Quantum KEM (OHQC-1, OHQC-3, OHQC-5) C99 + Assembly Reference Library

C99 + Assembly reference implementation of the **OHQC** post-quantum key encapsulation mechanism across NIST Security Categories 1, 3, and 5 (**OHQC-1**, **OHQC-3**, **OHQC-5**). **OHQC** hardens **both the asymmetric quasi-cyclic code layer and the symmetric sponge/Fujisaki-Okamoto layer** over GF(2)[X]/(X^n - 1) (ord_n(2) = n - 1) while preserving the **exact primitive prime ring degrees (17,669 / 35,851 / 57,637) and exact public-key, ciphertext, secret-seed, and shared-secret byte sizes (0 extra wire bytes)** of FIPS 207 HQC:
1. **Elevated Max-Key / Quantum-Balanced Hamming Weights & Coset-Equivariant Soft-Margin GMD-RS Decoding**: Weights (73 / 76, 76), (109 / 116, 116), and (141 / 152, 152) raise classical Key-Recovery ISD to 146.7 / 218.1 / 281.7 bits under MAGE-Stern (147.8 / 218.9 / 282.4 bits under 2-level asymmetric BJMM with cyclic DOOM; +11.7 / +15.8 / +17.8 Key-Recovery bits over FIPS 207 HQC), raise overall KEM-minimum classical security by +9.3 / +12.4 / +13.8 bits (623x / 5,263x / 14,048x classical work factor gain), and raise four-list KT17 quantum walk security by +5.4 / +7.5 / +8.6 bits (81.6 / 118.1 / 150.7 quantum gate bits). Constant-time **Soft-Margin GMD-RS** concatenated decoding certifies Model-2 DFR upper bounds <= 2^-138.52 (OHQC-1), <= 2^-204.57 (OHQC-3), and <= 2^-263.31 (OHQC-5) with 320-bit division-free Robert Floyd fixed-weight sampling (per-vector TV <= 2^-299.61 < 2^-296), strict public-key and ciphertext canonicality enforcement, and constant-time implicit rejection.
2. **Origami-512 & `ohqc_origami_derive` Dual-Stream Symmetric Layer**: 16-round 512-bit invertible permutation combining single-cycle 2-adic `tstep64(x) = x + ((x * x) | c)` (`(c & 5) == 5`), 64-bit bit-reversal, involutive `ohqc_fold1d` and `pair_hyperplane_crease` reflections, and 3-stage 8-lane ARX butterflies, XOR-combined with domain-separated SHAKE256 (FIPS 202).
3. **Origami-AONT Wide-Block Pre-Conditioning & Dual Blinded FO Verification**: Keyed Feistel + `ohqc_fold1d` all-or-nothing bijection over 128-bit (OHQC-1), 192-bit (OHQC-3), and 256-bit (OHQC-5) message payloads, paired with unconditional Fujisaki-Okamoto re-encryption and dual blinded ciphertext accumulators (Origami-512 + SHAKE256) hardened against partial-codeword and side-channel distinguishers.

Paper (Preprint): **[OHQC, OHQC-OML, and Origami-512 (Zenodo DOI: 10.5281/zenodo.25777781)](https://doi.org/10.5281/zenodo.25777781)**. Companion Go + Plan 9 Assembly reference library: **[everanium/ohqc](https://github.com/everanium/ohqc)**. For pure-FIPS 202 HQC without Origami-512 or Soft-Margin GMD-RS extensions, see **[everanium/hqc-c](https://github.com/everanium/hqc-c)** and **[everanium/hqc](https://github.com/everanium/hqc)** ([comparison below](#comparison-with-companion-pure-fips-202-hqc)).

[![C Standard: C99 / C11](https://img.shields.io/badge/C-C99_%2F_C11-blue.svg)](ohqc.h)
[![static-analysis: passing](https://img.shields.io/badge/static--analysis-passing-green)](Makefile)
[![Coverage](https://img.shields.io/badge/coverage-98%25-brightgreen)](https://github.com/everanium/ohqc-c)
[![License: Apache-2.0 / MIT](https://img.shields.io/badge/License-Apache_2.0_OR_MIT-blue.svg)](#license)
[![DOI](https://img.shields.io/badge/DOI-10.5281%2Fzenodo.25777781-blue.svg)](https://doi.org/10.5281/zenodo.25777781)

---

## Overview

`libohqc` implements three IND-CCA2 post-quantum KEM parameter sets (OHQC-1, OHQC-3, OHQC-5) with zero external library dependencies and zero dynamic heap allocations:

- **Elevated Max-Key / Quantum-Balanced Hamming Weights at Zero Extra Wire Bytes**: Asymmetric weights (omega / omega_r, omega_e) = (73 / 76, 76) for OHQC-1, (109 / 116, 116) for OHQC-3, and (141 / 152, 152) for OHQC-5 equalize Key-Recovery ISD with Ciphertext-Joint ISD under cyclic DOOM while keeping serialized public keys, ciphertexts, seeds, and shared secrets byte-for-byte identical in length to FIPS 207 HQC (0 extra wire bytes), raising Key-Recovery hardness to 146.7 / 218.1 / 281.7 MAGE-Stern bits (147.8 / 218.9 / 282.4 2-level asymmetric BJMM bits; +11.7 / +15.8 / +17.8 bits), raising overall KEM-minimum classical hardness by +9.3 / +12.4 / +13.8 bits (623x / 5,263x / 14,048x work factor), and raising four-list KT17 quantum walk security by +5.4 / +7.5 / +8.6 bits (81.6 / 118.1 / 150.7 quantum gate bits).
- **Quasi-Cyclic Binary Ring Arithmetic (GF(2)[X]/(X^n - 1))**: Prime degrees n in {17,669, 35,851, 57,637} where 2 is a primitive root modulo n (ord_n(2) = n - 1), ensuring X^n - 1 = (X - 1) * Phi_n(X) splits into (X - 1) and an irreducible cyclotomic factor over GF(2). Polynomial products are evaluated via overflow-safe hierarchical 3-way and 2-way Karatsuba with fused reconstruction passes (288 = 3 * 3 * 32, 576 = 2 * 288, 960 = 3 * 320 64-bit limbs) and zero intermediate degree growth.
- **Constant-Time Coset-Equivariant Soft-Margin GMD-RS Concatenated Decoder**: Outer systematic Reed-Solomon [n1, k, 2 * delta + 1] code over GF(2^8) = GF(2)[z] / (z^8 + z^4 + z^3 + z + 1) (`0x11B`, primitive element alpha = `0x03`) concatenated with an inner m_dup-duplicated RM(1,7) code. LSB-first {+1, -1} Green-Machine 128-point Fast Hadamard Transforms extract both the 8-bit syndrome-tie-broken byte and top-2 Walsh-Hadamard reliability margin across all SIMD and scalar kernels (automatically yielding margin 0 on multi-way peak ties). Low-margin blocks are ranked via a public-index-packed Batcher odd-even merge sort ((margin_u << 16) | (u << 8) | alpha^u, zero secret memory lookups), modified-syndrome Berlekamp-Massey and degree-2 * delta Chien/Forney evaluation execute across all even erasure counts s in {0, 2, ..., 2 * delta} (16 / 17 / 30 trials), and the valid candidate minimizing exact binary concatenated Hamming distance d_H(w, Encode(mp^(s))) is selected via constant-time forward re-encoding and SIMD or explicit 12-op SWAR `popcnt64_ct` (zero secret-indexed tables, zero `__builtin_popcountll` soft-LUT calls, 100% coset-equivariant Decode(C(m) ⊕ e') = m ⊕ Decode(e'), Certified Model-2 DFR upper bounds <= 2^-138.52 / 2^-204.57 / 2^-263.31 with global ML displacement union bound <= 2^-256.94 / 2^-293.12 / 2^-485.76).
- **320-Bit Division-Free Constant-Time Floyd Fixed-Weight Sampler**: Fixed-weight vectors (x, y, r1, r2, e) consume 40 bytes (320 bits) per sampled coordinate via 10-limb 32-bit multiply-carry `multiply_high_320` (floor(U * bound / 2^320), zero `__uint128_t` and zero hardware divisions across 64-bit and 32-bit ISAs), bounding single-vector total variation distance to <= 2^-299.61 (< 2^-296; joint 3-vector TV <= 2^-298.02) — exceeding Category 5 2^-256 uniformity by over 40 bits — followed by Robert Floyd support deduplication, Knuth Batcher odd-even merge sort, and hybrid Step 3 constant-time word scatter: on `purec` (including standalone `pqclean/` and `supercop/` packages) and `arm64` NEON, sorted `(wIdx, bitMask)` pairs route through a 9/10-stage (512/1024-slot) coalesced monotone Nassimi-Sahni butterfly routing network (backward adjacent-word coalescing, LSB-first barrel stream compaction, and MSB-to-LSB butterfly expansion with O(omega) upper-half pruning when half >= omega); on x86-64 SIMD tiers (`avx512` 16-word `Loop16`, `avx2` 8-word `Loop8`, `pclmul` 4-word `Loop4`), Step 3 executes 100% register-resident inside ZMM/YMM/XMM accumulators.
- **Origami-512 Permutation, Coupled XOF, Bijective AONT, and Dual Blinded Accumulators**:
  - **`ohqc_origami_permute512`**: 16-round 512-bit (8 x 64-bit) unkeyed bijection combining 2-adic single-cycle T-functions `x -> x + ((x * x) | c)` (`(c & 5) == 5`), 64-bit bit-reversal + lane rotations, constant-time 1D reflections `ohqc_fold1d(x, tau)`, 2D pair hyperplane creases, and 3-stage ARX butterfly mixing, with exact 2-adic Hensel-lifting inversion (`ohqc_origami_permute512_inv`).
  - **`ohqc_origami_derive`**: Domain-separated dual-sponge/counter XOF XORing SHAKE256 with an Origami-512 sponge-and-counter keystream.
  - **`ohqc_origami_aont` / `ohqc_origami_aont_inv`**: Salted public-key-bound Feistel/generalized-Feistel bijection (8 rounds on 128/256-bit messages, 12 rounds on 192-bit messages) mixing every message bit prior to RS + Dup_m-RM(1,7) encoding.
  - **Implicit-Rejection FO Transform with Dual Blinded Accumulators**: Decapsulation unconditionally re-encrypts the recovered message candidate and compares (u, v) against (u', v') under both a per-ciphertext blinded Origami-512 accumulator and a per-ciphertext blinded SHAKE256 accumulator alongside strict public-key and ciphertext high-bit canonicality checks.
- **Multi-Tier Hardware Dispatch & Portable Fallback**: Runtime CPU + OS state detection across `avx512` (VPCLMULQDQ + GFNI), `avx2` (SSE4.1 + PCLMULQDQ + AVX2 + optional VEX VPCLMULQDQ / VEX GFNI), `pclmul` (SSE4.1 + PCLMULQDQ), `arm64` (NEON + PMULL), and a portable constant-time 64-bit/32-bit Big/Little-Endian C99 implementation (`purec`), verified by `ohqc_selftest()`.

---

## Public API (`ohqc.h`)

See **[API.md](API.md)** for the complete function-by-function C99 specification, pre-expanded key structures, constants, and PQClean / SUPERCOP wrapper interfaces.

| Category | Exported Symbols (`ohqc.h`) | Sizes | Summary |
| :--- | :--- | :---: | :--- |
| **[Constants & Sizes](API.md#1-types-structures-and-constants)** | `OHQC_VERSION`, `OHQC_API`, `OHQC1_*`, `OHQC3_*`, `OHQC5_*` (`PUBLIC_KEY_SIZE`, `CIPHERTEXT_SIZE`, `SECRET_KEY_SEED_SIZE`, `SHARED_SECRET_SIZE`, `COINS_SIZE`, `OMEGA`, `OMEGA_R`, `OMEGA_E`) | 16–14,421 B | Version macros, visibility attributes, ring dimensions, elevated Hamming weights, and wire sizes |
| **[Dispatch, CSPRNG & Zeroize](API.md#2-runtime-dispatch-self-test-csprng-and-memory-zeroization)** | `ohqc_tier_t`, `ohqc_version`, `ohqc_tier`, `ohqc_tier_code`, `ohqc_tier_supported`, `ohqc_available_tiers`, `ohqc_set_tier`, `ohqc_set_tier_code`, `ohqc_use_hardware_acceleration`, `ohqc_selftest`, `ohqc_zeroize`, `ohqc_randombytes` | — | Runtime ISA tier selection (`OHQC_FORCE_TIER` / `OHQC_TIER`), CAST self-test, OS CSPRNG, and DSE-resistant zeroization |
| **[Seed-Based One-Shot KEM](API.md#31-seed-based-one-shot-kem-api)** | `ohqc1_keygen`..`ohqc5_keygen`, `ohqc1_keygen_derand`..`ohqc5_keygen_derand`, `ohqc1_encaps`..`ohqc5_encaps`, `ohqc1_encaps_derand`..`ohqc5_encaps_derand`, `ohqc1_decaps_seed`..`ohqc5_decaps_seed` | 32 B SK seed | Compact 32-byte secret seed KEM matching NIST / PQClean / SUPERCOP wire interfaces |
| **[Pre-Expanded High-Throughput KEM](API.md#32-pre-expanded-high-throughput-kem-api)** | `ohqc1_pk_t`..`ohqc5_pk_t`, `ohqc1_sk_t`..`ohqc5_sk_t`, `ohqc1_pk_parse`..`ohqc5_pk_parse`, `ohqc1_sk_expand`..`ohqc5_sk_expand`, `ohqc1_encaps_pk`..`ohqc5_encaps_pk`, `ohqc1_decaps`..`ohqc5_decaps`, `ohqc1_sk_zeroize`..`ohqc5_sk_zeroize` | Cached RAM structs | Amortizes h expansion and (x, y) key schedule across repeated encapsulations/decapsulations |
| **[Low-Level Primitives](API.md#4-low-level-origami-and-finite-field-primitives)** | `ohqc_origami_permute512`, `ohqc_origami_permute512_inv`, `ohqc_origami_derive`, `ohqc_origami_aont`, `ohqc_origami_aont_inv`, `ohqc_gf256_mul`, `ohqc_gf256_inv` | 1–64 B | Standalone Origami-512 bijection, coupled XOF, bijective AONT, and constant-time GF(2^8) arithmetic |
| **[PQClean & SUPERCOP Wrappers](API.md#5-pqclean-and-supercop-c99-wrappers-pqclean-supercop)** | `pqclean/crypto_kem/ohqc-{1,3,5}/clean/`, `supercop/crypto_kem/ohqc{1,3,5}/ref/` | 32–14,421 B | Drop-in PQClean (`clean`) and SUPERCOP (eBACS `ref`) C99 `crypto_kem` packages |

---

## Cryptographic Constructions & Parameters

### 1. Parameter Sets (OHQC-1, OHQC-3, OHQC-5)

Every parameter set uses a prime ring degree n for which 2 generates the multiplicative group (Z/nZ)* (ord_n(2) = n - 1), preventing non-trivial cyclotomic factor splitting of (X^n - 1) / (X - 1) over GF(2):

| Parameter | OHQC-1 (Cat 1) | OHQC-3 (Cat 3) | OHQC-5 (Cat 5) |
| :--- | :---: | :---: | :---: |
| Ring degree n (ord_n(2) = n - 1) | 17,669 | 35,851 | 57,637 |
| 64-bit polynomial words W (topBits / topMask) | 277 (5 / `0x1F`) | 561 (11 / `0x7FF`) | 901 (37 / `0x1FFFFFFFFF`) |
| Packed polynomial bytes UBytes (unusedMask) | 2,209 (`0xE0`) | 4,482 (`0xF8`) | 7,205 (`0xE0`) |
| Secret key support weight omega (x, y) | **73** | **109** | **141** |
| Encryption weights omega_r (r1, r2) / omega_e (e) | **76 / 76** | **116 / 116** | **152 / 152** |
| Fixed-weight Floyd sampler precision & per-vector TV | 320 b (<= 2^-302.23) | 320 b (<= 2^-300.60) | 320 b (<= 2^-299.61) |
| Outer Reed-Solomon [n1, k, 2 * delta + 1] over GF(2^8) | [46, 16, 31] (delta = 15) | [56, 24, 33] (delta = 16) | [90, 32, 59] (delta = 29) |
| Inner Dup_m-RM(1,7) multiplicity m_dup (n2 bits) | 3 (384 b) | 5 (640 b) | 5 (640 b) |
| Soft-Margin GMD-RS even erasure trials (s = 0..2 * delta) | 16 trials | 17 trials | 30 trials |
| Truncated v words vWords = W - 1 (vBytes) | 276 (2,208 B) | 560 (4,480 B) | 900 (7,200 B) |
| **Public Key Size** (seed_pk [32] \|\| s [UBytes]) | **2,241 B** | **4,514 B** | **7,237 B** |
| **Ciphertext Size** (u [UBytes] \|\| v [vBytes] \|\| salt [16]) | **4,433 B** | **8,978 B** | **14,421 B** |
| **Secret Key Seed / Shared Secret / Coins** | 32 B / 32 B / 32 B | 32 B / 32 B / 40 B | 32 B / 32 B / 48 B |
| **Certified Model-2 Soft-Margin GMD-RS DFR** | **<= 2^-138.52** (< 2^-128) | **<= 2^-204.57** (< 2^-192) | **<= 2^-263.31** (< 2^-256) |
| Global Concatenated ML Displacement Union Bound | <= 2^-256.94 | <= 2^-293.12 | <= 2^-485.76 |
| **Classical KEM-Min Security (MAGE / 2L-BJMM DOOM)** | **144.3 / 146.5 b** (KR 146.7 / 147.8) | **214.7 / 216.2 b** (KR 218.1 / 218.9) | **277.7 / 279.4 b** (KR 281.7 / 282.4) |
| **Quantum KEM-Min Security (4-List KT17 Walk)** | **81.6 b** | **118.1 b** | **150.7 b** |

---

### 2. Origami-512 Permutation, `ohqc_origami_derive`, and Origami-AONT

1. **`ohqc_origami_permute512` & `ohqc_origami_permute512_inv` (16 Rounds, 512-Bit State `st[0..7]`)**:
   Each round r (0 <= r < 16) applies four invertible layers across the eight 64-bit lanes:
   - **2-Adic Single-Cycle T-Function & Bit-Reversal**: XORs `roundConst[8*r + i]`, applies the Klimov-Shamir single-cycle 2-adic map `tstep64(x, c) = (x + ((x * x) | c)) mod 2^64` where `(c & 5) == 5` (inverted in `ohqc_origami_permute512_inv` via 64-step 2-adic Hensel lifting), reverses all 64 bits (breaking 2-adic valuation monotonicity between high and low bit positions), rotates left by `laneRot[i]`, and applies the involutive threshold reflection `ohqc_fold1d(x, tau1D[8*r + i])`.
   - **Pairwise Hyperplane Crease**: Applies the involutive conditional swap (a, b) -> (b, a) iff (a + b) mod 2^64 < `tauPair[r]` across adjacent lane pairs (0,1), (2,3), (4,5), (6,7).
   - **3-Stage 8-Lane ARX Butterfly**: Mixes stride-1, stride-2, and stride-4 lane pairs via modular addition and XOR-rotations ({13, 29, 41, 53}, {17, 31, 47, 59}, {19, 37, 43, 61}).
2. **`ohqc_origami_derive` Dual-Stream Hybrid PRG**:
   Encodes `(domainTag, seed, ctx)` into a canonical length-prefixed transcript and XORs SHAKE256("OHQC-v1-SHAKE" || transcript) with a 256-bit rate Origami-512 duplex-sponge + bit-reversed counter stream (`blk[4] ^= ctr`, `blk[5] ^= bitrev64(ctr)`), ensuring pseudorandom security holds whenever either Keccak-f[1600] or Origami-512 behaves as an ideal permutation.
3. **`ohqc_origami_aont` Wide-Block Bijection**:
   Derives `(K[0..3], M[0..3])` from SHAKE256("OHQC-v1-AONT" || paramTag || pkDigest || salt) and transforms the k-byte message (2, 3, or 4 64-bit words) through an 8-round (16 B / 32 B) or 12-round (24 B) balanced/type-1 Feistel network keyed by Origami-512 with alternating modular addition and XOR round couplings, terminated by masked `ohqc_fold1d` reflections. Flipping any bit of the decoded RS payload diffuses across all k message bytes prior to `G(m, pkDigest, salt)` derivation.
4. **Strict Canonicality & Dual Blinded FO Verification**:
   - `ohqc1_pk_parse`..`ohqc5_pk_parse` and `ohqc1_encaps*`..`ohqc5_encaps*` reject any public key whose trailing byte has non-zero bits in `unusedMask` (`0xFF << (n & 7)`).
   - `ohqc1_decaps*`..`ohqc5_decaps*` check `canon_ok` on u, decode w = v ⊕ Trunc(y * u mod (X^n - 1)) in constant time via Soft-Margin GMD-RS, unconditionally re-encrypt (u', v'), derive per-ciphertext blinding keys `(rho_orig, rho_keccak)` from `(blind_seed, H(ct))`, compare `OrigamiAcc(u, v) == OrigamiAcc(u', v')` and `KeyedSHAKE256Acc(u, v) == KeyedSHAKE256Acc(u', v')` in constant time, and blend `k_real` vs `k_rej` via branchless bitmasks.

---

## Hardware Acceleration & ABI Support

`libohqc` automatically detects CPU instruction extensions and OS vector state (`CPUID` + `XGETBV` on x86-64, `getauxval(AT_HWCAP)` / `IsProcessorFeaturePresent` / Apple Silicon crypto baseline on ARM64):

| Tier | Enum (`ohqc_tier_t`) | Hardware Requirement | Accelerated Kernels |
| :--- | :---: | :--- | :--- |
| **`avx512`** | `OHQC_TIER_AVX512` (4) | x86-64 AVX-512F/BW/DQ/VL + VPCLMULQDQ + GFNI + OS ZMM | 512-bit 9-VPCLMULQDQ hierarchical Karatsuba 8x8-word leaves, ZMM top-2 FHT-128 soft-margin extraction, degree-2 * delta GFNI Soft-Margin GMD-RS trials with in-register SIMD RM(1,7) XOR-popcount distance scoring, AVX-512 Origami-512 + 8-way transposed ZMM counter squeeze + batched sponge absorb, 16-word register-resident ZMM support scatter, and `VPTERNLOGQ` Keccak-f[1600] |
| **`avx2`** | `OHQC_TIER_AVX2` (3) | x86-64 SSE4.1 + PCLMULQDQ + AVX2 (+ optional VEX VPCLMULQDQ / VEX GFNI / BMI1) + OS YMM | 256/128-bit batched 4x4-word Karatsuba leaves, YMM top-2 FHT-128 soft-margin extraction, degree-2 * delta VEX GFNI / `VPSHUFB` Soft-Margin GMD-RS trials with in-register YMM RM(1,7) XOR-popcount distance scoring, AVX2 Origami-512 + 4-way transposed YMM counter squeeze + batched sponge absorb, 8-word register-resident YMM support scatter, and 64-bit BMI1 `ANDNQ` (or GPR) Keccak-f[1600] |
| **`pclmul`** | `OHQC_TIER_PCLMUL` (2) | x86-64 SSE4.1 + PCLMULQDQ | 128-bit `PCLMULQDQ` batched 2x2-word Karatsuba leaves, SSE4.1 top-2 FHT-128 soft-margin extraction, degree-2 * delta `PSHUFB` Soft-Margin GMD-RS trials with in-register XMM RM(1,7) XOR-popcount distance scoring, GPR + `PSHUFB` Origami-512 + batched sponge/counter, 4-word register-resident XMM support scatter, and 64-bit GPR Keccak-f[1600] |
| **`arm64`** | `OHQC_TIER_ARM64` (5) | ARM64 NEON + PMULL (FEAT_PMULL) | NEON `PMULL` / `PMULL2` batched 2x2-word Karatsuba leaves + stackless NEON polynomial XOR, 64-bit GPR `RBIT` Origami-512 + batched sponge/counter, NEON int16 top-2 FHT-128 soft-margin extraction, degree-2 * delta register-resident NEON `TBL` GF(2^8) Soft-Margin GMD-RS trials with NEON `CNT` + `UADDLV` RM(1,7) XOR-popcount distance scoring, NEON 9/10-stage coalesced monotone butterfly support scatter, and 64-bit GPR `EOR` + `BIC` Keccak-f[1600] |
| **`purec`** | `OHQC_TIER_PUREC` (1) | All 32-bit & 64-bit Little/Big-Endian CPUs (x86_64, aarch64, riscv64, s390x BE, ppc64le, arm, i386, mips64 BE, mips BE, loongarch64) | Stride-4 maskless 32x32 carry-less multiplier, 10-limb 32-bit division-free `multiply_high_320`, 9/10-stage coalesced monotone butterfly support scatter, branchless top-2 FHT-128 margin extraction, and constant-time Soft-Margin GMD-RS with SWAR `popcnt64_ct` distance scoring |

- **Cross-OS & Cross-Assembler Support**: GNU GAS / Clang Integrated Assembler (`ohqc_amd64.S`, `ohqc_arm64.S`) for Linux ELF, macOS Mach-O, BSD, and Windows MinGW-w64 COFF, plus pre-generated Microsoft Visual Studio MASM (`msvc/ohqc_amd64.asm`) and ARMASM64 (`msvc/ohqc_arm64.asm`) sources selected automatically by `CMakeLists.txt`.
- **Zeroization & ELF Hardening**: All 37 x86-64 and 12 ARM64 assembly kernels execute with 0-byte stack frames on SysV x86-64 and AAPCS64 ARM64, Intel CET `endbr64` (IBT | SHSTK) or ARMv8.5-A `bti c` landing pads, non-executable `.note.GNU-stack`, hidden symbol visibility (`libohqc.so` exports strictly `ohqc*` API symbols), and complete vector/opmask/GPR epilogue scrubbing strictly before `vzeroupper` and `ret`. Composite C routines scrub all secret buffers via DSE-resistant `ohqc_secure_wipe`, scrub leaf and KEM call-stack frames, and clobber caller-saved volatile registers (`ohqc_zeroize_test`).

---

## Benchmarks

### 1. Intel Core i7-11700K (3.60 GHz, x86_64 Linux)

Single-core latency in microseconds (µs/op, cycle counts at nominal 3.60 GHz via `./ohqc_test --bench`):

| Operation | `purec` (µs) | `pclmul` (µs) | `avx2` (µs) | `avx512` (µs / cycles) | Speedup (`avx512` vs `purec`) |
| :--- | ---: | ---: | ---: | ---: | :---: |
| **OHQC-1 KeyGen** | 425.5 | 159.8 | 78.8 | **48.0** (172,869 cyc) | 8.9x |
| **OHQC-1 EncapsPK (`ohqc1_pk_t`)** | 799.4 | 283.7 | 166.2 | **116.4** (418,929 cyc) | 6.9x |
| **OHQC-1 Encaps (raw pk bytes)** | 856.1 | 326.0 | 195.4 | **131.2** (472,184 cyc) | 6.5x |
| **OHQC-1 Decaps (`ohqc1_sk_t`)** | 2,296.0 | 619.7 | 323.6 | **250.8** (902,800 cyc) | 9.2x |
| **OHQC-1 DecapsSeed** | 2,737.6 | 775.9 | 410.4 | **305.3** (1,098,935 cyc) | 9.0x |
| **OHQC-3 KeyGen** | 977.6 | 287.3 | 147.4 | **92.5** (333,019 cyc) | 10.6x |
| **OHQC-3 EncapsPK (`ohqc3_pk_t`)** | 1,899.6 | 543.1 | 325.0 | **236.5** (851,486 cyc) | 8.0x |
| **OHQC-3 Encaps (raw pk bytes)** | 2,014.0 | 618.7 | 367.2 | **258.6** (931,094 cyc) | 7.8x |
| **OHQC-3 Decaps (`ohqc3_sk_t`)** | 4,450.3 | 1,134.4 | 630.0 | **486.2** (1,750,220 cyc) | 9.2x |
| **OHQC-3 DecapsSeed** | 5,464.3 | 1,404.4 | 792.6 | **579.4** (2,085,770 cyc) | 9.4x |
| **OHQC-5 KeyGen** | 1,990.0 | 473.8 | 250.2 | **155.3** (559,055 cyc) | 12.8x |
| **OHQC-5 EncapsPK (`ohqc5_pk_t`)** | 3,948.4 | 887.0 | 557.9 | **401.6** (1,445,740 cyc) | 9.8x |
| **OHQC-5 Encaps (raw pk bytes)** | 4,138.1 | 1,022.7 | 622.8 | **437.8** (1,575,909 cyc) | 9.5x |
| **OHQC-5 Decaps (`ohqc5_sk_t`)** | 12,951.2 | 2,107.6 | 1,103.8 | **838.4** (3,018,240 cyc) | 15.4x |
| **OHQC-5 DecapsSeed** | 15,176.7 | 2,617.4 | 1,383.8 | **1,000.1** (3,600,189 cyc) | 15.2x |
| `PolyMulMod` (OHQC-1 / 3 / 5) | 217.8 / 653.2 / 1,537.0 | 15.0 / 44.8 / 111.3 | 11.7 / 34.9 / 87.1 | **7.7 / 22.5 / 56.0** | 27.4x–29.0x |
| `FHT128Decode_OHQC1` | 34.8 | 3.77 | 2.18 | **1.59** (5,733 cyc) | 21.9x |
| `GMDRSDecodeCT_OHQC1` | 1,017.3 | 134.4 | 18.0 | **17.9** (64,306 cyc) | 57.0x |
| `RSDecodeCT_OHQC1` | 60.8 | 10.60 | 0.68 | **0.74** (2,671 cyc) | 81.9x |
| `OrigamiPermute512` (ns/op) | 577.1 ns | 397.1 ns | 291.8 ns | **261.5 ns** (941 cyc) | 2.2x |
| `ScatterSupport` (OHQC-1 / 3 / 5) | 5.11 / 9.87 / 11.36 | 4.11 / 12.24 / 25.30 | 2.26 / 6.16 / 13.20 | **1.49 / 3.87 / 8.26** | 1.4x–3.4x |

> **Note on `avx2` sub-features (`OHQC_DISABLE_AVX2_SUBFEAT=1`):** With `OHQC_DISABLE_AVX2_SUBFEAT=1` (baseline Haswell/Skylake/Zen 1–3 AVX2 without VEX GFNI or VEX VPCLMULQDQ), `ohqc-c` `avx2` measures KeyGen 79.2 / 144.9 / 250.1 µs, EncapsPK 166.1 / 321.1 / 557.1 µs, Decaps 445.5 / 761.4 / 1,588.9 µs, DecapsSeed 527.2 / 934.7 / 1,815.2 µs, `GMDRSDecodeCT` (OHQC-1 / 3 / 5) 132.2 / 163.1 / 541.2 µs (vs 18.0 / 22.3 / 62.6 µs with VEX GFNI), and `RSDecodeCT_OHQC1` 10.37 µs (vs 0.68 µs with VEX GFNI).

### 2. AWS Graviton4 Neoverse-V2 (c8g.4xlarge, aarch64 Linux)

Single-core latency in microseconds (µs/op, cycle counts at 3.00 GHz via `./ohqc_test --bench`):

| Operation | `purec` (µs) | `arm64` NEON + PMULL (µs / cycles) | Speedup (`arm64` vs `purec`) |
| :--- | ---: | ---: | :---: |
| **OHQC-1 KeyGen** | 396.6 | **126.6** (379,819 cyc) | 3.1x |
| **OHQC-1 EncapsPK (`ohqc1_pk_t`)** | 748.4 | **252.8** (758,299 cyc) | 3.0x |
| **OHQC-1 Encaps (raw pk bytes)** | 811.6 | **277.0** (830,886 cyc) | 2.9x |
| **OHQC-1 Decaps (`ohqc1_sk_t`)** | 2,265.8 | **598.1** (1,794,268 cyc) | 3.8x |
| **OHQC-1 DecapsSeed** | 2,676.7 | **736.2** (2,208,469 cyc) | 3.6x |
| **OHQC-3 KeyGen** | 900.1 | **237.9** (713,696 cyc) | 3.8x |
| **OHQC-3 EncapsPK (`ohqc3_pk_t`)** | 1,754.6 | **494.9** (1,484,803 cyc) | 3.5x |
| **OHQC-3 Encaps (raw pk bytes)** | 1,876.3 | **570.8** (1,712,541 cyc) | 3.3x |
| **OHQC-3 Decaps (`ohqc3_sk_t`)** | 4,276.1 | **1,078.8** (3,236,485 cyc) | 4.0x |
| **OHQC-3 DecapsSeed** | 5,192.8 | **1,339.5** (4,018,586 cyc) | 3.9x |
| **OHQC-5 KeyGen** | 1,726.9 | **401.1** (1,203,377 cyc) | 4.3x |
| **OHQC-5 EncapsPK (`ohqc5_pk_t`)** | 3,401.8 | **848.9** (2,546,649 cyc) | 4.0x |
| **OHQC-5 Encaps (raw pk bytes)** | 3,604.3 | **926.9** (2,780,555 cyc) | 3.9x |
| **OHQC-5 Decaps (`ohqc5_sk_t`)** | 12,061.1 | **2,131.6** (6,394,656 cyc) | 5.7x |
| **OHQC-5 DecapsSeed** | 13,813.7 | **2,562.1** (7,686,308 cyc) | 5.4x |
| `PolyMulMod` (OHQC-1 / 3 / 5) | 184.2 / 551.6 / 1,242.9 | **21.7 / 65.0 / 162.4** | 7.7x–8.5x |
| `FHT128Decode_OHQC1` | 34.0 | **4.00** (12,009 cyc) | 8.5x |
| `GMDRSDecodeCT_OHQC1` | 1,041.8 | **162.4** (487,272 cyc) | 6.4x |
| `RSDecodeCT_OHQC1` | 61.9 | **11.66** (34,991 cyc) | 5.3x |
| `OrigamiPermute512` (ns/op) | 637.9 ns | **255.1 ns** (765 cyc) | 2.5x |
| `ScatterSupport` (OHQC-1 / 3 / 5) | 5.17 / 10.31 / 11.62 | **2.88 / 5.49 / 6.51** | 1.8x–1.9x |

---

## Comparison with Companion Pure-FIPS 202 HQC

`ohqc-c` (with Go companion **[everanium/ohqc](https://github.com/everanium/ohqc)**) is developed alongside the pure-FIPS 202 C99 library **[everanium/hqc-c](https://github.com/everanium/hqc-c)** (and Go companion **[everanium/hqc](https://github.com/everanium/hqc)**). Both pairs share identical primitive prime ring degrees (17,669 / 35,851 / 57,637), concatenated Reed-Solomon + Dup_m-RM(1,7) code dimensions, serialized wire byte lengths (0 extra wire bytes), and five-tier SIMD assembly dispatch, while `ohqc-c` and `ohqc` harden both the asymmetric quasi-cyclic code layer (elevated Hamming weights, Soft-Margin GMD-RS decoding, and 320-bit Floyd sampling) and the symmetric Fujisaki-Okamoto layer (producing distinct, non-interoperable wire formats at identical byte sizes):

| Architectural Dimension | [everanium/hqc-c](https://github.com/everanium/hqc-c) & [everanium/hqc](https://github.com/everanium/hqc) (Pure FIPS 202) | `ohqc-c` & [everanium/ohqc](https://github.com/everanium/ohqc) (Origami-Hardened) |
| :--- | :--- | :--- |
| **Ring Primes & Wire Sizes** | Prime n in {17,669, 35,851, 57,637}; PK 2,241 / 4,514 / 7,237 B, CT 4,433 / 8,978 / 14,421 B, 32 B SK seed, 32 B SS | Identical prime n in {17,669, 35,851, 57,637} and identical PK, CT, SK seed, and SS byte sizes (0 extra wire bytes) |
| **Hamming Weights & ISD Security** | (67 / 76, 76), (101 / 114, 114), (132 / 150, 150); KEM-min 135.0 / 202.3 / 263.9 MAGE-Stern b (76.2 / 110.6 / 142.2 KT17 quantum b) | Elevated (73 / 76, 76), (109 / 116, 116), (141 / 152, 152); KEM-min **144.3 / 214.7 / 277.7 MAGE-Stern b** (+9.3 / +12.4 / +13.8 b, 623x / 5,263x / 14,048x; **81.6 / 118.1 / 150.7 KT17 quantum b**, +5.4 / +7.5 / +8.6 b) |
| **RS + Dup_m-RM(1,7) Decoder & DFR** | Hard-decision LSB-first {+1, -1} FHT-128 (8-bit syndrome tie-break) + degree-delta BM-RS; Model-2 DFR 2^-127.9 / 2^-196.4 / 2^-257.0 | Coset-equivariant top-2 FHT-128 soft margins + 16 / 17 / 30 even errors-and-erasures Soft-Margin GMD-RS trials + exact concatenated Hamming distance selection; Certified Model-2 DFR **<= 2^-138.52 / <= 2^-204.57 / <= 2^-263.31** |
| **Trailing-Bit Canonicality** | Rejects non-zero unused trailing bits on `pk`; masks u to n bits and folds wire trailing-bit canonicality into constant-time FO implicit rejection | Identical strict trailing-bit rejection on `pk` and constant-time masking + implicit-rejection folding on u |
| **Fixed-Weight Support Sampler** | Division-free 192-bit fixed-point Robert Floyd sampler (`multiply_high_192`) + Knuth Batcher sort + hybrid CT word scatter (TV <= 2^-171.53) | **320-bit** (40 B/coord) division-free Robert Floyd sampler (`multiply_high_320`, 10-limb 32-bit multiply-carry) + Knuth Batcher sort + hybrid CT word scatter (**per-vector TV <= 2^-299.61 < 2^-296**, joint 3-vector TV <= 2^-298.02) |
| **Symmetric Schedule & XOF** | Pure FIPS 202 SHA3-256 / SHA3-512 (G, H, I, J with domain suffixes `0x00`..`0x03`) and sequential stateful SHAKE256 streams | Coupled dual-stream `ohqc_origami_derive` (SHAKE256 XOR 16-round Origami-512 duplex-sponge/counter stream), `"OHQC-v1-*"` domain tags, and ciphertext-context-bound e sampling |
| **Message Pre-Conditioning** | Direct encoding of the k-byte message into RS + Dup_m-RM(1,7) | Public-key-bound salted Origami-512 Feistel All-Or-Nothing Transform (`ohqc_origami_aont` / `ohqc_origami_aont_inv`) over all k message bytes before RS + Dup_m-RM(1,7) encoding |
| **FO Ciphertext Verification** | Constant-time byte-wise equality check of (u, v) against re-encrypted (u', v') | Dual per-ciphertext blinded accumulators comparing both Origami-512 and keyed SHAKE256 digests of (u, v) and (u', v') |
| **SIMD Tiers, Wrappers & Hygiene** | `avx512` (9-VPCLMULQDQ + GFNI), `avx2`, `pclmul`, `arm64` (NEON + PMULL), `purec`; `pqclean/` & `supercop/` C99 packages; stackless ASM + stack/register zeroization | Identical 5 dispatch tiers, fused Karatsuba trees, register-resident RS LFSR encoders, `pqclean/` & `supercop/` C99 packages, and stack/register zeroization |
| **Wire & KAT Interoperability** | Bit-identical KATs between `hqc-c` and `hqc` across all tiers; non-interoperable with `ohqc-c` / `ohqc` | Bit-identical KATs between `ohqc-c` and `ohqc` across all tiers; non-interoperable with `hqc-c` / `hqc` |
| **i7-11700K `avx512` C99 (Cat 1 / 3 / 5)** | KeyGen 28.3 / 60.6 / 118.9 µs; Encaps(`hqc*_pk_t`) 43.2 / 96.4 / 195.9 µs; Decaps 62.4 / 140.4 / 286.7 µs | KeyGen 48.0 / 92.5 / 155.3 µs; EncapsPK(`ohqc*_pk_t`) 116.4 / 236.5 / 401.6 µs; Decaps 250.8 / 486.2 / 838.4 µs |
| **Graviton4 `arm64` C99 (Cat 1 / 3 / 5)** | KeyGen 62.8 / 137.8 / 266.4 µs; Encaps(`hqc*_pk_t`) 97.7 / 222.2 / 450.8 µs; Decaps 156.4 / 348.0 / 713.7 µs | KeyGen 126.6 / 237.9 / 401.1 µs; EncapsPK(`ohqc*_pk_t`) 252.8 / 494.9 / 848.9 µs; Decaps 598.1 / 1,078.8 / 2,131.6 µs |

---

## Security Scope & Physical Side-Channel Note

- **Asymmetric QCSD Hardening vs. Symmetric FO Hardening**: Elevated Hamming weights (73 / 76, 76; 109 / 116, 116; 141 / 152, 152) enabled by the coset-equivariant Soft-Margin GMD-RS decoder directly raise concrete quasi-cyclic syndrome-decoding (QCSD) Key-Recovery and KEM-minimum bit-security (+11.7 / +15.8 / +17.8 Key-Recovery bits and +9.3 / +12.4 / +13.8 overall KEM-minimum classical MAGE-Stern bits; +5.4 / +7.5 / +8.6 KT17 quantum gate bits at zero wire-byte overhead). Orthogonal to the asymmetric code layer, Origami-512, `ohqc_origami_derive`, `ohqc_origami_aont`, and the dual blinded ciphertext accumulators provide symmetric defense-in-depth, coupled XOF stream diversity, all-or-nothing pre-encoding diffusion, and constant-time software hardening inside the Fujisaki-Okamoto transform (whose QROM IND-CCA2 security reductions rest solely on SHAKE256).
- **Physical Power / EM Side Channels**: Constant-time software execution, Soft-Margin GMD-RS decoding, unmasked `ohqc_origami_aont`, and deterministic Fujisaki-Okamoto re-encryption (re-encoding and Reed-Solomon parity generation) defend against remote and co-resident software timing/cache observers, but do not by themselves defeat physical single-trace or multi-trace differential power/electromagnetic (DPA/EMA) side-channel attacks on HQC-family decoders and re-encryption pipelines (Ueno et al., TCHES 2022; Goy et al., TCHES 2024). Deployments exposed to physical power or EM measurement require dedicated hardware countermeasures or higher-order boolean masking across decoding, AONT evaluation, and deterministic re-encryption.

---

## Cryptanalytic & Algebraic Verification Suite (`analysis/`)

[everanium/ohqc/analysis/README.md](https://github.com/everanium/ohqc/blob/main/analysis/README.md) provides reproducible Python, Go, and C verification tools validating the security and algebraic claims of OHQC:
- **Certified Soft-Margin GMD-RS Model-2 DFR & Coset Equivariance**: Evaluates Strassen 1D total-order stochastic-dominance margin PMFs across all 97 (m = 3) and 161 (m = 5) exact uncoarsened Walsh-margin buckets, 5-contour boosted complex Cauchy contour integration with strict one-sided IEEE-754 tail cushion over Model-2 correlated error weights (Bitzer et al., EUROCRYPT 2026), global concatenated ML displacement union bounds (<= 2^-256.94 / 2^-293.12 / 2^-485.76), and machine-verified coset equivariance Decode(C(m) ⊕ e') = m ⊕ Decode(e'), certifying Model-2 DFR <= 2^-138.52 (OHQC-1), <= 2^-204.57 (OHQC-3), and <= 2^-263.31 (OHQC-5).
- **Classical & Quantum Information-Set Decoding (ISD) under Cyclic DOOM**: Evaluates Canto Torres-Sendrier sub-linear convergence, Prange, odd-asymmetric Dumer, 2-level and 3-level asymmetric BJMM, physical memory-routing latency models (O(1), log M, M^(1/3)), MAGE-Stern multilevel amortized Gaussian elimination (146.7 / 218.1 / 281.7 Key-Recovery bits; 144.3 / 214.7 / 277.7 KEM-minimum bits), and four-list KT17 quantum walks (81.6 / 118.1 / 150.7 quantum gate bits).
- **320-Bit Fixed-Point Sampler TV Bound & Knuth 0-1 Batcher Proof**: Proves exact rational single-vector total variation distance <= 2^-299.61 (< 2^-296; joint 3-vector TV <= 2^-298.02) for `multiply_high_320` and exhaustively verifies non-power-of-two Batcher odd-even merge sort across all GMD-RS block counts and OHQC weights N in {46, 56, 73, 76, 90, 109, 116, 141, 152}.
- **Origami-512 Klimov-Shamir Cycle, 2-Adic Contraction & Reduced-Round / 16-Round Tropical DP Audit**: Verifies maximal single-cycle period 2^w of x + ((x * x) | c) when `(c & 5) == 5`, 64-step Hensel inversion, bit-reversal + `ohqc_fold1d` 2-adic valuation dispersion, full diffusion by R = 2, and exact 255-state 16-round active S-unit / ADD64 lower bounds.
- **Cyclic Ring Karatsuba / Headroom Toom-3 & 300,000-Trial Dup-RM Equivariance Audit**: Confirms zero degree-overflow across full-degree dense polynomials in GF(2)[X]/(X^n - 1) and 100% coset equivariance of inner decoded bytes and top-2 soft margins across OHQC-1, OHQC-3, and OHQC-5.

---

## Reproduce

### 1. Build & Run Complete Verification Suite (`make`)

```bash
# Build libohqc.a, libohqc.so, ohqc_test, ohqc_zeroize_test and run KATs + PQClean + SUPERCOP + concurrency + zeroization + ELF & ASM epilogue gates:
make test

# Run multi-tier benchmarks across all supported dispatch tiers on the current host:
python3 scripts/run_bench.py

# Benchmark or test a specific execution tier ("purec", "pclmul", "avx2", "avx512", "arm64"):
./ohqc_test --bench --tier=purec
OHQC_FORCE_TIER=purec ./ohqc_test && OHQC_FORCE_TIER=purec ./ohqc_zeroize_test

# Run cross-language Go <-> C tier-by-tier and Cartesian-product KAT parity verification:
make cross-kat

# Run static analysis suite (gcc -fanalyzer, clang-tidy, cppcheck, flawfinder):
make lint

# Run dynamic sanitizers (GCC/Clang ASan+UBSan, Clang MSan, Clang TSan, Valgrind Helgrind/DRD/Memcheck):
make test-sanitizers

# Run cross-architecture emulation across all 9 QEMU targets (aarch64, riscv64, s390x BE, ppc64le, arm, i386, mips64 BE, mips BE, loongarch64):
make test-qemu

# Cross-compile and verify Windows x64 MinGW-w64 binaries (-lbcrypt):
make test-mingw
```

### 2. Build & Test with CMake

```bash
cmake -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build
ctest --test-dir build --output-on-failure
```

---

## Usage Example

Compile and link against `ohqc.h` and `libohqc.a` (or `-L. -lohqc`; on Windows MinGW/MSVC link `-lbcrypt` / `bcrypt.lib`):

```bash
make libohqc.a
cc -std=c99 -O3 -I. example.c libohqc.a -o example
./example
```

```c
#include "ohqc.h"
#include <stdio.h>
#include <string.h>

int main(void) {
    uint8_t pk_bytes[OHQC1_PUBLIC_KEY_SIZE];
    uint8_t dk_seed[OHQC1_SECRET_KEY_SEED_SIZE];
    uint8_t ct[OHQC1_CIPHERTEXT_SIZE];
    uint8_t ss_sender[OHQC1_SHARED_SECRET_SIZE];
    uint8_t ss_receiver[OHQC1_SHARED_SECRET_SIZE];
    ohqc1_pk_t pk;
    ohqc1_sk_t sk;
    int ok = 0;

    if (ohqc_selftest() != 0) {
        return 1;
    }

    /* 1. Generate compact 32-byte secret seed + public key */
    if (ohqc1_keygen(pk_bytes, dk_seed) != 0) {
        return 1;
    }

    /* 2. Parse canonical public key & pre-expand secret key for fast repeated operations */
    if (ohqc1_pk_parse(&pk, pk_bytes) != 0 || ohqc1_sk_expand(&sk, dk_seed) != 0) {
        ohqc_zeroize(dk_seed, sizeof(dk_seed));
        return 1;
    }

    /* 3. Encapsulate and decapsulate 256-bit shared secret */
    if (ohqc1_encaps_pk(ct, ss_sender, &pk) == 0 &&
        ohqc1_decaps(ss_receiver, ct, &sk) == 0 &&
        memcmp(ss_sender, ss_receiver, sizeof(ss_sender)) == 0) {
        ok = 1;
    }

    printf("OHQC v%s [%s]: shared secret match = %d\n", ohqc_version(), ohqc_tier(), ok);

    /* 4. Zeroize all secret material before exit */
    ohqc1_sk_zeroize(&sk);
    ohqc_zeroize(dk_seed, sizeof(dk_seed));
    ohqc_zeroize(ss_sender, sizeof(ss_sender));
    ohqc_zeroize(ss_receiver, sizeof(ss_receiver));
    return ok ? 0 : 1;
}
```

---

## References

1. **Hamming Quasi-Cyclic (HQC): A Code-Based Key Encapsulation Mechanism**
   Carlos Aguilar Melchor, Nicolas Aragon, Slim Bettaieb, Loic Bidoux, Olivier Blazy, Jean-Christophe Deneuville, Philippe Gaborit, Edoardo Persichetti, Gilles Zemor, Jurjen Bos.
   IEEE Transactions on Information Theory, vol. 64, no. 5, 2018, and NIST Post-Quantum Cryptography Standardization Selection (2025).

2. **Generalized Minimum Distance Decoding**
   G. David Forney Jr.
   IEEE Transactions on Information Theory, vol. 12, no. 2, pp. 125–131, 1966.

3. **HQC Beyond the Standard: Ciphertext Compression and Refined DFR Analysis**
   Sebastian Bitzer, Jean-Christophe Deneuville, Emma Munisamy, Bharath Purtipli, Stefan Ritterhoff, Antonia Wachter-Zeh.
   Advances in Cryptology — EUROCRYPT 2026, Springer LNCS, 2026, [IACR ePrint 2025/2259](https://eprint.iacr.org/2025/2259).

4. **Multilevel Amortized Gaussian Elimination in Information-Set Decoding: Applications to HQC and PCG**
   Kevin Carrier, Valerian Hatey, Laura Luzzi, Jean-Pierre Tillich.
   IACR Cryptology ePrint Archive, Report 2026/1498, 2026, [IACR ePrint 2026/1498](https://eprint.iacr.org/2026/1498).

5. **Cryptographic Applications of T-Functions**
   Alexander Klimov, Adi Shamir.
   Selected Areas in Cryptography (SAC 2003), LNCS vol. 3006, pp. 248–261, Springer, 2004.

6. **A Modular Analysis of the Fujisaki-Okamoto Transformation**
   Dennis Hofheinz, Kathrin Hovelmanns, Eike Kiltz.
   Theory of Cryptography Conference (TCC 2017), Part I, LNCS vol. 10677, pp. 341–371, [IACR ePrint 2017/604](https://eprint.iacr.org/2017/604).

7. **SHA-3 Standard: Permutation-Based Hash and Extendable-Output Functions**
   National Institute of Standards and Technology (NIST).
   Federal Information Processing Standards Publication 202 (FIPS 202), August 2015, [doi:10.6028/NIST.FIPS.202](https://doi.org/10.6028/NIST.FIPS.202).

8. **Practical Message-Recovery Attacks on Round 3 HQC and Exhaustive Side-Channel Analyses on FO Re-Encryption**
   Rei Ueno, Keita Xagawa, Yutaro Tanaka, Akira Ito, Junko Takahashi, Naofumi Homma.
   IACR Transactions on Cryptographic Hardware and Embedded Systems (TCHES 2022), Issue 1, pp. 264–298; and Guillaume Goy, Philippe Gaborit, Julien Maillard, Antoine Loiseau, TCHES 2024.

---

## Release Verification

Release tags, commits, and `SHA256SUMS` manifests (`SHA256SUMS.sig`) are signed with the project Ed25519 signing key:

- **Public key:** `ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFNXVn74pDakH4cj6+Qk5uDVFASGfPL4XdDihoeOlp/F andrew@encloud.blue`
- **Fingerprint:** `SHA256:Fo2/bsjgnGr4KtJZgr83Q4NE/ZGeY7dTOx7vzukqvAo`

```sh
printf 'andrew@encloud.blue ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFNXVn74pDakH4cj6+Qk5uDVFASGfPL4XdDihoeOlp/F\n' > /tmp/ohqc-c-allowed-signers
git -c gpg.ssh.allowedSignersFile=/tmp/ohqc-c-allowed-signers verify-tag <tag>
ssh-keygen -Y verify -f /tmp/ohqc-c-allowed-signers -I andrew@encloud.blue -n file -s SHA256SUMS.sig < SHA256SUMS
sha256sum --check SHA256SUMS
```

---

## License

Dual-licensed under either:
- [Apache License, Version 2.0](LICENSE-APACHE)
- [MIT License](LICENSE-MIT)

Copyright (c) 2026 Andrey Kuvshinov.
