#!/usr/bin/env python3
# Copyright (c) 2026 Andrey Kuvshinov
# Dual-licensed under Apache-2.0 OR MIT.
"""
Self-contained generator for Microsoft MASM (msvc/ohqc_amd64.asm) and
ARMASM64 (msvc/ohqc_arm64.asm) assembly files directly from the C
repository's GNU GAS (ohqc_amd64.S and ohqc_arm64.S) sources.
"""

from __future__ import annotations

from pathlib import Path
import re
import sys

C_REPO = Path(__file__).resolve().parent.parent

MASM_MNEMONIC_MAP = {
    "movabsq": "mov",
    "movl": "mov",
    "movw": "mov",
    "movb": "mov",
    "movzbl": "movzx",
    "movzwl": "movzx",
    "xorq": "xor",
    "xorl": "xor",
    "xorb": "xor",
    "addq": "add",
    "addl": "add",
    "subq": "sub",
    "subl": "sub",
    "cmpq": "cmp",
    "cmpl": "cmp",
    "sbbq": "sbb",
    "imulq": "imul",
    "notq": "not",
    "notl": "not",
    "rolq": "rol",
    "andnq": "andn",
    "testq": "test",
    "testl": "test",
    "andq": "and",
    "andl": "and",
    "orq": "or",
    "orl": "or",
    "shrq": "shr",
    "shrl": "shr",
    "shlq": "shl",
    "shll": "shl",
    "leaq": "lea",
    "decq": "dec",
    "incq": "inc",
    "negq": "neg",
    "popcntq": "popcnt",
    "cmovneq": "cmovne",
    "retq": "ret",
}

BRANCH_MNEMONICS = {
    "jz", "jnz", "je", "jne", "jmp",
    "jb", "jae", "jbe", "ja",
    "jl", "jge", "jle", "jg",
    "jc", "jnc", "js", "jns",
}


def strip_c_comments(text: str) -> str:
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    out = []
    for line in text.splitlines():
        if "//" in line:
            line = line.split("//", 1)[0]
        out.append(line)
    return "\n".join(out)


def expand_gas_macros(text: str) -> str:
    macros: dict[str, tuple[list[str], list[str]]] = {}

    def _collect(m: re.Match[str]) -> str:
        name = m.group(1)
        raw_params = m.group(2).strip()
        params = [p.strip() for p in re.split(r"[\s,]+", raw_params) if p.strip()]
        body_lines = [ln for ln in m.group(3).splitlines() if ln.strip()]
        macros[name] = (params, body_lines)
        return ""

    stripped = re.sub(
        r"^\s*\.macro\s+(\w+)\s*([^\n]*)\n(.*?)^\s*\.endm\b",
        _collect,
        text,
        flags=re.M | re.S,
    )
    if not macros:
        return stripped
    out: list[str] = []
    for line in stripped.splitlines():
        s = line.strip()
        if s and not s.startswith(("#", ".")) and not s.endswith(":"):
            parts = s.split(None, 1)
            if parts[0] in macros:
                params, body_lines = macros[parts[0]]
                args = [a.strip() for a in parts[1].split(",")] if len(parts) > 1 else []
                assert len(args) == len(params), (
                    f"Macro {parts[0]} expected {len(params)} args, got {len(args)}: {s}"
                )
                for bline in body_lines:
                    expanded = bline
                    for p_name, a_val in zip(params, args):
                        expanded = re.sub(rf"\\{re.escape(p_name)}\b", a_val, expanded)
                    out.append(expanded)
                continue
        out.append(line)
    return "\n".join(out)


def split_operands(s: str) -> list[str]:
    out = []
    cur = []
    depth = 0
    for ch in s:
        if ch in "([{":
            depth += 1
        elif ch in ")]}":
            depth -= 1
        if ch == "," and depth == 0:
            out.append("".join(cur).strip())
            cur = []
        else:
            cur.append(ch)
    if cur:
        out.append("".join(cur).strip())
    return out


