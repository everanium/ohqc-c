## OHQC: Origami-Hardened Hamming Quasi-Cyclic Post-Quantum KEM (`OHQC-1`, `OHQC-3`, `OHQC-5`) C + Assembly Reference Library

C99 + Assembly reference implementation of the **OHQC** post-quantum key encapsulation mechanism across NIST Security Categories 1, 3, and 5 (**`OHQC-1`**, **`OHQC-3`**, **`OHQC-5`**), combining Quasi-Cyclic syndrome decoding over `GF(2)[X]/(X^n - 1)` (`ord_n(2) = n - 1`) with the 512-bit **`Origami-512`** 2-adic Klimov-Shamir + reflection + ARX permutation:
1. **`OHQC-1`, `OHQC-3`, `OHQC-5` (`IND-CCA2` Post-Quantum KEM)**: Concatenated Reed-Solomon + duplicated `RM(1,7)` codes with Model 2 decryption failure rates `2^-127.9` (`OHQC-1`), `2^-196.4` (`OHQC-3`), and `2^-257.0` (`OHQC-5`), strict public-key and ciphertext canonicality enforcement, and constant-time implicit rejection.
2. **`Origami-512` & `OrigamiDerive` Dual-Stream Symmetric Layer**: 16-round 512-bit invertible permutation combining single-cycle 2-adic `tstep64(x) = x + ((x * x) | c)` (`c | 5`), 64-bit bit-reversal, involutive `fold1d` and `pair_hyperplane_crease` reflections, and 3-stage 8-lane ARX butterflies, XOR-combined with domain-separated `SHAKE256` (`FIPS 202`).
3. **`Origami-AONT` Wide-Block Pre-Conditioning & Dual Blinded FO Verification**: Keyed Feistel + `fold1d` all-or-nothing bijection over 128-bit (`OHQC-1`), 192-bit (`OHQC-3`), and 256-bit (`OHQC-5`) message payloads, paired with unconditional Fujisaki-Okamoto re-encryption and dual blinded ciphertext accumulators (`Origami-512` + `SHAKE256`) hardened against partial-codeword and side-channel distinguishers.

