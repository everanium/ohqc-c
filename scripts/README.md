## OHQC Auxiliary Scripts

Standalone verification, benchmarking, and assembly code-generation scripts for `ohqc-c`.

## Tools

### 1. `verify_cross_kat.py`

Cross-language tier-by-tier and full Cartesian product (Go tier_A x C tier_B) KAT parity harness comparing Go (`ohqc`) and C (`ohqc-c`) across `OrigamiPermute512`, `OrigamiDerive`, OHQC-1, OHQC-3, and OHQC-5 deterministic key generation, encapsulation, Soft-Margin GMD-RS decapsulation, and runtime tier introspection across all execution tiers (`purego` <-> `purec`, `pclmul`, `avx2`, `avx512` on x86-64, `purec` and `arm64` under `qemu-aarch64-static -cpu max`, and Big-Endian s390x under `qemu-s390x-static`), asserting 100% bit-for-bit equality. Resolves the Go repository via `OHQC_GO_DIR` or adjacent relative paths (`../ohqc`).

```bash
python3 scripts/verify_cross_kat.py
OHQC_GO_DIR=/path/to/ohqc python3 scripts/verify_cross_kat.py --full
```

### 2. `run_bench.py`

Automated multi-tier benchmark runner executing `./ohqc_test --bench` across all supported hardware dispatch tiers on the current host (`purec`, `pclmul`, `avx2`, `avx512` on x86-64; `purec`, `arm64` on aarch64) and printing a consolidated Markdown table with latency (ns/op) and cycle counts (cycles/op).

```bash
python3 scripts/run_bench.py
```

### 3. `gen_msvc_asm.py`

Self-contained generator for Microsoft MASM (`ml64.exe` / `llvm-ml`, `msvc/ohqc_amd64.asm`) and ARMASM64 (`armasm64.exe`, `msvc/ohqc_arm64.asm`) assembly files directly from GNU GAS (`ohqc_amd64.S` and `ohqc_arm64.S`) sources. Supports `--check` to verify zero drift between `.S` and `msvc/*.asm`.

```bash
python3 scripts/gen_msvc_asm.py
python3 scripts/gen_msvc_asm.py --check
```

### 4. `audit_asm_epilogues.py`

Static and disassembly (`objdump -d`) auditor for GNU GAS (`ohqc_amd64.S`, `ohqc_arm64.S`), Microsoft MASM / ARMASM64 (`msvc/ohqc_amd64.asm`, `msvc/ohqc_arm64.asm`), and compiled object files (`.o` / `.obj`). Verifies:
- Zero-byte stack frames on SysV x86-64 (37 kernels) and AAPCS64 ARM64 (12 kernels)
- 100% epilogue vector (XMM / YMM / ZMM / V0..V31), opmask (`k1`..`k7`), and volatile GPR zeroization strictly before `vzeroupper` and `ret`
- Zero `0x62` EVEX prefixes in non-`avx512` (`avx2`, `sse41`, `ssse3`, `pclmul`) object symbols across SysV, `_WIN64`, and MASM COFF
- Zero legacy-SSE instructions inside VEX/EVEX functions
- Windows x64 (`_WIN64`) non-volatile register (XMM6..XMM15, RSI, RDI) save/restore and stack-slot wiping
- ARM64 AAPCS64 (V8..V15, X18..X30) callee-saved register preservation, anti-ping-pong GPR purity, and `bti c` / `endbr64` landing pads

```bash
python3 scripts/audit_asm_epilogues.py
```
