/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#ifndef OHQC_ASM_ABI_H
#define OHQC_ASM_ABI_H

#if defined(__APPLE__)
#define OHQC_SYM(name) _##name
#else
#define OHQC_SYM(name) name
#endif

#if defined(__APPLE__) && (defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64))
#define OHQC_ASM_SEP %%
#else
#define OHQC_ASM_SEP ;
#endif

#if defined(__x86_64__) || defined(_M_X64)
#define OHQC_CET_BTI_LANDING .byte 0xf3, 0x0f, 0x1e, 0xfa OHQC_ASM_SEP
#elif defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64)
#define OHQC_CET_BTI_LANDING hint #34 OHQC_ASM_SEP
#else
#define OHQC_CET_BTI_LANDING
#endif

#if defined(__ELF__)
#define OHQC_FUNC_START(name) \
    .globl OHQC_SYM(name) OHQC_ASM_SEP \
    .hidden OHQC_SYM(name) OHQC_ASM_SEP \
    .type OHQC_SYM(name), %function OHQC_ASM_SEP \
    .p2align 4 OHQC_ASM_SEP \
OHQC_SYM(name): OHQC_ASM_SEP \
    OHQC_CET_BTI_LANDING

#define OHQC_FUNC_END(name) \
    .size OHQC_SYM(name), .-OHQC_SYM(name)
#elif defined(__APPLE__)
#define OHQC_FUNC_START(name) \
    .globl OHQC_SYM(name) OHQC_ASM_SEP \
    .private_extern OHQC_SYM(name) OHQC_ASM_SEP \
    .p2align 4 OHQC_ASM_SEP \
OHQC_SYM(name): OHQC_ASM_SEP \
    OHQC_CET_BTI_LANDING

#define OHQC_FUNC_END(name)
#else
#define OHQC_FUNC_START(name) \
    .globl OHQC_SYM(name) OHQC_ASM_SEP \
    .p2align 4 OHQC_ASM_SEP \
OHQC_SYM(name): OHQC_ASM_SEP \
    OHQC_CET_BTI_LANDING

#define OHQC_FUNC_END(name)
#endif

#if defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64)
#if defined(__APPLE__)
#define OHQC_ARM64_ADR(reg, sym) \
    adrp reg, OHQC_SYM(sym)@PAGE OHQC_ASM_SEP \
    add reg, reg, OHQC_SYM(sym)@PAGEOFF
#else
#define OHQC_ARM64_ADR(reg, sym) \
    adrp reg, OHQC_SYM(sym) OHQC_ASM_SEP \
    add reg, reg, :lo12:OHQC_SYM(sym)
#endif
#endif

#endif /* OHQC_ASM_ABI_H */
