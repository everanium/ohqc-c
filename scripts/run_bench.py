#!/usr/bin/env python3
# Copyright (c) 2026 Andrey Kuvshinov
# Dual-licensed under Apache-2.0 OR MIT.

"""Runs ./ohqc_test --bench across all supported hardware tiers and prints a Markdown summary table."""

from __future__ import annotations

import os
import platform
import re
import subprocess
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
LINE_RE = re.compile(
    r"^\s*([A-Za-z0-9_-]+)\s*:\s*([0-9.]+)\s*ns/op\s*\|\s*([0-9.]+)\s*cycles/op[^|]*\|\s*([0-9.]+)\s*ops/s"
)
TIER_RE = re.compile(r"^Benchmarking OHQC v\S+\s+\[active tier:\s*([^\]]+)\]")


def default_tiers() -> list[str]:
    machine = platform.machine().lower()
    if machine in ("x86_64", "amd64"):
        return ["purec", "pclmul", "avx2", "avx512"]
    if machine in ("aarch64", "arm64"):
        return ["purec", "arm64"]
    return ["purec"]


def main() -> int:
    tiers = sys.argv[1:] if len(sys.argv) > 1 else default_tiers()
    make_cmd = ["make", "-C", str(REPO_ROOT)]
    if not sys.platform.startswith(("win", "cygwin", "msys")) and "MSYSTEM" not in os.environ:
        make_cmd.append("OS_LIBS=")
    make_cmd.append("ohqc_test")
    subprocess.run(make_cmd, check=True)
    test_bin = REPO_ROOT / "ohqc_test"

    order: list[str] = []
    results: dict[str, dict[str, tuple[float, float, float]]] = {}
    active_tiers: list[str] = []

    for tier in tiers:
        env = dict(os.environ, OHQC_FORCE_TIER=tier)
        proc = subprocess.run([str(test_bin), "--bench", tier], env=env, capture_output=True, text=True)
        if proc.returncode != 0:
            print(f"# Skipping tier {tier} (exit={proc.returncode})", file=sys.stderr)
            continue
        out = proc.stdout
        detected = None
        for line in out.splitlines():
            m_tier = TIER_RE.match(line.strip())
            if m_tier:
                detected = m_tier.group(1).strip()
                break
        if detected != tier:
            print(f"# Skipping tier {tier} (active={detected})", file=sys.stderr)
            continue

        active_tiers.append(tier)
        results[tier] = {}
        print(f"# Completed benchmark for tier: {tier}", file=sys.stderr)
        for line in out.splitlines():
            m = LINE_RE.match(line)
            if m:
                op = m.group(1)
                ns_op = float(m.group(2))
                cyc_op = float(m.group(3))
                ops_s = float(m.group(4))
                if op not in order:
                    order.append(op)
                results[tier][op] = (ns_op, cyc_op, ops_s)

    if not active_tiers:
        print("No supported tiers were benchmarked.", file=sys.stderr)
        return 1

    header = "| Operation | " + " | ".join(f"`{t}` (ns/op / cycles)" for t in active_tiers) + " |"
    sep = "|---|" + "|".join("---:" for _ in active_tiers) + "|"
    print(header)
    print(sep)
    for op in order:
        cells = []
        for t in active_tiers:
            if op in results[t]:
                ns_op, cyc_op, _ = results[t][op]
                cells.append(f"{ns_op:.1f} ns ({cyc_op:.0f} cyc)")
            else:
                cells.append("-")
        print(f"| `{op}` | " + " | ".join(cells) + " |")

    return 0


if __name__ == "__main__":
    sys.exit(main())
