#!/usr/bin/env python3
# Copyright (c) 2026 Andrey Kuvshinov
# Dual-licensed under Apache-2.0 OR MIT.
"""Cross-language tier-by-tier KAT parity harness comparing Go (ohqc) and C (ohqc-c)."""

from __future__ import annotations

import os
from pathlib import Path
import platform
import shutil
import subprocess
import sys
import tempfile

C_REPO = Path(__file__).resolve().parent.parent


def _resolve_go_repo() -> Path:
    env_dir = os.environ.get("OHQC_GO_DIR")
    if env_dir:
        return Path(env_dir).resolve()
    names = ["ohqc"]
    derived = C_REPO.name.replace("ohqc-c", "ohqc")
    if derived not in names:
        names.append(derived)
    for name in names:
        candidates = [
            C_REPO / f"../{name}",
            C_REPO / f"../../{name}",
            C_REPO / f"../../go/src/{name}",
            C_REPO / f"../../../go/src/{name}",
            Path.home() / f"go/src/{name}",
        ]
        for cand in candidates:
            resolved = cand.resolve()
            if (resolved / "go.mod").exists():
                return resolved
    return (Path.home() / "go/src/ohqc").resolve()


GO_REPO = _resolve_go_repo()

GO_DUMPER_SRC = r"""package main

import (
	"bytes"
	"crypto/sha256"
	"encoding/binary"
	"encoding/hex"
	"fmt"
	"os"

	"github.com/everanium/ohqc"
)

type kemVec struct {
	level     int
	index     int
	ps        ohqc.ParamSet
	dkSeedHex string
	coinsHex  string
}

var kemVectors = []kemVec{
	{
		1, 0, ohqc.OHQC1,
		"d848685473143a1922e2467bf1ea79144f77f7c41a666be2446875f6c455800f",
		"528d04971565572b81a75a2b783da4f5715df198763935e2409c41671b9d65b7",
	},
	{
		1, 1, ohqc.OHQC1,
		"82b669728595fea794b4a217208a7bf67fd02efb24c51769d92a090d28e0c73c",
		"f91c8083291b7c2100087b1954d6a4a1d181dccd0d31d9a96abdbbb9f937e9e3",
	},
	{
		3, 0, ohqc.OHQC3,
		"32106fe12d3df4ecf128f30eb841f80a0ca7e24b90974d425efc8334b70beefe",
		"8241ccf3d177a33423bf79285d3b690fb87c05d88ddf973a4569fcba8c64c45a5896587a97edbbea",
	},
	{
		3, 1, ohqc.OHQC3,
		"c6052e1bcd00bb57fc5d695094b16ebed29be3d2cb679f53f1bf638e09bcd898",
		"77e45db87a7113bfbc20d17aa25667691fe3011d0abc7f41a751d15ff9d0d484b89a86ef99d2555b",
	},
	{
		5, 0, ohqc.OHQC5,
		"738ced9be9d82c3df843fec91dddb319c02168d674078af10c9dd29ad2eb5bbe",
		"ff052b2dedd9909af2d3d004a8ff4229bbec16253fb51a5a1d7e7fd5f7e735f73bf664121e222be9536a204f089c3c0b",
	},
	{
		5, 1, ohqc.OHQC5,
		"47b3e3994927cee515d9353273575ad25642552e79d5ad4ba038be5b6499b110",
		"b5f6a395571d4d7c7ecfd2b10b24169364d8491ad32e7857cf63314d0116ac074fe9511eabf42c472edb21d50321c4f8",
	},
}

func printHex(label string, b []byte) {
	fmt.Printf("%s=%s\n", label, hex.EncodeToString(b))
}

func mustDecodeHex(s string) []byte {
	b, err := hex.DecodeString(s)
	if err != nil {
		panic(err)
	}
	return b
}

func main() {
	tier := ""
	for _, arg := range os.Args[1:] {
		if arg != "--full" && tier == "" {
			tier = arg
		}
	}
	if tier != "" {
		if tier == "purec" {
			tier = "purego"
		}
		if err := ohqc.SetTier(tier); err != nil {
			fmt.Fprintf(os.Stderr, "Unsupported tier: %s (%v)\n", tier, err)
			os.Exit(2)
		}
	}

	var st [8]uint64
	for i := 0; i < 8; i++ {
		st[i] = 0x0123456789ABCDEF ^ (uint64(i) * 0x9E3779B97F4A7C15)
	}
	ohqc.OrigamiPermute512(&st)
	var stLE [64]byte
	for i := 0; i < 8; i++ {
		binary.LittleEndian.PutUint64(stLE[i*8:(i+1)*8], st[i])
	}
	printHex("OrigamiPermute512", stLE[:])

	var dseed [32]byte
	var dctx [16]byte
	var dout [64]byte
	for i := 0; i < 32; i++ {
		dseed[i] = byte(i)
	}
	for i := 0; i < 16; i++ {
		dctx[i] = byte(100 + i)
	}
	ohqc.OrigamiDerive(dout[:], "OHQC-KAT-DOM", dseed[:], dctx[:])
	printHex("OrigamiDerive64", dout[:])

	for _, v := range kemVectors {
		dkSeed := mustDecodeHex(v.dkSeedHex)
		coins := mustDecodeHex(v.coinsHex)

		pk, dkOut, err := ohqc.KeyGenDerand(v.ps, dkSeed)
		if err != nil {
			panic(err)
		}
		ct, ss, err := ohqc.EncapsDerand(v.ps, pk, coins)
		if err != nil {
			panic(err)
		}
		ssDec, err := ohqc.DecapsFromSeed(v.ps, dkOut, ct)
		if err != nil || !bytes.Equal(ss, ssDec) {
			panic("Go DecapsFromSeed mismatch")
		}

		pkSum := sha256.Sum256(pk)
		ctSum := sha256.Sum256(ct)
		printHex(fmt.Sprintf("OHQC%d_%d_PK_SHA256", v.level, v.index), pkSum[:])
		printHex(fmt.Sprintf("OHQC%d_%d_CT_SHA256", v.level, v.index), ctSum[:])
		printHex(fmt.Sprintf("OHQC%d_%d_SS", v.level, v.index), ss)
	}

	fmt.Printf("_meta_tier=%s\n", ohqc.Tier())
	fmt.Printf("_meta_tier_code=%d\n", ohqc.TierCode())
}
"""