Companion Go + Assembly reference library: **[`everanium/ohqc`](https://github.com/everanium/ohqc)**.

[![C Standard: C99 / C11](https://img.shields.io/badge/C-C99_%2F_C11-blue.svg)](ohqc.h)
[![static-analysis: passing](https://img.shields.io/badge/static--analysis-passing-green)](Makefile)
[![Coverage](https://img.shields.io/badge/coverage-98%25-brightgreen)](https://github.com/everanium/ohqc-c)
[![License: Apache-2.0 / MIT](https://img.shields.io/badge/License-Apache_2.0_OR_MIT-blue.svg)](#license)

---

## Overview

`libohqc` implements three IND-CCA2 post-quantum KEM parameter sets (`OHQC-1`, `OHQC-3`, `OHQC-5`) with zero external library dependencies and zero dynamic heap allocations:

- **Quasi-Cyclic Binary Ring Arithmetic (`GF(2)[X]/(X^n - 1)`)**: Prime degrees `n` in `{17669, 35851, 57637}` where `2` is a primitive root modulo `n` (`ord_n(2) = n - 1`), ensuring `X^n - 1 = (X - 1) * Phi_n(X)` splits into `(X - 1)` and an irreducible cyclotomic factor over `GF(2)`. Polynomial products are evaluated via overflow-safe hierarchical 3-way and 2-way Karatsuba (`288 = 3 * 3 * 32`, `576 = 2 * 288`, `960 = 3 * 320` 64-bit limbs) with zero intermediate degree growth.
- **Concatenated `RS + Dup_m-RM(1,7)` Error-Correcting Code**: Outer systematic Reed–Solomon `[n1, k, 2*delta + 1]` code over `GF(2^8) = GF(2)[z]/(z^8 + z^4 + z^3 + z + 1)` (`0x11B`, primitive element `alpha = 0x03`) concatenated with an inner `m_dup`-duplicated `RM(1,7)` code decoded in constant time via a 7-stage Fast Hadamard Transform (`FHT-128`), branchless Berlekamp–Massey discrepancy synthesis, and Chien–Forney error evaluation, achieving decryption failure rates `log2(DFR)` of `-127.9` (`OHQC-1`), `-196.4` (`OHQC-3`), and `-257.0` (`OHQC-5`).
- **Origami-512 Permutation, Coupled XOF, Bijective AONT, and Dual Blinded Accumulators**:
  - **`OrigamiPermute512`**: 16-round 512-bit (`8 × 64`-bit) unkeyed bijection combining 2-adic single-cycle T-functions `x -> x + ((x * x) | c)` (`c | 5`), 64-bit bit-reversal + lane rotations, constant-time 1D reflections `ohqc_fold1d(x, tau)`, 2D pair hyperplane creases `(a + b < tau_pair)`, and 3-stage ARX butterfly mixing, with exact 2-adic Hensel-lifting inversion (`OrigamiPermute512Inv`).
  - **`OrigamiDerive`**: Domain-separated dual-sponge/counter XOF XORing `SHAKE256` with an `Origami-512` sponge-and-counter keystream.
  - **`OrigamiAONT` / `OrigamiAONTInv`**: Salted public-key-bound Feistel/generalized-Feistel bijection (`8` rounds on 128/256-bit messages, `12` rounds on 192-bit messages) mixing every message bit prior to `RS + Dup_m-RM(1,7)` encoding.
  - **Implicit-Rejection FO Transform with Dual Blinded Accumulators**: Decapsulation unconditionally re-encrypts the recovered message candidate and compares `(u, v)` against `(u', v')` under both a per-ciphertext blinded `Origami-512` accumulator and a per-ciphertext blinded `SHAKE256` accumulator alongside strict public-key and ciphertext high-bit canonicality checks.
- **Constant-Time Rejection-Free Fixed-Weight Sampling**: Fixed-weight vectors `(x, y, r1, r2, e)` are sampled without rejection loops via 192-bit fixed-point `multiply_high_192`, branchless Fisher–Yates deduplication, Batcher odd-even merge sort, and sequential constant-time word-sweep bit placement.
- **Multi-Tier Hardware Dispatch & Portable Fallback**: Runtime CPU + OS state detection across `AVX-512 (VPCLMULQDQ + GFNI)`, `SSE4.1 + PCLMULQDQ + AVX2`, `SSE4.1 + PCLMULQDQ`, `ARM64 NEON + PMULL`, and a 100% portable constant-time 64-bit/32-bit Big/Little-Endian C99 implementation (`purec`), verified at startup by `ohqc_selftest()`.

---

## Public API (`ohqc.h`)

**See [`API.md`](API.md) for the complete function-by-function C99 specification, pre-expanded key structures, constants, and PQClean / SUPERCOP wrapper interfaces.**

| Category | Exported Symbols (`ohqc.h`) | Sizes | Summary |
| :--- | :--- | :---: | :--- |
| **[Constants & Sizes](API.md#1-types-structures-and-constants)** | `OHQC_VERSION*`, `OHQC_API`, `OHQC{1,3,5}_PUBLIC_KEY_SIZE`, `OHQC{1,3,5}_CIPHERTEXT_SIZE`, `OHQC{1,3,5}_SECRET_KEY_SEED_SIZE`, `OHQC{1,3,5}_SHARED_SECRET_SIZE`, `OHQC{1,3,5}_COINS_SIZE` | 16–14,421 B | Version macros, visibility attributes, ring dimensions, and wire sizes |
| **[Dispatch, CSPRNG & Zeroize](API.md#2-runtime-dispatch-self-test-csprng-and-memory-zeroization)** | `ohqc_tier_t`, `ohqc_version`, `ohqc_tier{,_code,_supported}`, `ohqc_available_tiers`, `ohqc_set_tier{,_code}`, `ohqc_use_hardware_acceleration`, `ohqc_selftest`, `ohqc_zeroize`, `ohqc_randombytes` | — | Runtime ISA tier selection/override, CAST self-test, OS CSPRNG, and DSE-resistant zeroization |
| **[Seed-Based One-Shot KEM](API.md#31-seed-based-one-shot-kem-api)** | `ohqc{1,3,5}_keygen{,_derand}`, `ohqc{1,3,5}_encaps{,_derand}`, `ohqc{1,3,5}_decaps_seed` | 32 B SK seed | Compact 32-byte secret seed KEM matching NIST / PQClean / SUPERCOP wire interfaces |
| **[Pre-Expanded High-Throughput KEM](API.md#32-pre-expanded-high-throughput-kem-api)** | `ohqc{1,3,5}_pk_t`, `ohqc{1,3,5}_sk_t`, `ohqc{1,3,5}_pk_parse`, `ohqc{1,3,5}_sk_expand`, `ohqc{1,3,5}_encaps_pk{,_derand}`, `ohqc{1,3,5}_decaps`, `ohqc{1,3,5}_sk_zeroize` | Cached RAM structs | Amortizes `h` expansion and `(x, y)` key schedule across repeated encapsulations/decapsulations |
| **[Low-Level Primitives](API.md#4-low-level-origami-and-finite-field-primitives)** | `ohqc_origami_permute512{,_inv}`, `ohqc_origami_derive`, `ohqc_origami_aont{,_inv}`, `ohqc_gf256_{mul,inv}` | 1–64 B | Standalone `Origami-512` bijection, coupled XOF, bijective AONT, and constant-time `GF(2^8)` arithmetic |
| **[PQClean & SUPERCOP Wrappers](API.md#5-pqclean-and-supercop-c99-wrappers-pqclean-supercop)** | `pqclean/crypto_kem/ohqc-{1,3,5}/clean/`, `supercop/crypto_kem/ohqc{1,3,5}/ref/` | 32–14,421 B | Drop-in `PQClean` (`clean`) and `SUPERCOP` (`eBACS` `ref`) C99 `crypto_kem` packages |

---

## Cryptographic Constructions & Parameters

### 1. Parameter Sets (`OHQC-1`, `OHQC-3`, `OHQC-5`)

Every parameter set uses a prime ring degree `n` for which `2` generates the multiplicative group `(Z/nZ)*` (`ord_n(2) = n - 1`), preventing non-trivial cyclotomic factor splitting of `(X^n - 1) / (X - 1)` over `GF(2)`:

| Parameter | `OHQC-1` (Cat 1) | `OHQC-3` (Cat 3) | `OHQC-5` (Cat 5) |
| :--- | :---: | :---: | :---: |
| Ring degree `n` (`ord_n(2) = n - 1`) | `17,669` | `35,851` | `57,637` |
| 64-bit polynomial words `W` (`topBits` / `topMask`) | `277` (`5` / `0x1F`) | `561` (`11` / `0x7FF`) | `901` (`37` / `0x1FFFFFFFFF`) |
| Packed polynomial bytes `UBytes` (`unusedMask`) | `2,209` (`0xE0`) | `4,482` (`0xF8`) | `7,205` (`0xE0`) |
| Secret key support weight `omega` (`x`, `y`) | `67` | `101` | `132` |
| Encryption weights `omega_r` (`r1`, `r2`) / `omega_e` (`e`) | `76 / 76` | `114 / 114` | `150 / 150` |
| Outer Reed-Solomon `[n1, k, 2*delta + 1]` over `GF(2^8)` | `[46, 16, 31]` (`delta = 15`) | `[56, 24, 33]` (`delta = 16`) | `[90, 32, 59]` (`delta = 29`) |
| Inner `Dup_m-RM(1,7)` multiplicity `m_dup` (`n2` bits) | `3` (`384` b) | `5` (`640` b) | `5` (`640` b) |
| Truncated `v` words `vWords = W - 1` (`vBytes`) | `276` (`2,208` B) | `560` (`4,480` B) | `900` (`7,200` B) |
| **Public Key Size** (`seed_pk [32] \|\| s [UBytes]`) | **`2,241` B** | **`4,514` B** | **`7,237` B** |
| **Ciphertext Size** (`u [UBytes] \|\| v [vBytes] \|\| salt [16]`) | **`4,433` B** | **`8,978` B** | **`14,421` B** |
| **Secret Key Seed / Shared Secret / Coins** | `32` B / `32` B / `32` B | `32` B / `32` B / `40` B | `32` B / `32` B / `48` B |
| Model 2 Decryption Failure Rate `log2(DFR)` | **`-127.9`** (`< 2^-127`) | **`-196.4`** (`< 2^-192`) | **`-257.0`** (`< 2^-256`) |

---

### 2. `Origami-512` Permutation, `OrigamiDerive`, and `Origami-AONT`

1. **`ohqc_origami_permute512` & `ohqc_origami_permute512_inv` (16 Rounds, 512-Bit State `st[0..7]`)**:
   Each round `r` (`0 <= r < 16`) applies four invertible layers across the eight 64-bit lanes:
   - **2-Adic Single-Cycle T-Function & Bit-Reversal**: XORs `roundConst[8*r + i]`, applies the Klimov-Shamir single-cycle 2-adic map `tstep64(x, c) = (x + ((x * x) | c)) mod 2^64` where `(c & 5) == 5` (inverted in `ohqc_origami_permute512_inv` via 64-step 2-adic Hensel lifting), reverses all 64 bits (breaking 2-adic valuation monotonicity between high and low bit positions), rotates left by `laneRot[i]`, and applies the involutive threshold reflection `ohqc_fold1d(x, tau1D[8*r + i])`.
   - **Pairwise Hyperplane Crease**: Applies the involutive conditional swap `(a, b) -> (b, a)` iff `(a + b) mod 2^64 < tauPair[r]` across adjacent lane pairs `(0,1), (2,3), (4,5), (6,7)`.
   - **3-Stage 8-Lane ARX Butterfly**: Mixes stride-1, stride-2, and stride-4 lane pairs via modular addition and XOR-rotations (`{13, 29, 41, 53}`, `{17, 31, 47, 59}`, `{19, 37, 43, 61}`).
2. **`ohqc_origami_derive` Dual-Stream Hybrid PRG**:
   Encodes `(domainTag, seed, ctx)` into a canonical length-prefixed transcript and XORs `SHAKE256("OHQC-v1-SHAKE" || transcript)` with a 256-bit rate `Origami-512` duplex-sponge + bit-reversed counter stream (`blk[4] ^= ctr`, `blk[5] ^= bitrev64(ctr)`), ensuring pseudorandom security holds whenever either `Keccak-f[1600]` or `Origami-512` behaves as an ideal permutation.
3. **`ohqc_origami_aont` Wide-Block Bijection**:
   Derives `(K[0..3], M[0..3])` from `SHAKE256("OHQC-v1-AONT" || paramTag || pkDigest || salt)` and transforms the `k`-byte message (`2`, `3`, or `4` 64-bit words) through an 8-round (`16 B` / `32 B`) or 12-round (`24 B`) balanced/type-1 Feistel network keyed by `Origami-512` with alternating modular addition and XOR round couplings, terminated by masked `ohqc_fold1d` reflections. Flipping any bit of the decoded `RS` payload diffuses across all `k` message bytes prior to `G(m, pkDigest, salt)` derivation.
4. **Strict Canonicality & Dual Blinded FO Verification**:
   - `ohqc{1,3,5}_pk_parse` and `ohqc{1,3,5}_encaps*` reject any public key whose trailing byte has non-zero bits in `unusedMask` (`0xFF << (n & 7)`).
   - `ohqc{1,3,5}_decaps*` checks `canonOk` on `u`, decodes `w = v ⊕ (y * u mod (X^n - 1))` in constant time, unconditionally re-encrypts `(u', v')`, derives per-ciphertext blinding keys `(rho_orig, rho_keccak)` from `(blind_seed, H(ct))`, compares `OrigamiAcc(u, v) == OrigamiAcc(u', v')` and `KeyedSHAKE256Acc(u, v) == KeyedSHAKE256Acc(u', v')` in constant time, and blends `k_real` vs `k_rej` via branchless bitmasks.

---

## Hardware Acceleration & ABI Support

`libohqc` automatically detects CPU instruction extensions and OS vector state (`CPUID` + `XGETBV` on `x86-64`, `getauxval(AT_HWCAP)` / `IsProcessorFeaturePresent` / Apple Silicon crypto baseline on `arm64`):

| Tier | Enum (`ohqc_tier_t`) | Hardware Requirement | Accelerated Kernels |
| :--- | :---: | :--- | :--- |
| **`avx512`** | `OHQC_TIER_AVX512` (`4`) | `x86-64` `AVX-512F/BW/DQ/VL + VPCLMULQDQ + GFNI` + OS ZMM | 512-bit `VPCLMULQDQ` batched 8×8 Karatsuba leaves, `GFNI` Reed–Solomon codecs, AVX-512 `Origami-512` + 8-way transposed ZMM counter squeeze + batched sponge absorb, ZMM `FHT-128`, 8/16-word ZMM support scatter, and `VPTERNLOGQ` `Keccak-f[1600]` |
| **`avx2`** | `OHQC_TIER_AVX2` (`3`) | `x86-64` `SSE4.1 + PCLMULQDQ + AVX2` (`+` optional VEX `VPCLMULQDQ` / VEX `GFNI` / `BMI1`) + OS YMM | 256/128-bit batched 4×4 Karatsuba leaves, `VPSHUFB` / VEX `GFNI` Reed–Solomon codecs, AVX2 `Origami-512` + 4-way transposed YMM counter squeeze + batched sponge absorb, YMM `FHT-128`, 8-word YMM support scatter, and 64-bit `BMI1` `ANDNQ` (or GPR) `Keccak-f[1600]` |
| **`pclmul`** | `OHQC_TIER_PCLMUL` (`2`) | `x86-64` `SSE4.1 + PCLMULQDQ` | 128-bit `PCLMULQDQ` batched 2×2 Karatsuba leaves, `PSHUFB` Reed–Solomon codecs, GPR + `PSHUFB` `Origami-512` + batched sponge/counter, SSE4.1 `FHT-128`, 4-word SSE4.1 support scatter, and 64-bit GPR `Keccak-f[1600]` |
| **`arm64`** | `OHQC_TIER_ARM64` (`5`) | `ARM64` `NEON + PMULL` (`FEAT_PMULL`) | NEON `PMULL`/`PMULL2` batched 2×2 Karatsuba leaves, 64-bit GPR `RBIT` `Origami-512` + batched sponge/counter, NEON `TBL` `GF(2^8)` Reed–Solomon codecs, NEON `int16` `FHT-128`, 4-word NEON support scatter, and 64-bit GPR `EOR+BIC` `Keccak-f[1600]` |
| **`purec`** | `OHQC_TIER_PUREC` (`1`) | All 32-bit & 64-bit Little/Big-Endian CPUs (`x86_64`, `aarch64`, `riscv64`, `s390x` BE, `ppc64le`, `arm`, `i386`, `mips64` BE, `mips` BE, `loongarch64`) | Stride-4 maskless 32×32 carry-less multiplier, pure-64-bit `multiply_high_192`, 4-word unrolled support scatter, constant-time software codecs |

- **Cross-OS & Cross-Assembler Support**: GNU GAS / Clang Integrated Assembler (`ohqc_amd64.S`, `ohqc_arm64.S`) for Linux ELF, macOS Mach-O, BSD, and Windows MinGW-w64 COFF, plus pre-generated Microsoft Visual Studio MASM (`msvc/ohqc_amd64.asm`) and ARMASM64 (`msvc/ohqc_arm64.asm`) sources selected automatically by `CMakeLists.txt`.
- **Zeroization & ELF Hardening**: Every assembly kernel executes with Intel CET `endbr64` (`IBT|SHSTK`) or ARMv8.5-A `bti c` landing pads, non-executable `.note.GNU-stack`, hidden symbol visibility (`libohqc.so` exports strictly `ohqc*` API symbols), and complete vector/GPR epilogue scrubbing before `ret`. Composite C routines scrub all secret buffers via DSE-resistant `ohqc_secure_wipe`, scrub their software call stack, and clobber caller-saved volatile registers (`ohqc_zeroize_test`).

---

## Benchmarks

### 1. Intel Core i7-11700K (`3.60 GHz`, `linux/x86_64`)

Single-core latency in microseconds (`µs/op`, cycle counts at nominal `3.60 GHz` via `./ohqc_test --bench`):

| Operation | `purec` (µs) | `pclmul` (µs) | `avx2` (µs) | `avx512` (µs / cycles) | Speedup (`avx512` vs `purec`) |
| :--- | ---: | ---: | ---: | ---: | :---: |
| **`OHQC-1` KeyGen** | 391.4 | 125.9 | 67.6 | **42.1** (`151,623 cyc`) | 9.3x |
| **`OHQC-1` EncapsPK (`ohqc1_pk_t`)** | 746.8 | 231.1 | 143.0 | **103.6** (`372,886 cyc`) | 7.2x |
| **`OHQC-1` Encaps (raw `pk` bytes)** | 829.4 | 278.1 | 164.2 | **115.6** (`416,147 cyc`) | 7.2x |
| **`OHQC-1` Decaps (`ohqc1_sk_t`)** | 1,300.8 | 443.2 | 283.2 | **216.8** (`780,418 cyc`) | 6.0x |
| **`OHQC-1` DecapsSeed** | 1,690.2 | 564.4 | 353.8 | **260.6** (`938,015 cyc`) | 6.5x |
| **`OHQC-3` KeyGen** | 973.0 | 246.2 | 137.2 | **85.4** (`307,288 cyc`) | 11.4x |
| **`OHQC-3` EncapsPK (`ohqc3_pk_t`)** | 1,946.6 | 455.5 | 298.2 | **215.5** (`775,892 cyc`) | 9.0x |
| **`OHQC-3` Encaps (raw `pk` bytes)** | 2,033.4 | 542.9 | 339.1 | **238.0** (`856,650 cyc`) | 8.5x |
| **`OHQC-3` Decaps (`ohqc3_sk_t`)** | 3,181.5 | 861.3 | 588.6 | **447.6** (`1,611,201 cyc`) | 7.1x |
| **`OHQC-3` DecapsSeed** | 4,164.2 | 1,106.6 | 729.9 | **544.3** (`1,959,533 cyc`) | 7.7x |
| **`OHQC-5` KeyGen** | 2,052.4 | 417.2 | 253.0 | **158.6** (`570,806 cyc`) | 12.9x |
| **`OHQC-5` EncapsPK (`ohqc5_pk_t`)** | 3,911.1 | 800.9 | 543.1 | **393.5** (`1,416,571 cyc`) | 9.9x |
| **`OHQC-5` Encaps (raw `pk` bytes)** | 4,163.8 | 928.7 | 606.8 | **424.6** (`1,528,497 cyc`) | 9.8x |
| **`OHQC-5` Decaps (`ohqc5_sk_t`)** | 6,576.1 | 1,540.5 | 1,034.2 | **789.0** (`2,840,186 cyc`) | 8.3x |
| **`OHQC-5` DecapsSeed** | 8,526.6 | 1,892.9 | 1,279.1 | **950.3** (`3,420,933 cyc`) | 9.0x |
| `PolyMulMod` (`OHQC-1 / 3 / 5`) | 229.6 / 687.7 / 1,548.4 | 17.7 / 53.7 / 133.0 | 13.2 / 39.4 / 100.3 | **10.1 / 30.5 / 79.0** | 19.6x–22.8x |
| `FHT128Decode_OHQC1` | 27.8 | 2.64 | 1.77 | **1.24** (`4,468 cyc`) | 22.4x |
| `RSDecodeCT_OHQC1` | 59.5 | 10.71 | 0.67 | **0.74** (`2,657 cyc`) | 80.6x |
| `OrigamiPermute512` (ns/op) | 582.2 ns | 390.3 ns | 285.7 ns | **263.7 ns** (`949 cyc`) | 2.2x |

### 2. AWS Graviton4 Neoverse-V2 (`c8g.4xlarge`, `linux/aarch64`)

Single-core latency in microseconds (`µs/op`, cycle counts via `./ohqc_test --bench`):

| Operation | `purec` (µs) | `arm64` NEON + PMULL (µs / cycles) | Speedup (`arm64` vs `purec`) |
| :--- | ---: | ---: | :---: |
| **`OHQC-1` KeyGen** | 354.2 | **114.8** (`344,325 cyc`) | 3.1x |
| **`OHQC-1` EncapsPK (`ohqc1_pk_t`)** | 677.1 | **209.3** (`627,782 cyc`) | 3.2x |
| **`OHQC-1` Encaps (raw `pk` bytes)** | 742.9 | **254.3** (`762,775 cyc`) | 2.9x |
| **`OHQC-1` Decaps (`ohqc1_sk_t`)** | 1,218.0 | **406.8** (`1,220,265 cyc`) | 3.0x |
| **`OHQC-1` DecapsSeed** | 1,575.0 | **521.5** (`1,564,444 cyc`) | 3.0x |
| **`OHQC-3` KeyGen** | 860.9 | **236.6** (`709,724 cyc`) | 3.6x |
| **`OHQC-3` EncapsPK (`ohqc3_pk_t`)** | 1,672.8 | **444.0** (`1,332,078 cyc`) | 3.8x |
| **`OHQC-3` Encaps (raw `pk` bytes)** | 1,801.7 | **527.3** (`1,581,899 cyc`) | 3.4x |
| **`OHQC-3` Decaps (`ohqc3_sk_t`)** | 2,873.3 | **842.6** (`2,527,882 cyc`) | 3.4x |
| **`OHQC-3` DecapsSeed** | 3,729.1 | **1,079.5** (`3,238,451 cyc`) | 3.5x |
| **`OHQC-5` KeyGen** | 1,732.9 | **436.5** (`1,309,492 cyc`) | 4.0x |
| **`OHQC-5` EncapsPK (`ohqc5_pk_t`)** | 3,399.0 | **826.4** (`2,479,315 cyc`) | 4.1x |
| **`OHQC-5` Encaps (raw `pk` bytes)** | 3,615.8 | **961.1** (`2,883,306 cyc`) | 3.8x |
| **`OHQC-5` Decaps (`ohqc5_sk_t`)** | 5,759.9 | **1,524.9** (`4,574,618 cyc`) | 3.8x |
| **`OHQC-5` DecapsSeed** | 7,503.6 | **1,956.5** (`5,869,561 cyc`) | 3.8x |
| `PolyMulMod` (`OHQC-1 / 3 / 5`) | 186.3 / 559.2 / 1,273.4 | **23.5 / 71.3 / 178.4** | 7.1x–7.9x |
| `FHT128Decode_OHQC1` | 27.4 | **3.46** (`10,392 cyc`) | 7.9x |
| `RSDecodeCT_OHQC1` | 60.7 | **11.17** (`33,509 cyc`) | 5.4x |
| `OrigamiPermute512` (ns/op) | 672.8 ns | **298.7 ns** (`896 cyc`) | 2.3x |

### 3. Comparison with Upstream NIST HQC Implementations

Head-to-head latency (`KeyGen` / `Encaps` / `DecapsSeed`, in `µs/op`) measured on the same `i7-11700K` and `Graviton4` hosts against the upstream HQC reference (`ref`) and `x86_64/avx256` C implementations:

| Platform / Implementation | Cat 1 (`KeyGen` / `Encaps` / `DecapsSeed`) | Cat 3 (`KeyGen` / `Encaps` / `DecapsSeed`) | Cat 5 (`KeyGen` / `Encaps` / `DecapsSeed`) |
| :--- | :---: | :---: | :---: |
| **`i7-11700K` — Upstream HQC (`ref` C)** | 1,173.8 / 2,296.4 / 4,641.7 | 3,501.1 / 7,047.9 / 14,074.8 | 8,468.7 / 16,907.2 / 33,990.1 |
| **`i7-11700K` — `libohqc` (`purec`)** | 391.4 / 829.4 / 1,690.2 | 973.0 / 2,033.4 / 4,164.2 | 2,052.4 / 4,163.8 / 8,526.6 |
| **`i7-11700K` — `libohqc` (`avx2` / `avx512`)** | 67.6 / 164.2 / 353.8 (`avx2`)<br/>**42.1 / 115.6 / 260.6 (`avx512`)** | 137.2 / 339.1 / 729.9 (`avx2`)<br/>**85.4 / 238.0 / 544.3 (`avx512`)** | 253.0 / 606.8 / 1,279.1 (`avx2`)<br/>**158.6 / 424.6 / 950.3 (`avx512`)** |
| **`i7-11700K` — Upstream HQC (`x86_64/avx256`)** | 17.1 / 34.9 / 85.8 | 41.4 / 81.5 / 190.8 | 83.9 / 168.0 / 381.0 |
| **`Graviton4` — Upstream HQC (`ref` C)** | 1,088.2 / 2,168.9 / 4,375.4 | 3,296.4 / 6,562.9 / 13,162.4 | 8,360.2 / 16,666.6 / 33,423.6 |
| **`Graviton4` — `libohqc` (`arm64` NEON + PMULL)** | **114.8 / 254.3 / 521.5** | **236.6 / 527.3 / 1,079.5** | **436.5 / 961.1 / 1,956.5** |

- **ARM64 & Portable Speedup**: Upstream HQC ships no `ARM64` (`NEON` / `PMULL`) backend (its `src/ref` headers also include x86-specific `<immintrin.h>` unconditionally); on AWS Graviton4, `libohqc` (`arm64`) runs **8.4x–19.2x faster** than upstream HQC (`ref`), while portable `purec` runs **2.7x–4.8x faster** than upstream `ref` on both architectures.
- **Architectural & Hardening Scope on `x86-64`**: Upstream HQC (`x86_64/avx256`) uses single-stream `SHAKE256`, rejection-loop fixed-weight sampling in key generation, unzeroized mutable `.bss` global polynomial buffers (`gf2x.c`, non-reentrant across threads), and implementation-specific KATs that differ between `ref` and `x86_64`. `libohqc` additionally computes dual `SHAKE256 + Origami-512` streams across every seed and vector derivation, `OrigamiAONT` wide-block pre-conditioning, dual blinded FO ciphertext accumulators, division-free constant-time 192-bit sampling with zero rejection loops, thread-safe stack workspaces with verified register and stack zeroization on every call, and bit-identical KATs across all five tiers and endiannesses.

---

## Security Scope & Physical Side-Channel Note

- **QCSD Bit-Security vs. Symmetric Hardening**: `Origami-512`, `OrigamiDerive`, `OrigamiAONT`, and the dual blinded ciphertext accumulators provide symmetric defense-in-depth, coupled XOF stream diversity, all-or-nothing pre-encoding diffusion, and constant-time software hardening inside the Fujisaki–Okamoto transform. They do not increase the asymptotic or concrete bit-security of the underlying quasi-cyclic syndrome-decoding (`QCSD`) problem (`pk -> sk`), which is governed strictly by the code parameters `(n, omega, omega_r, omega_e)`.
- **Physical Power / EM Side Channels**: Constant-time software execution (`ohqc`), unmasked `OrigamiAONT`, and deterministic Fujisaki–Okamoto re-encryption (`EncryptFromSeed` and Reed–Solomon parity generation) defend against remote and co-resident software timing/cache observers, but do not by themselves defeat physical single-trace or multi-trace differential power/electromagnetic (`DPA`/`EMA`) side-channel attacks on HQC-family decoders and re-encryption pipelines (Ueno et al., TCHES 2022; Goy et al., TCHES 2024). Deployments exposed to physical power or EM measurement require dedicated hardware countermeasures or higher-order boolean masking across decoding, AONT evaluation, and deterministic re-encryption.

---

## Cryptanalytic & Algebraic Verification Suite (`analysis/`)

[`everanium/ohqc/analysis/README.md`](https://github.com/everanium/ohqc/blob/main/analysis/README.md) provides reproducible Python, Go, and C verification tools validating the security and algebraic claims of OHQC:
- **Model 2 Decryption Failure Rate (DFR)**: Convolves exact binomial/hypergeometric error weights through duplicated `RM(1,7)` and outer `[n1, k, 2*delta + 1]` Reed-Solomon decoding (`2^-127.9` for `OHQC-1`, `2^-196.4` for `OHQC-3`, `2^-257.0` for `OHQC-5`).
- **Information-Set Decoding (ISD) Work Factors**: Evaluates Prange, Stern/Dumer, BJMM, May-Ozerov, `MAGE-Stern`, `KT17` quantum walks, and Canto-Torres/Sendrier quasi-cyclic DOOM bounds on balanced `(x, y)` (distinguishing proven `sqrt(n)` `ExD` syndrome-shift speedup — `141.3 / 208.9 / 270.6` bits `BJMM-ExD`, `136.3 / 203.3 / 264.8` bits `BJMM-Asym ExD`, `135.0 / 202.3 / 263.9` bits `MAGE-Stern ExD` — and conservative `-log2(n)` `CnD` bounds at `128.6 / 194.9 / 255.9` bits, vs full-cost joint ciphertext `(r1, r2, e)` at `M = 1`).
- **Klimov-Shamir Single-Cycle & 2-Adic Valuation Mixing**: Verifies maximal single-cycle period `2^k` of `x + ((x^2) | c)` when `(c & 5) == 5` and empirical `bitrev64` + `fold1d` 2-adic valuation dispersion (`Delta v_2`).
- **Polynomial Multiplication Overflow Audit**: Confirms zero degree-overflow across full-degree dense polynomials in `GF(2)[X]/(X^n - 1)` across `OHQC-1`, `OHQC-3`, and `OHQC-5`.

---

## Reproduce

### 1. Build & Run Complete Verification Suite (`make`)

```bash
# Build libohqc.a, libohqc.so, ohqc_test, ohqc_zeroize_test and run KATs + PQClean + SUPERCOP + concurrency + zeroization + ELF security gates:
make test

# Run benchmarks (ns/op, cycles/op, ops/s) on the active hardware tier:
make bench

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
   *IEEE Transactions on Information Theory*, vol. 64, no. 5, 2018, and NIST Post-Quantum Cryptography Standardization Selection (2025).

2. **Cryptographic Applications of T-Functions**
   Alexander Klimov, Adi Shamir.
   *Selected Areas in Cryptography (SAC 2003)*, LNCS vol. 3006, pp. 248–261, Springer, 2004.

3. **A Modular Analysis of the Fujisaki-Okamoto Transformation**
   Dennis Hofheinz, Kathrin Hovelmanns, Eike Kiltz.
   *Theory of Cryptography Conference (TCC 2017)*, Part I, LNCS vol. 10677, pp. 341–371, [IACR ePrint 2017/604](https://eprint.iacr.org/2017/604).

4. **SHA-3 Standard: Permutation-Based Hash and Extendable-Output Functions**
   National Institute of Standards and Technology (NIST).
   *Federal Information Processing Standards Publication 202 (FIPS 202)*, August 2015, [doi:10.6028/NIST.FIPS.202](https://doi.org/10.6028/NIST.FIPS.202).

5. **Practical Message-Recovery Attacks on Round 3 HQC and Exhaustive Side-Channel Analyses on FO Re-Encryption**
   Rei Ueno, Keita Xagawa, Yutaro Tanaka, Akira Ito, Junko Takahashi, Naofumi Homma.
   *IACR Transactions on Cryptographic Hardware and Embedded Systems (TCHES 2022)*, Issue 1, pp. 264–298; and Guillaume Goy, Philippe Gaborit, Julien Maillard, Antoine Loiseau, *TCHES 2024*.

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