def eval_win64_lines(body: str) -> list[str]:
    """Extracts the lines active when _WIN64 is defined."""
    out = []
    state = "BOTH"  # BOTH, NOT_WIN64, WIN64
    for raw in body.splitlines():
        s = raw.strip()
        if not s:
            continue
        if s in ("#if !defined(_WIN64)", "#ifndef _WIN64"):
            state = "NOT_WIN64"
            continue
        if s in ("#if defined(_WIN64)", "#ifdef _WIN64"):
            state = "WIN64"
            continue
        if s == "#else":
            state = "WIN64" if state == "NOT_WIN64" else "NOT_WIN64"
            continue
        if s.startswith("#endif"):
            state = "BOTH"
            continue
        if state in ("BOTH", "WIN64"):
            out.append(s)
    return out


def infer_mem_ptr_prefix(mnem: str, ops: list[str]) -> str:
    if mnem == "leaq":
        return ""
    if mnem in ("movzbl", "xorb", "movb", "vpextrb", "setne", "setbe", "sete"):
        return "BYTE PTR "
    if mnem in ("kmovw", "movw", "movzwl"):
        return "WORD PTR "
    if mnem in (
        "movq", "vmovq", "kmovq", "xorq", "addq", "subq", "cmpq", "sbbq",
        "imulq", "notq", "rolq", "testq", "andq", "orq", "shrq", "shlq",
        "decq", "incq", "negq", "popcntq", "cmovneq",
        "pextrq", "pinsrq", "vpbroadcastq",
    ):
        return "QWORD PTR "
    if mnem in (
        "movl", "xorl", "addl", "subl", "cmpl", "notl", "testl",
        "andl", "orl", "shrl", "shll", "movd", "vmovd", "vpbroadcastd",
    ):
        return "DWORD PTR "
    if mnem in (
        "vinserti128",
        "vextracti128",
        "vinserti32x4",
        "vextracti32x4",
        "vbroadcasti128",
        "vbroadcasti32x4",
    ):
        return "XMMWORD PTR "
    if mnem in ("vinserti64x4", "vextracti64x4"):
        return "YMMWORD PTR "
    joined = " ".join(ops)
    if "%zmm" in joined:
        return "ZMMWORD PTR "
    if "%ymm" in joined:
        return "YMMWORD PTR "
    return "XMMWORD PTR "


def format_masm_imm(val: int) -> str:
    if val < 0:
        return str(val)
    if val > 0x7FFFFFFF:
        hx = f"{val:X}"
        if hx[0] in "ABCDEF":
            hx = "0" + hx
        return f"{hx}h"
    return str(val)


def convert_att_op_to_masm(op: str, ptr_prefix: str) -> str:
    op = op.strip()
    if op.startswith("$"):
        val = int(op[1:], 0)
        return format_masm_imm(val)
    if op.startswith("%"):
        return re.sub(r"%(\w+)", r"\1", op)
    m_lrip = re.match(r"^(?:(-?\d+)\+)?\.L(\w+)\(%rip\)$", op)
    if m_lrip:
        disp, sym = m_lrip.group(1), m_lrip.group(2)
        if disp and int(disp) != 0:
            return f"{ptr_prefix}[{sym} + {disp}]"
        return f"{ptr_prefix}[{sym}]"
    m_sym = re.match(r"^(?:(-?\d+)\+)?OHQC_SYM\((\w+)\)\(%rip\)$", op)
    if m_sym:
        disp, sym = m_sym.group(1), m_sym.group(2)
        if disp and int(disp) != 0:
            return f"{ptr_prefix}[{sym} + {disp}]"
        return f"{ptr_prefix}[{sym}]"
    m_mem = re.match(r"^(-?\d+)?\(%(\w+)(?:,\s*%(\w+)(?:,\s*(\d+))?)?\)(?:\{%(k\d+)\})?$", op)
    if m_mem:
        disp, base, idx, scale, kmask = (
            m_mem.group(1), m_mem.group(2), m_mem.group(3), m_mem.group(4), m_mem.group(5)
        )
        expr = base
        if idx:
            if scale and int(scale) != 1:
                expr += f" + {idx}*{scale}"
            else:
                expr += f" + {idx}"
        if disp and (int(disp) != 0 or (base == "rsp" and not idx)):
            dval = int(disp)
            if dval < 0:
                expr += f" - {-dval}"
            else:
                expr += f" + {dval}"
        suffix = f"{{{kmask}}}" if kmask else ""
        return f"{ptr_prefix}[{expr}]{suffix}"
    return op