def parse_kv(output: str) -> dict[str, str]:
    res = {}
    for line in output.splitlines():
        line = line.strip()
        if "=" in line:
            k, v = line.split("=", 1)
            res[k] = v
    return res


def check_introspection(label: str, tier: str, go_map: dict[str, str], c_map: dict[str, str]) -> bool:
    exp_go_tier = "purego" if tier == "purec" else tier
    exp_c_tier = tier
    if go_map.get("_meta_tier") != exp_go_tier or c_map.get("_meta_tier") != exp_c_tier:
        print(
            f"FAIL [{label}] Tier introspection mismatch: Go={go_map.get('_meta_tier')} C={c_map.get('_meta_tier')}",
            file=sys.stderr,
        )
        return False
    if "_meta_tier_code" not in go_map or "_meta_tier_code" not in c_map:
        print(f"FAIL [{label}] TierCode missing", file=sys.stderr)
        return False
    if go_map.get("_meta_tier_code") != c_map.get("_meta_tier_code"):
        print(
            f"FAIL [{label}] TierCode mismatch: Go={go_map.get('_meta_tier_code')} C={c_map.get('_meta_tier_code')}",
            file=sys.stderr,
        )
        return False
    return True


def strip_meta(kv: dict[str, str]) -> dict[str, str]:
    return {k: v for k, v in kv.items() if not k.startswith("_meta_")}


def compare_maps(label: str, go_map: dict[str, str], c_map: dict[str, str]) -> bool:
    if set(go_map.keys()) != set(c_map.keys()):
        missing_c = sorted(set(go_map.keys()) - set(c_map.keys()))
        extra_c = sorted(set(c_map.keys()) - set(go_map.keys()))
        print(f"FAIL [{label}] Key set mismatch: missing_in_C={missing_c}, extra_in_C={extra_c}", file=sys.stderr)
        return False
    for k, go_val in go_map.items():
        c_val = c_map.get(k)
        if c_val != go_val:
            print(f"FAIL [{label}] {k}:\n  Go = {go_val[:128]}\n  C  = {(c_val or '')[:128]}", file=sys.stderr)
            return False
    return True