def format_masm_qword_hex(val: int) -> str:
    hx = f"{val & 0xFFFFFFFFFFFFFFFF:016X}"
    if hx[0] in "ABCDEF":
        hx = "0" + hx
    return f"{hx}h"


def extract_rodata_blocks(text: str) -> list[tuple[str, list[list[int]]]]:
    pre_text = text.split("\n.text", 1)[0] if "\n.text" in text else ""
    blocks: list[tuple[str, list[list[int]]]] = []
    cur_sym = None
    cur_rows: list[list[int]] = []
    for raw in pre_text.splitlines():
        s = raw.strip()
        m_lbl = re.match(r"^\.L(\w+):$", s)
        if m_lbl:
            if cur_sym and cur_rows:
                blocks.append((cur_sym, cur_rows))
            cur_sym = m_lbl.group(1)
            cur_rows = []
            continue
        if cur_sym and s.startswith(".quad "):
            vals = [int(x.strip(), 0) for x in s[len(".quad "):].split(",")]
            cur_rows.append(vals)
    if cur_sym and cur_rows:
        blocks.append((cur_sym, cur_rows))
    return blocks


def translate_s_to_masm(s_filename: str, msvc_filename: str, check_only: bool = False) -> None:
    s_path = C_REPO / s_filename
    if not s_path.exists():
        return
    text = expand_gas_macros(strip_c_comments(s_path.read_text(encoding="utf-8")))
    rodata_blocks = extract_rodata_blocks(text)
    funcs = re.findall(
        r"OHQC_FUNC_START\((\w+)\)\s*(.*?)OHQC_FUNC_END\(\1\)",
        text,
        re.S,
    )

    masm_lines = [
        "; Copyright (c) 2026 Andrey Kuvshinov",
        "; SPDX-License-Identifier: Apache-2.0 OR MIT",
        "",
    ]
    if rodata_blocks:
        masm_lines.append("_RDATA SEGMENT READONLY ALIGN(64) 'CONST'")
        for sym, rows in rodata_blocks:
            for r_idx, row in enumerate(rows):
                dq_vals = ", ".join(format_masm_qword_hex(v) for v in row)
                if r_idx == 0:
                    masm_lines.append(f"{sym} dq {dq_vals}")
                else:
                    masm_lines.append(f"    dq {dq_vals}")
        masm_lines.extend(["_RDATA ENDS", ""])

    masm_lines.extend([
        ".code",
        "",
    ])

    for fname, body in funcs:
        win_lines = eval_win64_lines(body)
        masm_lines.extend([
            f"PUBLIC {fname}",
            "ALIGN 16",
            f"{fname} PROC",
            "    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64",
        ])
        for line in win_lines:
            if line.endswith(":"):
                lbl = line[:-1].strip()
                if lbl.startswith(".L"):
                    lbl = lbl[2:]
                masm_lines.append(f"{lbl}:")
                continue
            parts = line.split(None, 1)
            mnem = parts[0]
            if len(parts) == 1:
                masm_mnem = MASM_MNEMONIC_MAP.get(mnem, mnem)
                masm_lines.append(f"    {masm_mnem}")
                continue
            ops_att = split_operands(parts[1])
            if mnem in BRANCH_MNEMONICS:
                target = ops_att[0]
                if target.startswith(".L"):
                    target = target[2:]
                masm_lines.append(f"    {mnem} {target}")
                continue
            ptr_prefix = infer_mem_ptr_prefix(mnem, ops_att)
            if mnem == "movq":
                masm_mnem = "movq" if any("%xmm" in o for o in ops_att) else "mov"
            else:
                masm_mnem = MASM_MNEMONIC_MAP.get(mnem, mnem)

            # In AT&T syntax, 4-operand immediate SIMD instructions have the immediate FIRST:
            #   mnem $imm, src2, src1, dst  ->  MASM: mnem dst, src1, src2, imm
            #   vpcmpuq $imm, src2, src1, dst_k -> MASM: vpcmpuq dst_k, src1, src2, imm
            # Reversing all operands handles 2, 3, and 4-operand AT&T instructions uniformly!
            ops_masm = [convert_att_op_to_masm(o, ptr_prefix) for o in reversed(ops_att)]
            masm_lines.append(f"    {masm_mnem} {', '.join(ops_masm)}")

        masm_lines.extend([
            f"{fname} ENDP",
            "",
        ])

    masm_lines.append("END")
    masm_lines.append("")
    content = "\n".join(masm_lines)
    out_path = C_REPO / "msvc" / msvc_filename
    if check_only:
        assert out_path.exists() and out_path.read_text(encoding="utf-8") == content, (
            f"msvc/{msvc_filename} is out of sync with {s_filename}"
        )
    else:
        out_path.write_text(content, encoding="utf-8")


def translate_arm64_s_to_armasm(s_filename: str, msvc_filename: str, check_only: bool = False) -> None:
    s_path = C_REPO / s_filename
    if not s_path.exists():
        return
    text = expand_gas_macros(strip_c_comments(s_path.read_text(encoding="utf-8")))
    funcs = re.findall(
        r"OHQC_FUNC_START\((\w+)\)\s*(.*?)OHQC_FUNC_END\(\1\)",
        text,
        re.S,
    )

    armasm_lines = [
        "; Copyright (c) 2026 Andrey Kuvshinov",
        "; SPDX-License-Identifier: Apache-2.0 OR MIT",
        "",
        "    AREA |.text|, CODE, READONLY, ALIGN=4",
        "",
    ]

    for fname, body in funcs:
        armasm_lines.extend([
            f"    EXPORT {fname}",
            f"{fname} PROC",
            "    hint #34 ; bti c",
        ])
        for raw in body.splitlines():
            s = raw.strip()
            if not s or s.startswith("#"):
                continue
            if s.endswith(":"):
                lbl = s[:-1].strip()
                if lbl.startswith(".L"):
                    lbl = lbl[2:]
                armasm_lines.append(f"{lbl}:")
                continue
            m_adr = re.match(r"^OHQC_ARM64_ADR\((x\d+),\s*(\w+)\)$", s)
            if m_adr:
                reg, sym = m_adr.group(1), m_adr.group(2)
                armasm_lines.append(f"    adrp {reg}, {sym}")
                armasm_lines.append(f"    add {reg}, {reg}, {sym}")
                continue
            s_conv = re.sub(r"\.L(\w+)", r"\1", s)
            armasm_lines.append(f"    {s_conv}")
        armasm_lines.extend([
            "    ENDP",
            "",
        ])

    armasm_lines.append("    END")
    armasm_lines.append("")
    content = "\n".join(armasm_lines)
    out_path = C_REPO / "msvc" / msvc_filename
    if check_only:
        assert out_path.exists() and out_path.read_text(encoding="utf-8") == content, (
            f"msvc/{msvc_filename} is out of sync with {s_filename}"
        )
    else:
        out_path.write_text(content, encoding="utf-8")


def main() -> int:
    check_only = "--check" in sys.argv[1:]
    (C_REPO / "msvc").mkdir(parents=True, exist_ok=True)
    translate_s_to_masm("ohqc_amd64.S", "ohqc_amd64.asm", check_only=check_only)
    translate_arm64_s_to_armasm("ohqc_arm64.S", "ohqc_arm64.asm", check_only=check_only)
    if check_only:
        print("OK: All MSVC (msvc/ohqc_*.asm) assembly files are in sync with .S sources.")
    else:
        print("OK: Generated all MSVC (msvc/ohqc_*.asm) assembly files from .S sources.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