def main() -> int:
    if not GO_REPO.exists():
        print(f"SKIP: Go reference repo {GO_REPO} not found.")
        return 0

    full_mode = "--full" in sys.argv[1:]
    full_args = ["--full"] if full_mode else []

    go_runs: dict[str, dict[str, str]] = {}
    c_runs: dict[str, dict[str, str]] = {}

    host_mach = platform.machine().lower()
    is_arm64_host = host_mach in ("aarch64", "arm64")
    is_x86_host = host_mach in ("x86_64", "amd64")

    with tempfile.TemporaryDirectory() as tmpdir:
        tmp = Path(tmpdir)
        make_cmd = ["make", "-C", str(C_REPO)]
        if not sys.platform.startswith(("win", "cygwin", "msys")) and "MSYSTEM" not in os.environ:
            make_cmd.append("OS_LIBS=")
        make_cmd.append("ohqc_test")
        subprocess.run(make_cmd, check=True)
        c_bin_native = C_REPO / "ohqc_test"

        go_mod_dir = tmp / "godump"
        go_mod_dir.mkdir()
        (go_mod_dir / "go.mod").write_text(
            f"module godump\n\ngo 1.24\n\n"
            f"require github.com/everanium/ohqc v0.1.2\n\n"
            f"replace github.com/everanium/ohqc => {GO_REPO}\n",
            encoding="utf-8",
        )
        if (GO_REPO / "go.sum").exists():
            shutil.copy(GO_REPO / "go.sum", go_mod_dir / "go.sum")
        (go_mod_dir / "main.go").write_text(GO_DUMPER_SRC, encoding="utf-8")

        subprocess.run(["go", "mod", "tidy"], cwd=go_mod_dir, check=True)
        go_bin_native = tmp / "godump_native"
        subprocess.run(["go", "build", "-o", str(go_bin_native), "."], cwd=go_mod_dir, check=True)

        if is_arm64_host:
            native_arch = "aarch64"
            native_tiers = ["purec", "arm64"]
        elif is_x86_host:
            native_arch = "x86_64"
            native_tiers = ["purec", "pclmul", "avx2", "avx512"]
        else:
            native_arch = host_mach
            native_tiers = ["purec"]

        for tier in native_tiers:
            c_proc = subprocess.run([str(c_bin_native), "--dump-kat", tier, *full_args], capture_output=True, text=True)
            if c_proc.returncode == 2:
                print(f"SKIP tier {tier} (not supported on current CPU)")
                continue
            assert c_proc.returncode == 0, c_proc.stderr
            go_proc = subprocess.run([str(go_bin_native), tier, *full_args], capture_output=True, text=True, check=True)

            c_raw = parse_kv(c_proc.stdout)
            go_raw = parse_kv(go_proc.stdout)
            if not check_introspection(f"{native_arch}/{tier}", tier, go_raw, c_raw):
                return 1
            c_map = strip_meta(c_raw)
            go_map = strip_meta(go_raw)
            if not compare_maps(f"{native_arch}/{tier}", go_map, c_map):
                return 1
            go_label = f"{native_arch}/{'purego' if tier == 'purec' else tier}"
            c_label = f"{native_arch}/{tier}"
            go_runs[go_label] = go_map
            c_runs[c_label] = c_map
            print(f"PASS [{native_arch:7s} tier={tier:8s}]: {len(go_map)} KAT vectors + introspection checks 100% identical")

            if is_x86_host and tier == "avx2":
                env_base = dict(os.environ, OHQC_DISABLE_AVX2_SUBFEAT="1")
                c_base = subprocess.run(
                    [str(c_bin_native), "--dump-kat", "avx2", *full_args],
                    env=env_base, capture_output=True, text=True, check=True,
                )
                c_base_map = strip_meta(parse_kv(c_base.stdout))
                if not compare_maps("x86_64/avx2_baseline", go_map, c_base_map):
                    return 1
                c_runs["x86_64/avx2_base"] = c_base_map
                print(f"PASS [x86_64  tier=avx2_base]: {len(c_base_map)} KAT vectors 100% identical")

        c_srcs = [
            "constants.c", "cpu.c", "cpu_amd64.c", "cpu_arm64.c", "cpu_other.c",
            "ohqc_purec.c", "ohqc_amd64.c", "ohqc_arm64.c", "ohqc_other.c",
            "ohqc_test.c",
        ]

        if not is_arm64_host and shutil.which("aarch64-linux-gnu-gcc") and shutil.which("qemu-aarch64-static"):
            c_bin_arm64 = tmp / "ohqc_test_arm64"
            subprocess.run(
                [
                    "aarch64-linux-gnu-gcc", "-std=c99", "-O3", "-march=armv8-a+crypto", "-pthread", "-static",
                    "-I", str(C_REPO),
                    *[str(C_REPO / s) for s in c_srcs],
                    str(C_REPO / "ohqc_arm64.S"),
                    "-o", str(c_bin_arm64),
                ],
                check=True,
            )
            go_bin_arm64 = tmp / "godump_arm64"
            env = dict(os.environ, GOOS="linux", GOARCH="arm64", CGO_ENABLED="0")
            subprocess.run(["go", "build", "-o", str(go_bin_arm64), "."], cwd=go_mod_dir, env=env, check=True)

            for tier in ["purec", "arm64"]:
                c_proc = subprocess.run(
                    ["qemu-aarch64-static", "-cpu", "max", str(c_bin_arm64), "--dump-kat", tier],
                    capture_output=True, text=True, check=True,
                )
                go_proc = subprocess.run(
                    ["qemu-aarch64-static", "-cpu", "max", str(go_bin_arm64), tier],
                    capture_output=True, text=True, check=True,
                )
                c_raw = parse_kv(c_proc.stdout)
                go_raw = parse_kv(go_proc.stdout)
                if not check_introspection(f"aarch64/{tier}", tier, go_raw, c_raw):
                    return 1
                c_map = strip_meta(c_raw)
                go_map = strip_meta(go_raw)
                if not compare_maps(f"aarch64/{tier}", go_map, c_map):
                    return 1
                go_label = f"aarch64/{'purego' if tier == 'purec' else tier}"
                c_label = f"aarch64/{tier}"
                go_runs[go_label] = go_map
                c_runs[c_label] = c_map
                print(f"PASS [aarch64 tier={tier:8s}]: {len(go_map)} KAT vectors + introspection checks 100% identical")

        s390x_cc = None
        if shutil.which("s390x-linux-gnu-gcc"):
            s390x_cc = ["s390x-linux-gnu-gcc", "-std=c99", "-O2", "-pthread", "-static"]
        elif shutil.which("zig"):
            s390x_cc = ["zig", "cc", "-target", "s390x-linux-musl", "-std=c99", "-O2", "-pthread", "-static"]

        if s390x_cc is not None and shutil.which("qemu-s390x-static"):
            c_bin_s390x = tmp / "ohqc_test_s390x"
            subprocess.run(
                [
                    *s390x_cc, "-I", str(C_REPO),
                    *[str(C_REPO / s) for s in c_srcs],
                    "-o", str(c_bin_s390x),
                ],
                check=True,
            )
            go_bin_s390x = tmp / "godump_s390x"
            env = dict(os.environ, GOOS="linux", GOARCH="s390x", CGO_ENABLED="0")
            subprocess.run(["go", "build", "-o", str(go_bin_s390x), "."], cwd=go_mod_dir, env=env, check=True)

            c_proc = subprocess.run(
                ["qemu-s390x-static", str(c_bin_s390x), "--dump-kat", "purec"],
                capture_output=True, text=True, check=True,
            )
            go_proc = subprocess.run(
                ["qemu-s390x-static", str(go_bin_s390x), "purec"],
                capture_output=True, text=True, check=True,
            )
            c_raw = parse_kv(c_proc.stdout)
            go_raw = parse_kv(go_proc.stdout)
            if not check_introspection("s390x/purec", "purec", go_raw, c_raw):
                return 1
            c_map = strip_meta(c_raw)
            go_map = strip_meta(go_raw)
            if not compare_maps("s390x/purec", go_map, c_map):
                return 1
            go_runs["s390x/purego"] = go_map
            c_runs["s390x/purec"] = c_map
            print(f"PASS [s390x   tier=purec   ]: {len(go_map)} KAT vectors + introspection checks 100% identical (Big-Endian)")

    print("\n--- Cross-Language Cartesian Product Matrix Check: Go[tier_A] x C[tier_B] ---")
    pairs_checked = 0
    for go_label, go_map in go_runs.items():
        for c_label, c_map in c_runs.items():
            if not compare_maps(f"Matrix Go[{go_label}] <-> C[{c_label}]", go_map, c_map):
                return 1
            pairs_checked += 1
            print(f"PASS Matrix Pair [{pairs_checked:2d}]: Go[{go_label:16s}] <-> C[{c_label:16s}] ({len(go_map)} KAT vectors)")

    print(
        f"\nALL CROSS-LANGUAGE GO <-> C KAT CHECKS PASSED "
        f"({len(go_runs)} Go tiers x {len(c_runs)} C tiers = {pairs_checked} matrix pairs)."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
