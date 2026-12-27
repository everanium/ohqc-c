/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#if !defined(OHQC_PUREC_ONLY) && !defined(OHQC_FORCE_PORTABLE) && \
    (defined(__x86_64__) || defined(_M_X64))
#include "asm_abi.h"

#if defined(__ELF__)
.section .rodata,"a",%progbits
#elif defined(__APPLE__)
.const_data
#else
.section .rdata,"dr"
#endif
.p2align 6
.Lrs_gfni_consts:
    .quad 0x1aff5533110f0503, 0x5f3513f8a196722e
    .quad 0xf7a49573d84838e1, 0xe5aa66221e0a0602
    .quad 0x6a26eb5937e45c34, 0x5331e6ab9070d9be
    .quad 0x4fcc443c140c04f5, 0x4ccdb26ed3b868d1
    .quad 0x0706050403020100, 0x0f0e0d0c0b0a0908
    .quad 0x1716151413121110, 0x1f1e1d1c1b1a1918
    .quad 0x2726252423222120, 0x2f2e2d2c2b2a2928
    .quad 0x3736353433323130, 0x3f3e3d3c3b3a3938
    .quad 0x08090a0b0c0d0e0f, 0x0001020304050607
    .quad 0x08090a0b0c0d0e0f, 0x0001020304050607
    .quad 0x08090a0b0c0d0e0f, 0x0001020304050607
    .quad 0x08090a0b0c0d0e0f, 0x0001020304050607
    .quad 0x1c246cb4c752f601, 0x394bdd7c8497a2fd
    .quad 0x8f8a8594a7f20d17, 0x12365aee297b8d8c
    .quad 0xa8e33e42c651f30e, 0x45cf4ade798b8691
    .quad 0x1b2d7799b0cb46ca, 0xfc1f2163a5f40709
    .quad 0xea256fb1c843c554, 0x9bb6c158e82365af
    .quad 0x829dbcdf7a8e8980, 0x9fbad564acef2a7e
    .quad 0x5bed2c749cbfda75, 0xc35ee23d47c940c0
    .quad 0x5de73256fa153f41, 0xfb163a4ed26db7c2
.p2align 6
.Lrm17_consts:
    .quad 0x0f0f0f0f0f0f0f0f, 0x0f0f0f0f0f0f0f0f
    .quad 0x0f0f0f0f0f0f0f0f, 0x0f0f0f0f0f0f0f0f
    .quad 0x0706050403020100, 0x0f0e0d0c0b0a0908
    .quad 0x963c5af066ccaa00, 0x963c5af066ccaa00
    .quad 0xff0000ff00ffff00, 0x00ffff00ff0000ff
    .quad 0x0302020102010100, 0x0403030203020201

.text

OHQC_FUNC_START(ohqc_clmul_batch8x8_avx512)
#if !defined(_WIN64)
    movq %rdi, %r10
    movq %rsi, %r8
    movq %rdx, %r9
    movq %rcx, %r11
#else
    movq %rcx, %r10
    movq %r8, %rax
    movq %rdx, %r8
    movq %r9, %r11
    movq %rax, %r9
#endif
    vpxord %zmm30, %zmm30, %zmm30
    testq %r11, %r11
    jz .Lclmul8_done
.Lclmul8_loop:
    vmovdqu64 0(%r8), %zmm0
    vmovdqu64 0(%r9), %zmm1
    vpclmulqdq $0x00, %zmm1, %zmm0, %zmm2
    vpclmulqdq $0x11, %zmm1, %zmm0, %zmm3
    vpsrldq $8, %zmm0, %zmm4
    vpxorq %zmm0, %zmm4, %zmm4
    vpsrldq $8, %zmm1, %zmm5
    vpxorq %zmm1, %zmm5, %zmm5
    vpclmulqdq $0x00, %zmm5, %zmm4, %zmm4
    vpternlogq $0x96, %zmm2, %zmm3, %zmm4
    vpslldq $8, %zmm4, %zmm5
    vpxorq %zmm5, %zmm2, %zmm2
    vpsrldq $8, %zmm4, %zmm5
    vpxorq %zmm5, %zmm3, %zmm3
    vshufi64x2 $0x44, %zmm3, %zmm2, %zmm16
    vshufi64x2 $0xD8, %zmm16, %zmm16, %zmm16
    vshufi64x2 $0xEE, %zmm3, %zmm2, %zmm17
    vshufi64x2 $0xD8, %zmm17, %zmm17, %zmm17
    vshufi64x2 $0xB1, %zmm0, %zmm0, %zmm18
    vpxorq %zmm0, %zmm18, %zmm18
    vshufi64x2 $0x4E, %zmm0, %zmm0, %zmm19
    vpxorq %zmm0, %zmm19, %zmm19
    vshufi64x2 $0x48, %zmm19, %zmm18, %zmm18
    vshufi64x2 $0xB1, %zmm1, %zmm1, %zmm19
    vpxorq %zmm1, %zmm19, %zmm19
    vshufi64x2 $0x4E, %zmm1, %zmm1, %zmm20
    vpxorq %zmm1, %zmm20, %zmm20
    vshufi64x2 $0x48, %zmm20, %zmm19, %zmm19
    vextracti32x4 $1, %zmm18, %xmm0
    vpxorq %xmm18, %xmm0, %xmm0
    vextracti32x4 $1, %zmm19, %xmm1
    vpxorq %xmm19, %xmm1, %xmm1
    vpclmulqdq $0x00, %zmm19, %zmm18, %zmm20
    vpclmulqdq $0x11, %zmm19, %zmm18, %zmm21
    vpsrldq $8, %zmm18, %zmm4
    vpxorq %zmm18, %zmm4, %zmm4
    vpsrldq $8, %zmm19, %zmm5
    vpxorq %zmm19, %zmm5, %zmm5
    vpclmulqdq $0x00, %zmm5, %zmm4, %zmm4
    vpternlogq $0x96, %zmm20, %zmm21, %zmm4
    vpslldq $8, %zmm4, %zmm5
    vpxorq %zmm5, %zmm20, %zmm20
    vpsrldq $8, %zmm4, %zmm5
    vpxorq %zmm5, %zmm21, %zmm21
    vpclmulqdq $0x00, %xmm1, %xmm0, %xmm2
    vpclmulqdq $0x11, %xmm1, %xmm0, %xmm3
    vpsrldq $8, %xmm0, %xmm4
    vpxor %xmm0, %xmm4, %xmm4
    vpsrldq $8, %xmm1, %xmm5
    vpxor %xmm1, %xmm5, %xmm5
    vpclmulqdq $0x00, %xmm5, %xmm4, %xmm4
    vpternlogq $0x96, %xmm2, %xmm3, %xmm4
    vpslldq $8, %xmm4, %xmm5
    vpxor %xmm5, %xmm2, %xmm2
    vpsrldq $8, %xmm4, %xmm5
    vpxor %xmm5, %xmm3, %xmm3
    vshufi64x2 $0xEE, %zmm21, %zmm20, %zmm22
    vshufi64x2 $0xD8, %zmm22, %zmm22, %zmm22
    vextracti64x4 $1, %zmm16, %ymm23
    vinserti32x4 $1, %xmm21, %ymm20, %ymm24
    vpternlogq $0x96, %ymm16, %ymm23, %ymm24
    valignq $6, %zmm30, %zmm24, %zmm25
    vpxorq %zmm25, %zmm16, %zmm16
    vextracti64x4 $1, %zmm17, %ymm23
    vextracti32x4 $1, %zmm20, %xmm24
    vextracti32x4 $1, %zmm21, %xmm25
    vinserti32x4 $1, %xmm25, %ymm24, %ymm24
    vpternlogq $0x96, %ymm17, %ymm23, %ymm24
    valignq $6, %zmm30, %zmm24, %zmm25
    vpxorq %zmm25, %zmm17, %zmm17
    vextracti64x4 $1, %zmm22, %ymm23
    vinserti32x4 $1, %xmm3, %ymm2, %ymm24
    vpternlogq $0x96, %ymm22, %ymm23, %ymm24
    valignq $6, %zmm30, %zmm24, %zmm25
    vpxorq %zmm25, %zmm22, %zmm22
    vpternlogq $0x96, %zmm16, %zmm17, %zmm22
    valignq $4, %zmm30, %zmm22, %zmm23
    valignq $4, %zmm22, %zmm30, %zmm24
    vpxorq %zmm23, %zmm16, %zmm16
    vpxorq %zmm24, %zmm17, %zmm17
    vmovdqu64 %zmm16, 0(%r10)
    vmovdqu64 %zmm17, 64(%r10)
    addq $64, %r8
    addq $64, %r9
    addq $128, %r10
    decq %r11
    jnz .Lclmul8_loop
.Lclmul8_done:
    vpxord %zmm0, %zmm0, %zmm0
    vpxord %zmm1, %zmm1, %zmm1
    vpxord %zmm2, %zmm2, %zmm2
    vpxord %zmm3, %zmm3, %zmm3
    vpxord %zmm4, %zmm4, %zmm4
    vpxord %zmm5, %zmm5, %zmm5
    vpxord %zmm16, %zmm16, %zmm16
    vpxord %zmm17, %zmm17, %zmm17
    vpxord %zmm18, %zmm18, %zmm18
    vpxord %zmm19, %zmm19, %zmm19
    vpxord %zmm20, %zmm20, %zmm20
    vpxord %zmm21, %zmm21, %zmm21
    vpxord %zmm22, %zmm22, %zmm22
    vpxord %zmm23, %zmm23, %zmm23
    vpxord %zmm24, %zmm24, %zmm24
    vpxord %zmm25, %zmm25, %zmm25
    vpxord %zmm30, %zmm30, %zmm30
#if !defined(_WIN64)
    xorq %rdi, %rdi
    xorq %rsi, %rsi
    xorq %rdx, %rdx
    xorq %rcx, %rcx
#else
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
#endif
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_clmul_batch8x8_avx512)

OHQC_FUNC_START(ohqc_clmul_batch4x4_avx2)
#if defined(_WIN64)
    subq $56, %rsp
    movq %rdi, 0(%rsp)
    movq %rsi, 8(%rsp)
    vmovdqu %xmm6, 16(%rsp)
    vmovdqu %xmm7, 32(%rsp)
    movq %rcx, %rdi
    movq %rdx, %rsi
    movq %r8, %rdx
    movq %r9, %rcx
#endif
    testq %rcx, %rcx
    jz .Lclmul4_done
.Lclmul4_loop:
    vmovdqu 0(%rsi), %xmm0
    vmovdqu 16(%rsi), %xmm1
    vmovdqu 0(%rdx), %xmm2
    vmovdqu 16(%rdx), %xmm3
    vpclmulqdq $0x00, %xmm2, %xmm0, %xmm4
    vpclmulqdq $0x11, %xmm2, %xmm0, %xmm5
    vpsrldq $8, %xmm0, %xmm6
    vpxor %xmm0, %xmm6, %xmm6
    vpsrldq $8, %xmm2, %xmm7
    vpxor %xmm2, %xmm7, %xmm7
    vpclmulqdq $0x00, %xmm7, %xmm6, %xmm6
    vpxor %xmm4, %xmm6, %xmm6
    vpxor %xmm5, %xmm6, %xmm6
    vpslldq $8, %xmm6, %xmm7
    vpxor %xmm7, %xmm4, %xmm4
    vpsrldq $8, %xmm6, %xmm6
    vpxor %xmm6, %xmm5, %xmm5
    vinserti128 $1, %xmm5, %ymm4, %ymm4
    vpxor %xmm1, %xmm0, %xmm0
    vpxor %xmm3, %xmm2, %xmm2
    vpclmulqdq $0x00, %xmm3, %xmm1, %xmm5
    vpclmulqdq $0x11, %xmm3, %xmm1, %xmm6
    vpsrldq $8, %xmm1, %xmm7
    vpxor %xmm1, %xmm7, %xmm1
    vpsrldq $8, %xmm3, %xmm7
    vpxor %xmm3, %xmm7, %xmm3
    vpclmulqdq $0x00, %xmm3, %xmm1, %xmm1
    vpxor %xmm5, %xmm1, %xmm1
    vpxor %xmm6, %xmm1, %xmm1
    vpslldq $8, %xmm1, %xmm7
    vpxor %xmm7, %xmm5, %xmm5
    vpsrldq $8, %xmm1, %xmm1
    vpxor %xmm1, %xmm6, %xmm6
    vinserti128 $1, %xmm6, %ymm5, %ymm5
    vpclmulqdq $0x00, %xmm2, %xmm0, %xmm1
    vpclmulqdq $0x11, %xmm2, %xmm0, %xmm3
    vpsrldq $8, %xmm0, %xmm6
    vpxor %xmm0, %xmm6, %xmm0
    vpsrldq $8, %xmm2, %xmm7
    vpxor %xmm2, %xmm7, %xmm2
    vpclmulqdq $0x00, %xmm2, %xmm0, %xmm0
    vpxor %xmm1, %xmm0, %xmm0
    vpxor %xmm3, %xmm0, %xmm0
    vpslldq $8, %xmm0, %xmm7
    vpxor %xmm7, %xmm1, %xmm1
    vpsrldq $8, %xmm0, %xmm0
    vpxor %xmm0, %xmm3, %xmm3
    vinserti128 $1, %xmm3, %ymm1, %ymm0
    vpxor %ymm4, %ymm0, %ymm0
    vpxor %ymm5, %ymm0, %ymm0
    vperm2i128 $0x08, %ymm0, %ymm0, %ymm1
    vperm2i128 $0x81, %ymm0, %ymm0, %ymm2
    vpxor %ymm1, %ymm4, %ymm4
    vpxor %ymm2, %ymm5, %ymm5
    vmovdqu %ymm4, 0(%rdi)
    vmovdqu %ymm5, 32(%rdi)
    addq $32, %rsi
    addq $32, %rdx
    addq $64, %rdi
    decq %rcx
    jnz .Lclmul4_loop
.Lclmul4_done:
    vpxor %ymm0, %ymm0, %ymm0
    vpxor %ymm1, %ymm1, %ymm1
    vpxor %ymm2, %ymm2, %ymm2
    vpxor %ymm3, %ymm3, %ymm3
    vpxor %ymm4, %ymm4, %ymm4
    vpxor %ymm5, %ymm5, %ymm5
    vpxor %ymm6, %ymm6, %ymm6
    vpxor %ymm7, %ymm7, %ymm7
#if defined(_WIN64)
    vmovdqu 16(%rsp), %xmm6
    movq $0, 16(%rsp)
    movq $0, 24(%rsp)
    vmovdqu 32(%rsp), %xmm7
    movq $0, 32(%rsp)
    movq $0, 40(%rsp)
    movq 0(%rsp), %rdi
    movq $0, 0(%rsp)
    movq 8(%rsp), %rsi
    movq $0, 8(%rsp)
    addq $56, %rsp
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %rcx, %rcx
    xorq %rdx, %rdx
#else
    xorq %rcx, %rcx
    xorq %rdi, %rdi
    xorq %rdx, %rdx
    xorq %rsi, %rsi
#endif
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_clmul_batch4x4_avx2)

OHQC_FUNC_START(ohqc_clmul_batch4x4_vpclmul_avx2)
#if defined(_WIN64)
    subq $56, %rsp
    movq %rdi, 0(%rsp)
    movq %rsi, 8(%rsp)
    vmovdqu %xmm6, 16(%rsp)
    vmovdqu %xmm7, 32(%rsp)
    movq %rcx, %rdi
    movq %rdx, %rsi
    movq %r8, %rdx
    movq %r9, %rcx
#endif
    testq %rcx, %rcx
    jz .Lclmul4vp_done
.Lclmul4vp_loop:
    vmovdqu 0(%rsi), %ymm0
    vmovdqu 0(%rdx), %ymm1
    vpclmulqdq $0x00, %ymm1, %ymm0, %ymm2
    vpclmulqdq $0x11, %ymm1, %ymm0, %ymm3
    vpclmulqdq $0x01, %ymm1, %ymm0, %ymm4
    vpclmulqdq $0x10, %ymm1, %ymm0, %ymm5
    vpxor %ymm5, %ymm4, %ymm4
    vpslldq $8, %ymm4, %ymm5
    vpxor %ymm5, %ymm2, %ymm2
    vpsrldq $8, %ymm4, %ymm4
    vpxor %ymm4, %ymm3, %ymm3
    vperm2i128 $0x20, %ymm3, %ymm2, %ymm6
    vperm2i128 $0x31, %ymm3, %ymm2, %ymm7
    vperm2i128 $0x01, %ymm1, %ymm1, %ymm1
    vpclmulqdq $0x00, %ymm1, %ymm0, %ymm2
    vpclmulqdq $0x11, %ymm1, %ymm0, %ymm3
    vpclmulqdq $0x01, %ymm1, %ymm0, %ymm4
    vpclmulqdq $0x10, %ymm1, %ymm0, %ymm5
    vpxor %ymm5, %ymm4, %ymm4
    vpslldq $8, %ymm4, %ymm5
    vpxor %ymm5, %ymm2, %ymm2
    vpsrldq $8, %ymm4, %ymm4
    vpxor %ymm4, %ymm3, %ymm3
    vperm2i128 $0x01, %ymm2, %ymm2, %ymm4
    vpxor %ymm4, %ymm2, %ymm2
    vperm2i128 $0x01, %ymm3, %ymm3, %ymm5
    vpxor %ymm5, %ymm3, %ymm3
    vperm2i128 $0x08, %ymm2, %ymm2, %ymm4
    vpxor %ymm4, %ymm6, %ymm6
    vperm2i128 $0x80, %ymm3, %ymm3, %ymm5
    vpxor %ymm5, %ymm7, %ymm7
    vmovdqu %ymm6, 0(%rdi)
    vmovdqu %ymm7, 32(%rdi)
    addq $32, %rsi
    addq $32, %rdx
    addq $64, %rdi
    decq %rcx
    jnz .Lclmul4vp_loop
.Lclmul4vp_done:
    vpxor %ymm0, %ymm0, %ymm0
    vpxor %ymm1, %ymm1, %ymm1
    vpxor %ymm2, %ymm2, %ymm2
    vpxor %ymm3, %ymm3, %ymm3
    vpxor %ymm4, %ymm4, %ymm4
    vpxor %ymm5, %ymm5, %ymm5
    vpxor %ymm6, %ymm6, %ymm6
    vpxor %ymm7, %ymm7, %ymm7
#if defined(_WIN64)
    vmovdqu 16(%rsp), %xmm6
    movq $0, 16(%rsp)
    movq $0, 24(%rsp)
    vmovdqu 32(%rsp), %xmm7
    movq $0, 32(%rsp)
    movq $0, 40(%rsp)
    movq 0(%rsp), %rdi
    movq $0, 0(%rsp)
    movq 8(%rsp), %rsi
    movq $0, 8(%rsp)
    addq $56, %rsp
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %rcx, %rcx
    xorq %rdx, %rdx
#else
    xorq %rcx, %rcx
    xorq %rdi, %rdi
    xorq %rdx, %rdx
    xorq %rsi, %rsi
#endif
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_clmul_batch4x4_vpclmul_avx2)

OHQC_FUNC_START(ohqc_clmul_batch2x2_pclmul)
#if !defined(_WIN64)
    movq %rdi, %r10
    movq %rsi, %r8
    movq %rdx, %r9
    movq %rcx, %r11
#else
    movq %rcx, %r10
    movq %r8, %rax
    movq %rdx, %r8
    movq %r9, %r11
    movq %rax, %r9
#endif
    testq %r11, %r11
    jz .Lclmul2_done
.Lclmul2_loop:
    movdqu 0(%r8), %xmm0
    movdqu 0(%r9), %xmm1
    movdqa %xmm0, %xmm2
    pclmulqdq $0x00, %xmm1, %xmm2
    movdqa %xmm0, %xmm3
    pclmulqdq $0x11, %xmm1, %xmm3
    movdqa %xmm0, %xmm4
    psrldq $8, %xmm4
    pxor %xmm0, %xmm4
    movdqa %xmm1, %xmm5
    psrldq $8, %xmm5
    pxor %xmm1, %xmm5
    pclmulqdq $0x00, %xmm5, %xmm4
    pxor %xmm2, %xmm4
    pxor %xmm3, %xmm4
    movdqa %xmm4, %xmm5
    pslldq $8, %xmm5
    pxor %xmm5, %xmm2
    psrldq $8, %xmm4
    pxor %xmm4, %xmm3
    movdqu %xmm2, 0(%r10)
    movdqu %xmm3, 16(%r10)
    addq $16, %r8
    addq $16, %r9
    addq $32, %r10
    decq %r11
    jnz .Lclmul2_loop
.Lclmul2_done:
    pxor %xmm0, %xmm0
    pxor %xmm1, %xmm1
    pxor %xmm2, %xmm2
    pxor %xmm3, %xmm3
    pxor %xmm4, %xmm4
    pxor %xmm5, %xmm5
#if !defined(_WIN64)
    xorq %rdi, %rdi
    xorq %rsi, %rsi
    xorq %rdx, %rdx
    xorq %rcx, %rcx
#else
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
#endif
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
    ret
OHQC_FUNC_END(ohqc_clmul_batch2x2_pclmul)

OHQC_FUNC_START(ohqc_origami_permute512_avx512)
#if !defined(_WIN64)
    movq %rdi, %r8
    movq %rsi, %r9
#else
    movq %rcx, %r8
    movq %rdx, %r9
#endif
    vmovdqu64 0(%r8), %zmm0
    vmovdqa64 0(%r9), %zmm16
    vmovdqa64 64(%r9), %zmm17
    vmovdqa64 128(%r9), %zmm18
    vmovdqa64 192(%r9), %zmm19
    vmovdqa64 256(%r9), %zmm20
    vmovdqa64 320(%r9), %zmm21
    movl $0xAA, %eax
    kmovw %eax, %k2
    movl $0xCC, %eax
    kmovw %eax, %k3
    movl $0xF0, %eax
    kmovw %eax, %k4
    addq $384, %r9
    movq $16, %r10
.Lorigami_avx512_loop:
    vpxorq 0(%r9), %zmm0, %zmm0
    vpmullq %zmm0, %zmm0, %zmm1
    vporq 64(%r9), %zmm1, %zmm1
    vpaddq %zmm1, %zmm0, %zmm0
    vgf2p8affineqb $0x00, %zmm16, %zmm0, %zmm0
    vpshufb %zmm17, %zmm0, %zmm0
    vprolvq %zmm18, %zmm0, %zmm0
    vmovdqa64 128(%r9), %zmm2
    vmovdqa64 192(%r9), %zmm3
    vpcmpuq $1, %zmm2, %zmm0, %k1
    vpsubq %zmm0, %zmm3, %zmm1
    vpblendmq %zmm1, %zmm0, %zmm0{%k1}
    vpshufd $0x4E, %zmm0, %zmm1
    vpaddq %zmm1, %zmm0, %zmm2
    vmovdqa64 256(%r9), %zmm3
    vpcmpuq $1, %zmm3, %zmm2, %k1
    vpblendmq %zmm1, %zmm0, %zmm0{%k1}
    vpshufd $0x4E, %zmm0, %zmm1
    vpaddq %zmm1, %zmm0, %zmm2
    vpblendmq %zmm0, %zmm2, %zmm0{%k2}
    vpshufd $0x44, %zmm0, %zmm1
    vprolvq %zmm19, %zmm0, %zmm2
    vpxorq %zmm1, %zmm2, %zmm2
    vpblendmq %zmm2, %zmm0, %zmm0{%k2}
    vpermq $0x4E, %zmm0, %zmm1
    vpaddq %zmm1, %zmm0, %zmm2
    vpblendmq %zmm0, %zmm2, %zmm0{%k3}
    vpermq $0x44, %zmm0, %zmm1
    vprolvq %zmm20, %zmm0, %zmm2
    vpxorq %zmm1, %zmm2, %zmm2
    vpblendmq %zmm2, %zmm0, %zmm0{%k3}
    vshufi64x2 $0x4E, %zmm0, %zmm0, %zmm1
    vpaddq %zmm1, %zmm0, %zmm2
    vpblendmq %zmm0, %zmm2, %zmm0{%k4}
    vshufi64x2 $0x44, %zmm0, %zmm0, %zmm1
    vprolvq %zmm21, %zmm0, %zmm2
    vpxorq %zmm1, %zmm2, %zmm2
    vpblendmq %zmm2, %zmm0, %zmm0{%k4}
    addq $320, %r9
    decq %r10
    jnz .Lorigami_avx512_loop
    vmovdqu64 %zmm0, 0(%r8)
    kxorw %k1, %k1, %k1
    kxorw %k2, %k2, %k2
    kxorw %k3, %k3, %k3
    kxorw %k4, %k4, %k4
    vpxord %zmm0, %zmm0, %zmm0
    vpxord %zmm1, %zmm1, %zmm1
    vpxord %zmm2, %zmm2, %zmm2
    vpxord %zmm3, %zmm3, %zmm3
    vpxord %zmm16, %zmm16, %zmm16
    vpxord %zmm17, %zmm17, %zmm17
    vpxord %zmm18, %zmm18, %zmm18
    vpxord %zmm19, %zmm19, %zmm19
    vpxord %zmm20, %zmm20, %zmm20
    vpxord %zmm21, %zmm21, %zmm21
#if !defined(_WIN64)
    xorq %rdi, %rdi
    xorq %rsi, %rsi
#else
    xorq %rcx, %rcx
    xorq %rdx, %rdx
#endif
    xorq %rax, %rax
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_origami_permute512_avx512)

OHQC_FUNC_START(ohqc_origami_permute512_avx2)
#if defined(_WIN64)
    subq $88, %rsp
    movq %rdi, 0(%rsp)
    movq %rsi, 8(%rsp)
    vmovdqu %xmm6, 16(%rsp)
    vmovdqu %xmm7, 32(%rsp)
    vmovdqu %xmm8, 48(%rsp)
    vmovdqu %xmm9, 64(%rsp)
    movq %rcx, %rdi
    movq %rdx, %rsi
#endif
    vmovdqu 0(%rdi), %ymm0
    vmovdqu 32(%rdi), %ymm1
    vmovdqa 0(%rsi), %ymm6
    vmovdqa 32(%rsi), %ymm7
    vmovdqa 64(%rsi), %ymm8
    vmovdqa 96(%rsi), %ymm9
    leaq 576(%rsi), %r8
    movq $16, %r9
.Lorigami_avx2_loop:
    vpxor 0(%r8), %ymm0, %ymm0
    vpmuludq %ymm0, %ymm0, %ymm2
    vpsrlq $32, %ymm0, %ymm3
    vpmuludq %ymm3, %ymm0, %ymm3
    vpsllq $33, %ymm3, %ymm3
    vpaddq %ymm3, %ymm2, %ymm2
    vpor 64(%r8), %ymm2, %ymm2
    vpaddq %ymm2, %ymm0, %ymm0
    vpxor 32(%r8), %ymm1, %ymm1
    vpmuludq %ymm1, %ymm1, %ymm4
    vpsrlq $32, %ymm1, %ymm5
    vpmuludq %ymm5, %ymm1, %ymm5
    vpsllq $33, %ymm5, %ymm5
    vpaddq %ymm5, %ymm4, %ymm4
    vpor 96(%r8), %ymm4, %ymm4
    vpaddq %ymm4, %ymm1, %ymm1
    vpand %ymm6, %ymm0, %ymm2
    vpsrlw $4, %ymm0, %ymm3
    vpand %ymm6, %ymm3, %ymm3
    vpshufb %ymm2, %ymm7, %ymm2
    vpsllw $4, %ymm2, %ymm2
    vpshufb %ymm3, %ymm7, %ymm3
    vpor %ymm3, %ymm2, %ymm0
    vpshufb %ymm8, %ymm0, %ymm0
    vpsllvq 128(%rsi), %ymm0, %ymm2
    vpsrlvq 160(%rsi), %ymm0, %ymm3
    vpor %ymm3, %ymm2, %ymm0
    vpand %ymm6, %ymm1, %ymm4
    vpsrlw $4, %ymm1, %ymm5
    vpand %ymm6, %ymm5, %ymm5
    vpshufb %ymm4, %ymm7, %ymm4
    vpsllw $4, %ymm4, %ymm4
    vpshufb %ymm5, %ymm7, %ymm5
    vpor %ymm5, %ymm4, %ymm1
    vpshufb %ymm8, %ymm1, %ymm1
    vpsllvq 192(%rsi), %ymm1, %ymm4
    vpsrlvq 224(%rsi), %ymm1, %ymm5
    vpor %ymm5, %ymm4, %ymm1
    vpxor %ymm9, %ymm0, %ymm2
    vpxor 128(%r8), %ymm9, %ymm3
    vpcmpgtq %ymm2, %ymm3, %ymm2
    vmovdqa 192(%r8), %ymm3
    vpsubq %ymm0, %ymm3, %ymm3
    vpxor %ymm0, %ymm3, %ymm3
    vpand %ymm2, %ymm3, %ymm3
    vpxor %ymm3, %ymm0, %ymm0
    vpxor %ymm9, %ymm1, %ymm4
    vpxor 160(%r8), %ymm9, %ymm5
    vpcmpgtq %ymm4, %ymm5, %ymm4
    vmovdqa 224(%r8), %ymm5
    vpsubq %ymm1, %ymm5, %ymm5
    vpxor %ymm1, %ymm5, %ymm5
    vpand %ymm4, %ymm5, %ymm5
    vpxor %ymm5, %ymm1, %ymm1
    vpshufd $0x4E, %ymm0, %ymm2
    vpaddq %ymm2, %ymm0, %ymm3
    vpxor %ymm9, %ymm3, %ymm3
    vpxor 256(%r8), %ymm9, %ymm4
    vpcmpgtq %ymm3, %ymm4, %ymm3
    vpxor %ymm0, %ymm2, %ymm2
    vpand %ymm3, %ymm2, %ymm2
    vpxor %ymm2, %ymm0, %ymm0
    vpshufd $0x4E, %ymm1, %ymm4
    vpaddq %ymm4, %ymm1, %ymm5
    vpxor %ymm9, %ymm5, %ymm5
    vpxor 256(%r8), %ymm9, %ymm3
    vpcmpgtq %ymm5, %ymm3, %ymm5
    vpxor %ymm1, %ymm4, %ymm4
    vpand %ymm5, %ymm4, %ymm4
    vpxor %ymm4, %ymm1, %ymm1
    vpshufd $0x4E, %ymm0, %ymm2
    vpaddq %ymm2, %ymm0, %ymm2
    vpblendd $0xCC, %ymm0, %ymm2, %ymm0
    vpshufd $0x44, %ymm0, %ymm2
    vpsllvq 256(%rsi), %ymm0, %ymm3
    vpsrlvq 288(%rsi), %ymm0, %ymm4
    vpor %ymm4, %ymm3, %ymm3
    vpxor %ymm2, %ymm3, %ymm3
    vpblendd $0xCC, %ymm3, %ymm0, %ymm0
    vpshufd $0x4E, %ymm1, %ymm2
    vpaddq %ymm2, %ymm1, %ymm2
    vpblendd $0xCC, %ymm1, %ymm2, %ymm1
    vpshufd $0x44, %ymm1, %ymm2
    vpsllvq 320(%rsi), %ymm1, %ymm3
    vpsrlvq 352(%rsi), %ymm1, %ymm4
    vpor %ymm4, %ymm3, %ymm3
    vpxor %ymm2, %ymm3, %ymm3
    vpblendd $0xCC, %ymm3, %ymm1, %ymm1
    vpermq $0x4E, %ymm0, %ymm2
    vpaddq %ymm2, %ymm0, %ymm2
    vpblendd $0xF0, %ymm0, %ymm2, %ymm0
    vpermq $0x44, %ymm0, %ymm2
    vpsllvq 384(%rsi), %ymm0, %ymm3
    vpsrlvq 416(%rsi), %ymm0, %ymm4
    vpor %ymm4, %ymm3, %ymm3
    vpxor %ymm2, %ymm3, %ymm3
    vpblendd $0xF0, %ymm3, %ymm0, %ymm0
    vpermq $0x4E, %ymm1, %ymm2
    vpaddq %ymm2, %ymm1, %ymm2
    vpblendd $0xF0, %ymm1, %ymm2, %ymm1
    vpermq $0x44, %ymm1, %ymm2
    vpsllvq 448(%rsi), %ymm1, %ymm3
    vpsrlvq 480(%rsi), %ymm1, %ymm4
    vpor %ymm4, %ymm3, %ymm3
    vpxor %ymm2, %ymm3, %ymm3
    vpblendd $0xF0, %ymm3, %ymm1, %ymm1
    vpaddq %ymm1, %ymm0, %ymm0
    vpsllvq 512(%rsi), %ymm1, %ymm2
    vpsrlvq 544(%rsi), %ymm1, %ymm3
    vpor %ymm3, %ymm2, %ymm1
    vpxor %ymm0, %ymm1, %ymm1
    addq $320, %r8
    decq %r9
    jnz .Lorigami_avx2_loop
    vmovdqu %ymm0, 0(%rdi)
    vmovdqu %ymm1, 32(%rdi)
    vpxor %ymm0, %ymm0, %ymm0
    vpxor %ymm1, %ymm1, %ymm1
    vpxor %ymm2, %ymm2, %ymm2
    vpxor %ymm3, %ymm3, %ymm3
    vpxor %ymm4, %ymm4, %ymm4
    vpxor %ymm5, %ymm5, %ymm5
    vpxor %ymm6, %ymm6, %ymm6
    vpxor %ymm7, %ymm7, %ymm7
    vpxor %ymm8, %ymm8, %ymm8
    vpxor %ymm9, %ymm9, %ymm9
#if defined(_WIN64)
    vmovdqu 16(%rsp), %xmm6
    movq $0, 16(%rsp)
    movq $0, 24(%rsp)
    vmovdqu 32(%rsp), %xmm7
    movq $0, 32(%rsp)
    movq $0, 40(%rsp)
    vmovdqu 48(%rsp), %xmm8
    movq $0, 48(%rsp)
    movq $0, 56(%rsp)
    vmovdqu 64(%rsp), %xmm9
    movq $0, 64(%rsp)
    movq $0, 72(%rsp)
    movq 0(%rsp), %rdi
    movq $0, 0(%rsp)
    movq 8(%rsp), %rsi
    movq $0, 8(%rsp)
    addq $88, %rsp
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %rcx, %rcx
    xorq %rdx, %rdx
#else
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %rdi, %rdi
    xorq %rsi, %rsi
#endif
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_origami_permute512_avx2)

OHQC_FUNC_START(ohqc_origami_permute512_pclmul)
#if defined(_WIN64)
    subq $56, %rsp
    movq %rdi, 0(%rsp)
    movq %rsi, 8(%rsp)
    movdqu %xmm6, 16(%rsp)
    movdqu %xmm7, 32(%rsp)
    movq %rcx, %rdi
    movq %rdx, %rsi
#endif
    movdqa 0(%rsi), %xmm5
    movdqa 32(%rsi), %xmm6
    movdqa 64(%rsi), %xmm7
    leaq 576(%rsi), %r8
    movq $16, %r9
.Lorigami_pclmul_loop:
    movq 0(%rdi), %rax
    xorq 0(%r8), %rax
    movq %rax, %rdx
    imulq %rdx, %rdx
    orq 64(%r8), %rdx
    addq %rdx, %rax
    movq %rax, 0(%rdi)
    movq 8(%rdi), %rax
    xorq 8(%r8), %rax
    movq %rax, %rdx
    imulq %rdx, %rdx
    orq 72(%r8), %rdx
    addq %rdx, %rax
    movq %rax, 8(%rdi)
    movq 16(%rdi), %rax
    xorq 16(%r8), %rax
    movq %rax, %rdx
    imulq %rdx, %rdx
    orq 80(%r8), %rdx
    addq %rdx, %rax
    movq %rax, 16(%rdi)
    movq 24(%rdi), %rax
    xorq 24(%r8), %rax
    movq %rax, %rdx
    imulq %rdx, %rdx
    orq 88(%r8), %rdx
    addq %rdx, %rax
    movq %rax, 24(%rdi)
    movq 32(%rdi), %rax
    xorq 32(%r8), %rax
    movq %rax, %rdx
    imulq %rdx, %rdx
    orq 96(%r8), %rdx
    addq %rdx, %rax
    movq %rax, 32(%rdi)
    movq 40(%rdi), %rax
    xorq 40(%r8), %rax
    movq %rax, %rdx
    imulq %rdx, %rdx
    orq 104(%r8), %rdx
    addq %rdx, %rax
    movq %rax, 40(%rdi)
    movq 48(%rdi), %rax
    xorq 48(%r8), %rax
    movq %rax, %rdx
    imulq %rdx, %rdx
    orq 112(%r8), %rdx
    addq %rdx, %rax
    movq %rax, 48(%rdi)
    movq 56(%rdi), %rax
    xorq 56(%r8), %rax
    movq %rax, %rdx
    imulq %rdx, %rdx
    orq 120(%r8), %rdx
    addq %rdx, %rax
    movq %rax, 56(%rdi)
    movdqu 0(%rdi), %xmm0
    movdqa %xmm0, %xmm1
    pand %xmm5, %xmm1
    movdqa %xmm0, %xmm2
    psrlw $4, %xmm2
    pand %xmm5, %xmm2
    movdqa %xmm6, %xmm3
    pshufb %xmm1, %xmm3
    psllw $4, %xmm3
    movdqa %xmm6, %xmm4
    pshufb %xmm2, %xmm4
    por %xmm4, %xmm3
    pshufb %xmm7, %xmm3
    movdqu %xmm3, 0(%rdi)
    movdqu 16(%rdi), %xmm0
    movdqa %xmm0, %xmm1
    pand %xmm5, %xmm1
    movdqa %xmm0, %xmm2
    psrlw $4, %xmm2
    pand %xmm5, %xmm2
    movdqa %xmm6, %xmm3
    pshufb %xmm1, %xmm3
    psllw $4, %xmm3
    movdqa %xmm6, %xmm4
    pshufb %xmm2, %xmm4
    por %xmm4, %xmm3
    pshufb %xmm7, %xmm3
    movdqu %xmm3, 16(%rdi)
    movdqu 32(%rdi), %xmm0
    movdqa %xmm0, %xmm1
    pand %xmm5, %xmm1
    movdqa %xmm0, %xmm2
    psrlw $4, %xmm2
    pand %xmm5, %xmm2
    movdqa %xmm6, %xmm3
    pshufb %xmm1, %xmm3
    psllw $4, %xmm3
    movdqa %xmm6, %xmm4
    pshufb %xmm2, %xmm4
    por %xmm4, %xmm3
    pshufb %xmm7, %xmm3
    movdqu %xmm3, 32(%rdi)
    movdqu 48(%rdi), %xmm0
    movdqa %xmm0, %xmm1
    pand %xmm5, %xmm1
    movdqa %xmm0, %xmm2
    psrlw $4, %xmm2
    pand %xmm5, %xmm2
    movdqa %xmm6, %xmm3
    pshufb %xmm1, %xmm3
    psllw $4, %xmm3
    movdqa %xmm6, %xmm4
    pshufb %xmm2, %xmm4
    por %xmm4, %xmm3
    pshufb %xmm7, %xmm3
    movdqu %xmm3, 48(%rdi)
    movq 0(%rdi), %rax
    movq 192(%r8), %rcx
    subq %rax, %rcx
    cmpq 128(%r8), %rax
    sbbq %rdx, %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rax, 0(%rdi)
    movq 8(%rdi), %rax
    rolq $11, %rax
    movq 200(%r8), %rcx
    subq %rax, %rcx
    cmpq 136(%r8), %rax
    sbbq %rdx, %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rax, 8(%rdi)
    movq 16(%rdi), %rax
    rolq $23, %rax
    movq 208(%r8), %rcx
    subq %rax, %rcx
    cmpq 144(%r8), %rax
    sbbq %rdx, %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rax, 16(%rdi)
    movq 24(%rdi), %rax
    rolq $37, %rax
    movq 216(%r8), %rcx
    subq %rax, %rcx
    cmpq 152(%r8), %rax
    sbbq %rdx, %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rax, 24(%rdi)
    movq 32(%rdi), %rax
    rolq $7, %rax
    movq 224(%r8), %rcx
    subq %rax, %rcx
    cmpq 160(%r8), %rax
    sbbq %rdx, %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rax, 32(%rdi)
    movq 40(%rdi), %rax
    rolq $19, %rax
    movq 232(%r8), %rcx
    subq %rax, %rcx
    cmpq 168(%r8), %rax
    sbbq %rdx, %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rax, 40(%rdi)
    movq 48(%rdi), %rax
    rolq $31, %rax
    movq 240(%r8), %rcx
    subq %rax, %rcx
    cmpq 176(%r8), %rax
    sbbq %rdx, %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rax, 48(%rdi)
    movq 56(%rdi), %rax
    rolq $43, %rax
    movq 248(%r8), %rcx
    subq %rax, %rcx
    cmpq 184(%r8), %rax
    sbbq %rdx, %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rax, 56(%rdi)
    movq 256(%r8), %r10
    movq 0(%rdi), %rax
    movq 8(%rdi), %rcx
    leaq (%rax, %rcx), %rdx
    cmpq %r10, %rdx
    sbbq %r11, %r11
    movq %rax, %rdx
    xorq %rcx, %rdx
    andq %r11, %rdx
    xorq %rdx, %rax
    xorq %rdx, %rcx
    addq %rcx, %rax
    rolq $13, %rcx
    xorq %rax, %rcx
    movq %rax, 0(%rdi)
    movq %rcx, 8(%rdi)
    movq 16(%rdi), %rax
    movq 24(%rdi), %rcx
    leaq (%rax, %rcx), %rdx
    cmpq %r10, %rdx
    sbbq %r11, %r11
    movq %rax, %rdx
    xorq %rcx, %rdx
    andq %r11, %rdx
    xorq %rdx, %rax
    xorq %rdx, %rcx
    addq %rcx, %rax
    rolq $29, %rcx
    xorq %rax, %rcx
    movq %rax, 16(%rdi)
    movq %rcx, 24(%rdi)
    movq 32(%rdi), %rax
    movq 40(%rdi), %rcx
    leaq (%rax, %rcx), %rdx
    cmpq %r10, %rdx
    sbbq %r11, %r11
    movq %rax, %rdx
    xorq %rcx, %rdx
    andq %r11, %rdx
    xorq %rdx, %rax
    xorq %rdx, %rcx
    addq %rcx, %rax
    rolq $41, %rcx
    xorq %rax, %rcx
    movq %rax, 32(%rdi)
    movq %rcx, 40(%rdi)
    movq 48(%rdi), %rax
    movq 56(%rdi), %rcx
    leaq (%rax, %rcx), %rdx
    cmpq %r10, %rdx
    sbbq %r11, %r11
    movq %rax, %rdx
    xorq %rcx, %rdx
    andq %r11, %rdx
    xorq %rdx, %rax
    xorq %rdx, %rcx
    addq %rcx, %rax
    rolq $53, %rcx
    xorq %rax, %rcx
    movq %rax, 48(%rdi)
    movq %rcx, 56(%rdi)
    movq 0(%rdi), %rax
    movq 16(%rdi), %rcx
    addq %rcx, %rax
    rolq $17, %rcx
    xorq %rax, %rcx
    movq %rax, 0(%rdi)
    movq %rcx, 16(%rdi)
    movq 8(%rdi), %rax
    movq 24(%rdi), %rcx
    addq %rcx, %rax
    rolq $31, %rcx
    xorq %rax, %rcx
    movq %rax, 8(%rdi)
    movq %rcx, 24(%rdi)
    movq 32(%rdi), %rax
    movq 48(%rdi), %rcx
    addq %rcx, %rax
    rolq $47, %rcx
    xorq %rax, %rcx
    movq %rax, 32(%rdi)
    movq %rcx, 48(%rdi)
    movq 40(%rdi), %rax
    movq 56(%rdi), %rcx
    addq %rcx, %rax
    rolq $59, %rcx
    xorq %rax, %rcx
    movq %rax, 40(%rdi)
    movq %rcx, 56(%rdi)
    movq 0(%rdi), %rax
    movq 32(%rdi), %rcx
    addq %rcx, %rax
    rolq $19, %rcx
    xorq %rax, %rcx
    movq %rax, 0(%rdi)
    movq %rcx, 32(%rdi)
    movq 8(%rdi), %rax
    movq 40(%rdi), %rcx
    addq %rcx, %rax
    rolq $37, %rcx
    xorq %rax, %rcx
    movq %rax, 8(%rdi)
    movq %rcx, 40(%rdi)
    movq 16(%rdi), %rax
    movq 48(%rdi), %rcx
    addq %rcx, %rax
    rolq $43, %rcx
    xorq %rax, %rcx
    movq %rax, 16(%rdi)
    movq %rcx, 48(%rdi)
    movq 24(%rdi), %rax
    movq 56(%rdi), %rcx
    addq %rcx, %rax
    rolq $61, %rcx
    xorq %rax, %rcx
    movq %rax, 24(%rdi)
    movq %rcx, 56(%rdi)
    addq $320, %r8
    decq %r9
    jnz .Lorigami_pclmul_loop
    pxor %xmm0, %xmm0
    pxor %xmm1, %xmm1
    pxor %xmm2, %xmm2
    pxor %xmm3, %xmm3
    pxor %xmm4, %xmm4
    pxor %xmm5, %xmm5
    pxor %xmm6, %xmm6
    pxor %xmm7, %xmm7
#if defined(_WIN64)
    movdqu 16(%rsp), %xmm6
    movq $0, 16(%rsp)
    movq $0, 24(%rsp)
    movdqu 32(%rsp), %xmm7
    movq $0, 32(%rsp)
    movq $0, 40(%rsp)
    movq 0(%rsp), %rdi
    movq $0, 0(%rsp)
    movq 8(%rsp), %rsi
    movq $0, 8(%rsp)
    addq $56, %rsp
    xorq %r10, %r10
    xorq %r11, %r11
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
#else
    xorq %r10, %r10
    xorq %r11, %r11
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdi, %rdi
    xorq %rdx, %rdx
    xorq %rsi, %rsi
#endif
    ret
OHQC_FUNC_END(ohqc_origami_permute512_pclmul)

OHQC_FUNC_START(ohqc_origami_absorb_avx512)
#if !defined(_WIN64)
    movq %rdi, %r8
    movq %rsi, %r9
    movq %rdx, %r10
    movq %rcx, %r11
#else
    movq %r8, %r10
    movq %r9, %r11
    movq %rcx, %r8
    movq %rdx, %r9
#endif
    vmovdqu64 0(%r8), %zmm0
    vmovdqa64 0(%r11), %zmm16
    vmovdqa64 64(%r11), %zmm17
    vmovdqa64 128(%r11), %zmm18
    vmovdqa64 192(%r11), %zmm19
    vmovdqa64 256(%r11), %zmm20
    vmovdqa64 320(%r11), %zmm21
    movl $0xAA, %eax
    kmovw %eax, %k2
    movl $0xCC, %eax
    kmovw %eax, %k3
    movl $0xF0, %eax
    kmovw %eax, %k4
    testq %r10, %r10
    jz .Labsorb_avx512_done
.Labsorb_avx512_blk:
    vmovdqu 0(%r9), %ymm1
    vpxorq %zmm1, %zmm0, %zmm0
    addq $32, %r9
    leaq 384(%r11), %rdx
    movq $16, %rcx
.Labsorb_avx512_rnd:
    vpxorq 0(%rdx), %zmm0, %zmm0
    vpmullq %zmm0, %zmm0, %zmm1
    vporq 64(%rdx), %zmm1, %zmm1
    vpaddq %zmm1, %zmm0, %zmm0
    vgf2p8affineqb $0x00, %zmm16, %zmm0, %zmm0
    vpshufb %zmm17, %zmm0, %zmm0
    vprolvq %zmm18, %zmm0, %zmm0
    vmovdqa64 128(%rdx), %zmm2
    vmovdqa64 192(%rdx), %zmm3
    vpcmpuq $1, %zmm2, %zmm0, %k1
    vpsubq %zmm0, %zmm3, %zmm1
    vpblendmq %zmm1, %zmm0, %zmm0{%k1}
    vpshufd $0x4E, %zmm0, %zmm1
    vpaddq %zmm1, %zmm0, %zmm2
    vmovdqa64 256(%rdx), %zmm3
    vpcmpuq $1, %zmm3, %zmm2, %k1
    vpblendmq %zmm1, %zmm0, %zmm0{%k1}
    vpshufd $0x4E, %zmm0, %zmm1
    vpaddq %zmm1, %zmm0, %zmm2
    vpblendmq %zmm0, %zmm2, %zmm0{%k2}
    vpshufd $0x44, %zmm0, %zmm1
    vprolvq %zmm19, %zmm0, %zmm2
    vpxorq %zmm1, %zmm2, %zmm2
    vpblendmq %zmm2, %zmm0, %zmm0{%k2}
    vpermq $0x4E, %zmm0, %zmm1
    vpaddq %zmm1, %zmm0, %zmm2
    vpblendmq %zmm0, %zmm2, %zmm0{%k3}
    vpermq $0x44, %zmm0, %zmm1
    vprolvq %zmm20, %zmm0, %zmm2
    vpxorq %zmm1, %zmm2, %zmm2
    vpblendmq %zmm2, %zmm0, %zmm0{%k3}
    vshufi64x2 $0x4E, %zmm0, %zmm0, %zmm1
    vpaddq %zmm1, %zmm0, %zmm2
    vpblendmq %zmm0, %zmm2, %zmm0{%k4}
    vshufi64x2 $0x44, %zmm0, %zmm0, %zmm1
    vprolvq %zmm21, %zmm0, %zmm2
    vpxorq %zmm1, %zmm2, %zmm2
    vpblendmq %zmm2, %zmm0, %zmm0{%k4}
    addq $320, %rdx
    decq %rcx
    jnz .Labsorb_avx512_rnd
    decq %r10
    jnz .Labsorb_avx512_blk
    vmovdqu64 %zmm0, 0(%r8)
.Labsorb_avx512_done:
    kxorw %k1, %k1, %k1
    kxorw %k2, %k2, %k2
    kxorw %k3, %k3, %k3
    kxorw %k4, %k4, %k4
    vpxord %zmm0, %zmm0, %zmm0
    vpxord %zmm1, %zmm1, %zmm1
    vpxord %zmm2, %zmm2, %zmm2
    vpxord %zmm3, %zmm3, %zmm3
    vpxord %zmm16, %zmm16, %zmm16
    vpxord %zmm17, %zmm17, %zmm17
    vpxord %zmm18, %zmm18, %zmm18
    vpxord %zmm19, %zmm19, %zmm19
    vpxord %zmm20, %zmm20, %zmm20
    vpxord %zmm21, %zmm21, %zmm21
#if !defined(_WIN64)
    xorq %rdi, %rdi
    xorq %rsi, %rsi
#endif
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_origami_absorb_avx512)

OHQC_FUNC_START(ohqc_origami_absorb_avx2)
#if defined(_WIN64)
    subq $88, %rsp
    movq %rdi, 0(%rsp)
    movq %rsi, 8(%rsp)
    vmovdqu %xmm6, 16(%rsp)
    vmovdqu %xmm7, 32(%rsp)
    vmovdqu %xmm8, 48(%rsp)
    vmovdqu %xmm9, 64(%rsp)
    movq %rcx, %rdi
    movq %rdx, %rsi
    movq %r8, %rdx
    movq %r9, %rcx
#endif
    vmovdqu 0(%rdi), %ymm0
    vmovdqu 32(%rdi), %ymm1
    vmovdqa 0(%rcx), %ymm6
    vmovdqa 32(%rcx), %ymm7
    vmovdqa 64(%rcx), %ymm8
    vmovdqa 96(%rcx), %ymm9
    testq %rdx, %rdx
    jz .Labsorb_avx2_done
.Labsorb_avx2_blk:
    vmovdqu 0(%rsi), %ymm2
    vpxor %ymm2, %ymm0, %ymm0
    addq $32, %rsi
    leaq 576(%rcx), %r8
    movq $16, %r9
.Labsorb_avx2_rnd:
    vpxor 0(%r8), %ymm0, %ymm0
    vpmuludq %ymm0, %ymm0, %ymm2
    vpsrlq $32, %ymm0, %ymm3
    vpmuludq %ymm3, %ymm0, %ymm3
    vpsllq $33, %ymm3, %ymm3
    vpaddq %ymm3, %ymm2, %ymm2
    vpor 64(%r8), %ymm2, %ymm2
    vpaddq %ymm2, %ymm0, %ymm0
    vpxor 32(%r8), %ymm1, %ymm1
    vpmuludq %ymm1, %ymm1, %ymm4
    vpsrlq $32, %ymm1, %ymm5
    vpmuludq %ymm5, %ymm1, %ymm5
    vpsllq $33, %ymm5, %ymm5
    vpaddq %ymm5, %ymm4, %ymm4
    vpor 96(%r8), %ymm4, %ymm4
    vpaddq %ymm4, %ymm1, %ymm1
    vpand %ymm6, %ymm0, %ymm2
    vpsrlw $4, %ymm0, %ymm3
    vpand %ymm6, %ymm3, %ymm3
    vpshufb %ymm2, %ymm7, %ymm2
    vpsllw $4, %ymm2, %ymm2
    vpshufb %ymm3, %ymm7, %ymm3
    vpor %ymm3, %ymm2, %ymm0
    vpshufb %ymm8, %ymm0, %ymm0
    vpsllvq 128(%rcx), %ymm0, %ymm2
    vpsrlvq 160(%rcx), %ymm0, %ymm3
    vpor %ymm3, %ymm2, %ymm0
    vpand %ymm6, %ymm1, %ymm4
    vpsrlw $4, %ymm1, %ymm5
    vpand %ymm6, %ymm5, %ymm5
    vpshufb %ymm4, %ymm7, %ymm4
    vpsllw $4, %ymm4, %ymm4
    vpshufb %ymm5, %ymm7, %ymm5
    vpor %ymm5, %ymm4, %ymm1
    vpshufb %ymm8, %ymm1, %ymm1
    vpsllvq 192(%rcx), %ymm1, %ymm4
    vpsrlvq 224(%rcx), %ymm1, %ymm5
    vpor %ymm5, %ymm4, %ymm1
    vpxor %ymm9, %ymm0, %ymm2
    vpxor 128(%r8), %ymm9, %ymm3
    vpcmpgtq %ymm2, %ymm3, %ymm2
    vmovdqa 192(%r8), %ymm3
    vpsubq %ymm0, %ymm3, %ymm3
    vpxor %ymm0, %ymm3, %ymm3
    vpand %ymm2, %ymm3, %ymm3
    vpxor %ymm3, %ymm0, %ymm0
    vpxor %ymm9, %ymm1, %ymm4
    vpxor 160(%r8), %ymm9, %ymm5
    vpcmpgtq %ymm4, %ymm5, %ymm4
    vmovdqa 224(%r8), %ymm5
    vpsubq %ymm1, %ymm5, %ymm5
    vpxor %ymm1, %ymm5, %ymm5
    vpand %ymm4, %ymm5, %ymm5
    vpxor %ymm5, %ymm1, %ymm1
    vpshufd $0x4E, %ymm0, %ymm2
    vpaddq %ymm2, %ymm0, %ymm3
    vpxor %ymm9, %ymm3, %ymm3
    vpxor 256(%r8), %ymm9, %ymm4
    vpcmpgtq %ymm3, %ymm4, %ymm3
    vpxor %ymm0, %ymm2, %ymm2
    vpand %ymm3, %ymm2, %ymm2
    vpxor %ymm2, %ymm0, %ymm0
    vpshufd $0x4E, %ymm1, %ymm4
    vpaddq %ymm4, %ymm1, %ymm5
    vpxor %ymm9, %ymm5, %ymm5
    vpxor 256(%r8), %ymm9, %ymm3
    vpcmpgtq %ymm5, %ymm3, %ymm5
    vpxor %ymm1, %ymm4, %ymm4
    vpand %ymm5, %ymm4, %ymm4
    vpxor %ymm4, %ymm1, %ymm1
    vpshufd $0x4E, %ymm0, %ymm2
    vpaddq %ymm2, %ymm0, %ymm2
    vpblendd $0xCC, %ymm0, %ymm2, %ymm0
    vpshufd $0x44, %ymm0, %ymm2
    vpsllvq 256(%rcx), %ymm0, %ymm3
    vpsrlvq 288(%rcx), %ymm0, %ymm4
    vpor %ymm4, %ymm3, %ymm3
    vpxor %ymm2, %ymm3, %ymm3
    vpblendd $0xCC, %ymm3, %ymm0, %ymm0
    vpshufd $0x4E, %ymm1, %ymm2
    vpaddq %ymm2, %ymm1, %ymm2
    vpblendd $0xCC, %ymm1, %ymm2, %ymm1
    vpshufd $0x44, %ymm1, %ymm2
    vpsllvq 320(%rcx), %ymm1, %ymm3
    vpsrlvq 352(%rcx), %ymm1, %ymm4
    vpor %ymm4, %ymm3, %ymm3
    vpxor %ymm2, %ymm3, %ymm3
    vpblendd $0xCC, %ymm3, %ymm1, %ymm1
    vpermq $0x4E, %ymm0, %ymm2
    vpaddq %ymm2, %ymm0, %ymm2
    vpblendd $0xF0, %ymm0, %ymm2, %ymm0
    vpermq $0x44, %ymm0, %ymm2
    vpsllvq 384(%rcx), %ymm0, %ymm3
    vpsrlvq 416(%rcx), %ymm0, %ymm4
    vpor %ymm4, %ymm3, %ymm3
    vpxor %ymm2, %ymm3, %ymm3
    vpblendd $0xF0, %ymm3, %ymm0, %ymm0
    vpermq $0x4E, %ymm1, %ymm2
    vpaddq %ymm2, %ymm1, %ymm2
    vpblendd $0xF0, %ymm1, %ymm2, %ymm1
    vpermq $0x44, %ymm1, %ymm2
    vpsllvq 448(%rcx), %ymm1, %ymm3
    vpsrlvq 480(%rcx), %ymm1, %ymm4
    vpor %ymm4, %ymm3, %ymm3
    vpxor %ymm2, %ymm3, %ymm3
    vpblendd $0xF0, %ymm3, %ymm1, %ymm1
    vpaddq %ymm1, %ymm0, %ymm0
    vpsllvq 512(%rcx), %ymm1, %ymm2
    vpsrlvq 544(%rcx), %ymm1, %ymm3
    vpor %ymm3, %ymm2, %ymm1
    vpxor %ymm0, %ymm1, %ymm1
    addq $320, %r8
    decq %r9
    jnz .Labsorb_avx2_rnd
    decq %rdx
    jnz .Labsorb_avx2_blk
    vmovdqu %ymm0, 0(%rdi)
    vmovdqu %ymm1, 32(%rdi)
.Labsorb_avx2_done:
    vpxor %ymm0, %ymm0, %ymm0
    vpxor %ymm1, %ymm1, %ymm1
    vpxor %ymm2, %ymm2, %ymm2
    vpxor %ymm3, %ymm3, %ymm3
    vpxor %ymm4, %ymm4, %ymm4
    vpxor %ymm5, %ymm5, %ymm5
    vpxor %ymm6, %ymm6, %ymm6
    vpxor %ymm7, %ymm7, %ymm7
    vpxor %ymm8, %ymm8, %ymm8
    vpxor %ymm9, %ymm9, %ymm9
#if defined(_WIN64)
    vmovdqu 16(%rsp), %xmm6
    movq $0, 16(%rsp)
    movq $0, 24(%rsp)
    vmovdqu 32(%rsp), %xmm7
    movq $0, 32(%rsp)
    movq $0, 40(%rsp)
    vmovdqu 48(%rsp), %xmm8
    movq $0, 48(%rsp)
    movq $0, 56(%rsp)
    vmovdqu 64(%rsp), %xmm9
    movq $0, 64(%rsp)
    movq $0, 72(%rsp)
    movq 0(%rsp), %rdi
    movq $0, 0(%rsp)
    movq 8(%rsp), %rsi
    movq $0, 8(%rsp)
    addq $88, %rsp
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %rcx, %rcx
    xorq %rdx, %rdx
#else
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %rdi, %rdi
    xorq %rsi, %rsi
#endif
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_origami_absorb_avx2)

OHQC_FUNC_START(ohqc_origami_absorb_pclmul)
#if defined(_WIN64)
    subq $56, %rsp
    movq %rdi, 0(%rsp)
    movq %rsi, 8(%rsp)
    movdqu %xmm6, 16(%rsp)
    movdqu %xmm7, 32(%rsp)
    movq %rcx, %rdi
    movq %rdx, %rsi
    movq %r8, %r10
    movq %r9, %rcx
#else
    movq %rdx, %r10
#endif
    movdqa 0(%rcx), %xmm5
    movdqa 32(%rcx), %xmm6
    movdqa 64(%rcx), %xmm7
    leaq 576(%rcx), %r8
    testq %r10, %r10
    jz .Labsorb_pclmul_done
.Labsorb_pclmul_blk:
    movdqu 0(%rsi), %xmm0
    movdqu 16(%rsi), %xmm1
    movdqu 0(%rdi), %xmm2
    movdqu 16(%rdi), %xmm3
    pxor %xmm0, %xmm2
    pxor %xmm1, %xmm3
    movdqu %xmm2, 0(%rdi)
    movdqu %xmm3, 16(%rdi)
    addq $32, %rsi
    movq $16, %r9
.Labsorb_pclmul_rnd:
    movq 0(%rdi), %rax
    xorq 0(%r8), %rax
    movq %rax, %rdx
    imulq %rdx, %rdx
    orq 64(%r8), %rdx
    addq %rdx, %rax
    movq %rax, 0(%rdi)
    movq 8(%rdi), %rax
    xorq 8(%r8), %rax
    movq %rax, %rdx
    imulq %rdx, %rdx
    orq 72(%r8), %rdx
    addq %rdx, %rax
    movq %rax, 8(%rdi)
    movq 16(%rdi), %rax
    xorq 16(%r8), %rax
    movq %rax, %rdx
    imulq %rdx, %rdx
    orq 80(%r8), %rdx
    addq %rdx, %rax
    movq %rax, 16(%rdi)
    movq 24(%rdi), %rax
    xorq 24(%r8), %rax
    movq %rax, %rdx
    imulq %rdx, %rdx
    orq 88(%r8), %rdx
    addq %rdx, %rax
    movq %rax, 24(%rdi)
    movq 32(%rdi), %rax
    xorq 32(%r8), %rax
    movq %rax, %rdx
    imulq %rdx, %rdx
    orq 96(%r8), %rdx
    addq %rdx, %rax
    movq %rax, 32(%rdi)
    movq 40(%rdi), %rax
    xorq 40(%r8), %rax
    movq %rax, %rdx
    imulq %rdx, %rdx
    orq 104(%r8), %rdx
    addq %rdx, %rax
    movq %rax, 40(%rdi)
    movq 48(%rdi), %rax
    xorq 48(%r8), %rax
    movq %rax, %rdx
    imulq %rdx, %rdx
    orq 112(%r8), %rdx
    addq %rdx, %rax
    movq %rax, 48(%rdi)
    movq 56(%rdi), %rax
    xorq 56(%r8), %rax
    movq %rax, %rdx
    imulq %rdx, %rdx
    orq 120(%r8), %rdx
    addq %rdx, %rax
    movq %rax, 56(%rdi)
    movdqu 0(%rdi), %xmm0
    movdqa %xmm0, %xmm1
    pand %xmm5, %xmm1
    movdqa %xmm0, %xmm2
    psrlw $4, %xmm2
    pand %xmm5, %xmm2
    movdqa %xmm6, %xmm3
    pshufb %xmm1, %xmm3
    psllw $4, %xmm3
    movdqa %xmm6, %xmm4
    pshufb %xmm2, %xmm4
    por %xmm4, %xmm3
    pshufb %xmm7, %xmm3
    movdqu %xmm3, 0(%rdi)
    movdqu 16(%rdi), %xmm0
    movdqa %xmm0, %xmm1
    pand %xmm5, %xmm1
    movdqa %xmm0, %xmm2
    psrlw $4, %xmm2
    pand %xmm5, %xmm2
    movdqa %xmm6, %xmm3
    pshufb %xmm1, %xmm3
    psllw $4, %xmm3
    movdqa %xmm6, %xmm4
    pshufb %xmm2, %xmm4
    por %xmm4, %xmm3
    pshufb %xmm7, %xmm3
    movdqu %xmm3, 16(%rdi)
    movdqu 32(%rdi), %xmm0
    movdqa %xmm0, %xmm1
    pand %xmm5, %xmm1
    movdqa %xmm0, %xmm2
    psrlw $4, %xmm2
    pand %xmm5, %xmm2
    movdqa %xmm6, %xmm3
    pshufb %xmm1, %xmm3
    psllw $4, %xmm3
    movdqa %xmm6, %xmm4
    pshufb %xmm2, %xmm4
    por %xmm4, %xmm3
    pshufb %xmm7, %xmm3
    movdqu %xmm3, 32(%rdi)
    movdqu 48(%rdi), %xmm0
    movdqa %xmm0, %xmm1
    pand %xmm5, %xmm1
    movdqa %xmm0, %xmm2
    psrlw $4, %xmm2
    pand %xmm5, %xmm2
    movdqa %xmm6, %xmm3
    pshufb %xmm1, %xmm3
    psllw $4, %xmm3
    movdqa %xmm6, %xmm4
    pshufb %xmm2, %xmm4
    por %xmm4, %xmm3
    pshufb %xmm7, %xmm3
    movdqu %xmm3, 48(%rdi)
    movq 0(%rdi), %rax
    movq 192(%r8), %rcx
    subq %rax, %rcx
    cmpq 128(%r8), %rax
    sbbq %rdx, %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rax, 0(%rdi)
    movq 8(%rdi), %rax
    rolq $11, %rax
    movq 200(%r8), %rcx
    subq %rax, %rcx
    cmpq 136(%r8), %rax
    sbbq %rdx, %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rax, 8(%rdi)
    movq 16(%rdi), %rax
    rolq $23, %rax
    movq 208(%r8), %rcx
    subq %rax, %rcx
    cmpq 144(%r8), %rax
    sbbq %rdx, %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rax, 16(%rdi)
    movq 24(%rdi), %rax
    rolq $37, %rax
    movq 216(%r8), %rcx
    subq %rax, %rcx
    cmpq 152(%r8), %rax
    sbbq %rdx, %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rax, 24(%rdi)
    movq 32(%rdi), %rax
    rolq $7, %rax
    movq 224(%r8), %rcx
    subq %rax, %rcx
    cmpq 160(%r8), %rax
    sbbq %rdx, %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rax, 32(%rdi)
    movq 40(%rdi), %rax
    rolq $19, %rax
    movq 232(%r8), %rcx
    subq %rax, %rcx
    cmpq 168(%r8), %rax
    sbbq %rdx, %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rax, 40(%rdi)
    movq 48(%rdi), %rax
    rolq $31, %rax
    movq 240(%r8), %rcx
    subq %rax, %rcx
    cmpq 176(%r8), %rax
    sbbq %rdx, %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rax, 48(%rdi)
    movq 56(%rdi), %rax
    rolq $43, %rax
    movq 248(%r8), %rcx
    subq %rax, %rcx
    cmpq 184(%r8), %rax
    sbbq %rdx, %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rax, 56(%rdi)
    movq 0(%rdi), %rax
    movq 8(%rdi), %rcx
    leaq (%rax, %rcx), %rdx
    cmpq 256(%r8), %rdx
    sbbq %r11, %r11
    movq %rax, %rdx
    xorq %rcx, %rdx
    andq %r11, %rdx
    xorq %rdx, %rax
    xorq %rdx, %rcx
    addq %rcx, %rax
    rolq $13, %rcx
    xorq %rax, %rcx
    movq %rax, 0(%rdi)
    movq %rcx, 8(%rdi)
    movq 16(%rdi), %rax
    movq 24(%rdi), %rcx
    leaq (%rax, %rcx), %rdx
    cmpq 256(%r8), %rdx
    sbbq %r11, %r11
    movq %rax, %rdx
    xorq %rcx, %rdx
    andq %r11, %rdx
    xorq %rdx, %rax
    xorq %rdx, %rcx
    addq %rcx, %rax
    rolq $29, %rcx
    xorq %rax, %rcx
    movq %rax, 16(%rdi)
    movq %rcx, 24(%rdi)
    movq 32(%rdi), %rax
    movq 40(%rdi), %rcx
    leaq (%rax, %rcx), %rdx
    cmpq 256(%r8), %rdx
    sbbq %r11, %r11
    movq %rax, %rdx
    xorq %rcx, %rdx
    andq %r11, %rdx
    xorq %rdx, %rax
    xorq %rdx, %rcx
    addq %rcx, %rax
    rolq $41, %rcx
    xorq %rax, %rcx
    movq %rax, 32(%rdi)
    movq %rcx, 40(%rdi)
    movq 48(%rdi), %rax
    movq 56(%rdi), %rcx
    leaq (%rax, %rcx), %rdx
    cmpq 256(%r8), %rdx
    sbbq %r11, %r11
    movq %rax, %rdx
    xorq %rcx, %rdx
    andq %r11, %rdx
    xorq %rdx, %rax
    xorq %rdx, %rcx
    addq %rcx, %rax
    rolq $53, %rcx
    xorq %rax, %rcx
    movq %rax, 48(%rdi)
    movq %rcx, 56(%rdi)
    movq 0(%rdi), %rax
    movq 16(%rdi), %rcx
    addq %rcx, %rax
    rolq $17, %rcx
    xorq %rax, %rcx
    movq %rax, 0(%rdi)
    movq %rcx, 16(%rdi)
    movq 8(%rdi), %rax
    movq 24(%rdi), %rcx
    addq %rcx, %rax
    rolq $31, %rcx
    xorq %rax, %rcx
    movq %rax, 8(%rdi)
    movq %rcx, 24(%rdi)
    movq 32(%rdi), %rax
    movq 48(%rdi), %rcx
    addq %rcx, %rax
    rolq $47, %rcx
    xorq %rax, %rcx
    movq %rax, 32(%rdi)
    movq %rcx, 48(%rdi)
    movq 40(%rdi), %rax
    movq 56(%rdi), %rcx
    addq %rcx, %rax
    rolq $59, %rcx
    xorq %rax, %rcx
    movq %rax, 40(%rdi)
    movq %rcx, 56(%rdi)
    movq 0(%rdi), %rax
    movq 32(%rdi), %rcx
    addq %rcx, %rax
    rolq $19, %rcx
    xorq %rax, %rcx
    movq %rax, 0(%rdi)
    movq %rcx, 32(%rdi)
    movq 8(%rdi), %rax
    movq 40(%rdi), %rcx
    addq %rcx, %rax
    rolq $37, %rcx
    xorq %rax, %rcx
    movq %rax, 8(%rdi)
    movq %rcx, 40(%rdi)
    movq 16(%rdi), %rax
    movq 48(%rdi), %rcx
    addq %rcx, %rax
    rolq $43, %rcx
    xorq %rax, %rcx
    movq %rax, 16(%rdi)
    movq %rcx, 48(%rdi)
    movq 24(%rdi), %rax
    movq 56(%rdi), %rcx
    addq %rcx, %rax
    rolq $61, %rcx
    xorq %rax, %rcx
    movq %rax, 24(%rdi)
    movq %rcx, 56(%rdi)
    addq $320, %r8
    decq %r9
    jnz .Labsorb_pclmul_rnd
    subq $5120, %r8
    decq %r10
    jnz .Labsorb_pclmul_blk
.Labsorb_pclmul_done:
    pxor %xmm0, %xmm0
    pxor %xmm1, %xmm1
    pxor %xmm2, %xmm2
    pxor %xmm3, %xmm3
    pxor %xmm4, %xmm4
    pxor %xmm5, %xmm5
    pxor %xmm6, %xmm6
    pxor %xmm7, %xmm7
#if defined(_WIN64)
    movdqu 16(%rsp), %xmm6
    movq $0, 16(%rsp)
    movq $0, 24(%rsp)
    movdqu 32(%rsp), %xmm7
    movq $0, 32(%rsp)
    movq $0, 40(%rsp)
    movq 0(%rsp), %rdi
    movq $0, 0(%rsp)
    movq 8(%rsp), %rsi
    movq $0, 8(%rsp)
    addq $56, %rsp
    xorq %r10, %r10
    xorq %r11, %r11
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
#else
    xorq %r10, %r10
    xorq %r11, %r11
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdi, %rdi
    xorq %rdx, %rdx
    xorq %rsi, %rsi
#endif
    ret
OHQC_FUNC_END(ohqc_origami_absorb_pclmul)

OHQC_FUNC_START(ohqc_origami_counter_xor8x_avx512)
#if defined(_WIN64)
    subq $24, %rsp
    movq %rdi, 0(%rsp)
    movq %rsi, 8(%rsp)
    movq %rcx, %rdi
    movq %rdx, %rsi
    movq %r8, %rdx
    movq %r9, %rcx
    movq 64(%rsp), %r8
#endif
    vmovdqa64 0(%r8), %zmm24
    vmovdqa64 64(%r8), %zmm25
    vmovdqu64 0(%rdx), %zmm26
    movl $8, %eax
    vmovq %rax, %xmm0
    vpbroadcastq %xmm0, %zmm27
    vpbroadcastq 0(%rdi), %zmm28
    vpbroadcastq 8(%rdi), %zmm29
    vpbroadcastq 16(%rdi), %zmm30
    vpbroadcastq 24(%rdi), %zmm31
    testq %rcx, %rcx
    jz .Lctr8x_avx512_done
.Lctr8x_avx512_oct:
    vmovdqa64 %zmm28, %zmm16
    vmovdqa64 %zmm29, %zmm17
    vmovdqa64 %zmm30, %zmm18
    vmovdqa64 %zmm31, %zmm19
    vpbroadcastq 32(%rdi), %zmm20
    vpbroadcastq 40(%rdi), %zmm21
    vpbroadcastq 48(%rdi), %zmm22
    vpbroadcastq 56(%rdi), %zmm23
    vpxorq %zmm26, %zmm20, %zmm20
    vgf2p8affineqb $0x00, %zmm24, %zmm26, %zmm0
    vpshufb %zmm25, %zmm0, %zmm0
    vpxorq %zmm0, %zmm21, %zmm21
    vpaddq %zmm27, %zmm26, %zmm26
    leaq 384(%r8), %r9
    movq $16, %r10
.Lctr8x_avx512_rnd:
    vpbroadcastq 0(%r9), %zmm0
    vpxorq %zmm0, %zmm16, %zmm16
    vpbroadcastq 8(%r9), %zmm1
    vpxorq %zmm1, %zmm17, %zmm17
    vpbroadcastq 16(%r9), %zmm2
    vpxorq %zmm2, %zmm18, %zmm18
    vpbroadcastq 24(%r9), %zmm3
    vpxorq %zmm3, %zmm19, %zmm19
    vpmullq %zmm16, %zmm16, %zmm0
    vpmullq %zmm17, %zmm17, %zmm1
    vpmullq %zmm18, %zmm18, %zmm2
    vpmullq %zmm19, %zmm19, %zmm3
    vpbroadcastq 64(%r9), %zmm4
    vporq %zmm4, %zmm0, %zmm0
    vpaddq %zmm0, %zmm16, %zmm16
    vpbroadcastq 72(%r9), %zmm4
    vporq %zmm4, %zmm1, %zmm1
    vpaddq %zmm1, %zmm17, %zmm17
    vpbroadcastq 80(%r9), %zmm4
    vporq %zmm4, %zmm2, %zmm2
    vpaddq %zmm2, %zmm18, %zmm18
    vpbroadcastq 88(%r9), %zmm4
    vporq %zmm4, %zmm3, %zmm3
    vpaddq %zmm3, %zmm19, %zmm19
    vgf2p8affineqb $0x00, %zmm24, %zmm16, %zmm16
    vgf2p8affineqb $0x00, %zmm24, %zmm17, %zmm17
    vgf2p8affineqb $0x00, %zmm24, %zmm18, %zmm18
    vgf2p8affineqb $0x00, %zmm24, %zmm19, %zmm19
    vpshufb %zmm25, %zmm16, %zmm16
    vpshufb %zmm25, %zmm17, %zmm17
    vprolq $11, %zmm17, %zmm17
    vpshufb %zmm25, %zmm18, %zmm18
    vprolq $23, %zmm18, %zmm18
    vpshufb %zmm25, %zmm19, %zmm19
    vprolq $37, %zmm19, %zmm19
    vpbroadcastq 192(%r9), %zmm0
    vpcmpuq $2, %zmm0, %zmm16, %k1
    vpsubq %zmm16, %zmm0, %zmm5
    vpblendmq %zmm5, %zmm16, %zmm16{%k1}
    vpbroadcastq 200(%r9), %zmm1
    vpcmpuq $2, %zmm1, %zmm17, %k2
    vpsubq %zmm17, %zmm1, %zmm5
    vpblendmq %zmm5, %zmm17, %zmm17{%k2}
    vpbroadcastq 208(%r9), %zmm2
    vpcmpuq $2, %zmm2, %zmm18, %k1
    vpsubq %zmm18, %zmm2, %zmm5
    vpblendmq %zmm5, %zmm18, %zmm18{%k1}
    vpbroadcastq 216(%r9), %zmm3
    vpcmpuq $2, %zmm3, %zmm19, %k2
    vpsubq %zmm19, %zmm3, %zmm5
    vpblendmq %zmm5, %zmm19, %zmm19{%k2}
    vpbroadcastq 32(%r9), %zmm0
    vpxorq %zmm0, %zmm20, %zmm20
    vpbroadcastq 40(%r9), %zmm1
    vpxorq %zmm1, %zmm21, %zmm21
    vpbroadcastq 48(%r9), %zmm2
    vpxorq %zmm2, %zmm22, %zmm22
    vpbroadcastq 56(%r9), %zmm3
    vpxorq %zmm3, %zmm23, %zmm23
    vpmullq %zmm20, %zmm20, %zmm0
    vpmullq %zmm21, %zmm21, %zmm1
    vpmullq %zmm22, %zmm22, %zmm2
    vpmullq %zmm23, %zmm23, %zmm3
    vpbroadcastq 96(%r9), %zmm4
    vporq %zmm4, %zmm0, %zmm0
    vpaddq %zmm0, %zmm20, %zmm20
    vpbroadcastq 104(%r9), %zmm4
    vporq %zmm4, %zmm1, %zmm1
    vpaddq %zmm1, %zmm21, %zmm21
    vpbroadcastq 112(%r9), %zmm4
    vporq %zmm4, %zmm2, %zmm2
    vpaddq %zmm2, %zmm22, %zmm22
    vpbroadcastq 120(%r9), %zmm4
    vporq %zmm4, %zmm3, %zmm3
    vpaddq %zmm3, %zmm23, %zmm23
    vgf2p8affineqb $0x00, %zmm24, %zmm20, %zmm20
    vgf2p8affineqb $0x00, %zmm24, %zmm21, %zmm21
    vgf2p8affineqb $0x00, %zmm24, %zmm22, %zmm22
    vgf2p8affineqb $0x00, %zmm24, %zmm23, %zmm23
    vpshufb %zmm25, %zmm20, %zmm20
    vprolq $7, %zmm20, %zmm20
    vpshufb %zmm25, %zmm21, %zmm21
    vprolq $19, %zmm21, %zmm21
    vpshufb %zmm25, %zmm22, %zmm22
    vprolq $31, %zmm22, %zmm22
    vpshufb %zmm25, %zmm23, %zmm23
    vprolq $43, %zmm23, %zmm23
    vpbroadcastq 224(%r9), %zmm0
    vpcmpuq $2, %zmm0, %zmm20, %k1
    vpsubq %zmm20, %zmm0, %zmm5
    vpblendmq %zmm5, %zmm20, %zmm20{%k1}
    vpbroadcastq 232(%r9), %zmm1
    vpcmpuq $2, %zmm1, %zmm21, %k2
    vpsubq %zmm21, %zmm1, %zmm5
    vpblendmq %zmm5, %zmm21, %zmm21{%k2}
    vpbroadcastq 240(%r9), %zmm2
    vpcmpuq $2, %zmm2, %zmm22, %k1
    vpsubq %zmm22, %zmm2, %zmm5
    vpblendmq %zmm5, %zmm22, %zmm22{%k1}
    vpbroadcastq 248(%r9), %zmm3
    vpcmpuq $2, %zmm3, %zmm23, %k2
    vpsubq %zmm23, %zmm3, %zmm5
    vpblendmq %zmm5, %zmm23, %zmm23{%k2}
    vpbroadcastq 256(%r9), %zmm4
    vpaddq %zmm17, %zmm16, %zmm0
    vpcmpuq $1, %zmm4, %zmm0, %k1
    vpblendmq %zmm16, %zmm17, %zmm17{%k1}
    vmovdqa64 %zmm0, %zmm16
    vprolq $13, %zmm17, %zmm17
    vpxorq %zmm16, %zmm17, %zmm17
    vpaddq %zmm19, %zmm18, %zmm1
    vpcmpuq $1, %zmm4, %zmm1, %k2
    vpblendmq %zmm18, %zmm19, %zmm19{%k2}
    vmovdqa64 %zmm1, %zmm18
    vprolq $29, %zmm19, %zmm19
    vpxorq %zmm18, %zmm19, %zmm19
    vpaddq %zmm21, %zmm20, %zmm2
    vpcmpuq $1, %zmm4, %zmm2, %k1
    vpblendmq %zmm20, %zmm21, %zmm21{%k1}
    vmovdqa64 %zmm2, %zmm20
    vprolq $41, %zmm21, %zmm21
    vpxorq %zmm20, %zmm21, %zmm21
    vpaddq %zmm23, %zmm22, %zmm3
    vpcmpuq $1, %zmm4, %zmm3, %k2
    vpblendmq %zmm22, %zmm23, %zmm23{%k2}
    vmovdqa64 %zmm3, %zmm22
    vprolq $53, %zmm23, %zmm23
    vpxorq %zmm22, %zmm23, %zmm23
    vpaddq %zmm18, %zmm16, %zmm16
    vprolq $17, %zmm18, %zmm18
    vpxorq %zmm16, %zmm18, %zmm18
    vpaddq %zmm19, %zmm17, %zmm17
    vprolq $31, %zmm19, %zmm19
    vpxorq %zmm17, %zmm19, %zmm19
    vpaddq %zmm22, %zmm20, %zmm20
    vprolq $47, %zmm22, %zmm22
    vpxorq %zmm20, %zmm22, %zmm22
    vpaddq %zmm23, %zmm21, %zmm21
    vprolq $59, %zmm23, %zmm23
    vpxorq %zmm21, %zmm23, %zmm23
    vpaddq %zmm20, %zmm16, %zmm16
    vprolq $19, %zmm20, %zmm20
    vpxorq %zmm16, %zmm20, %zmm20
    vpaddq %zmm21, %zmm17, %zmm17
    vprolq $37, %zmm21, %zmm21
    vpxorq %zmm17, %zmm21, %zmm21
    vpaddq %zmm22, %zmm18, %zmm18
    vprolq $43, %zmm22, %zmm22
    vpxorq %zmm18, %zmm22, %zmm22
    vpaddq %zmm23, %zmm19, %zmm19
    vprolq $61, %zmm23, %zmm23
    vpxorq %zmm19, %zmm23, %zmm23
    addq $320, %r9
    decq %r10
    jnz .Lctr8x_avx512_rnd
    vpunpcklqdq %zmm17, %zmm16, %zmm0
    vpunpckhqdq %zmm17, %zmm16, %zmm1
    vpunpcklqdq %zmm19, %zmm18, %zmm2
    vpunpckhqdq %zmm19, %zmm18, %zmm3
    vshufi64x2 $0x44, %zmm2, %zmm0, %zmm4
    vshufi64x2 $0xEE, %zmm2, %zmm0, %zmm5
    vshufi64x2 $0x44, %zmm3, %zmm1, %zmm16
    vshufi64x2 $0xEE, %zmm3, %zmm1, %zmm17
    vshufi64x2 $0x88, %zmm16, %zmm4, %zmm0
    vshufi64x2 $0xDD, %zmm16, %zmm4, %zmm1
    vshufi64x2 $0x88, %zmm17, %zmm5, %zmm2
    vshufi64x2 $0xDD, %zmm17, %zmm5, %zmm3
    vmovdqu64 0(%rsi), %zmm4
    vmovdqu64 64(%rsi), %zmm5
    vmovdqu64 128(%rsi), %zmm16
    vmovdqu64 192(%rsi), %zmm17
    vpxorq %zmm0, %zmm4, %zmm4
    vpxorq %zmm1, %zmm5, %zmm5
    vpxorq %zmm2, %zmm16, %zmm16
    vpxorq %zmm3, %zmm17, %zmm17
    vmovdqu64 %zmm4, 0(%rsi)
    vmovdqu64 %zmm5, 64(%rsi)
    vmovdqu64 %zmm16, 128(%rsi)
    vmovdqu64 %zmm17, 192(%rsi)
    addq $256, %rsi
    decq %rcx
    jnz .Lctr8x_avx512_oct
.Lctr8x_avx512_done:
    kxorw %k1, %k1, %k1
    kxorw %k2, %k2, %k2
    vpxord %zmm0, %zmm0, %zmm0
    vpxord %zmm1, %zmm1, %zmm1
    vpxord %zmm2, %zmm2, %zmm2
    vpxord %zmm3, %zmm3, %zmm3
    vpxord %zmm4, %zmm4, %zmm4
    vpxord %zmm5, %zmm5, %zmm5
    vpxord %zmm16, %zmm16, %zmm16
    vpxord %zmm17, %zmm17, %zmm17
    vpxord %zmm18, %zmm18, %zmm18
    vpxord %zmm19, %zmm19, %zmm19
    vpxord %zmm20, %zmm20, %zmm20
    vpxord %zmm21, %zmm21, %zmm21
    vpxord %zmm22, %zmm22, %zmm22
    vpxord %zmm23, %zmm23, %zmm23
    vpxord %zmm24, %zmm24, %zmm24
    vpxord %zmm25, %zmm25, %zmm25
    vpxord %zmm26, %zmm26, %zmm26
    vpxord %zmm27, %zmm27, %zmm27
    vpxord %zmm28, %zmm28, %zmm28
    vpxord %zmm29, %zmm29, %zmm29
    vpxord %zmm30, %zmm30, %zmm30
    vpxord %zmm31, %zmm31, %zmm31
#if defined(_WIN64)
    movq 0(%rsp), %rdi
    movq $0, 0(%rsp)
    movq 8(%rsp), %rsi
    movq $0, 8(%rsp)
    addq $24, %rsp
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
#else
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %rdi, %rdi
    xorq %rsi, %rsi
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
#endif
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_origami_counter_xor8x_avx512)

OHQC_FUNC_START(ohqc_origami_counter_xor4x_avx2)
#if defined(_WIN64)
    subq $184, %rsp
    movq %rdi, 0(%rsp)
    movq %rsi, 8(%rsp)
    vmovdqu %xmm6, 16(%rsp)
    vmovdqu %xmm7, 32(%rsp)
    vmovdqu %xmm8, 48(%rsp)
    vmovdqu %xmm9, 64(%rsp)
    vmovdqu %xmm10, 80(%rsp)
    vmovdqu %xmm11, 96(%rsp)
    vmovdqu %xmm12, 112(%rsp)
    vmovdqu %xmm13, 128(%rsp)
    vmovdqu %xmm14, 144(%rsp)
    vmovdqu %xmm15, 160(%rsp)
    movq %rcx, %rdi
    movq %rdx, %rsi
    movq %r8, %rdx
    movq %r9, %rcx
    movq 224(%rsp), %r8
#endif
    vmovdqu 0(%rdx), %ymm11
    vmovdqa 0(%r8), %ymm12
    vmovdqa 32(%r8), %ymm13
    vmovdqa 64(%r8), %ymm14
    vmovdqa 96(%r8), %ymm15
    testq %rcx, %rcx
    jz .Lctr4x_avx2_done
.Lctr4x_avx2_quad:
    vpbroadcastq 0(%rdi), %ymm0
    vpbroadcastq 8(%rdi), %ymm1
    vpbroadcastq 16(%rdi), %ymm2
    vpbroadcastq 24(%rdi), %ymm3
    vpbroadcastq 32(%rdi), %ymm4
    vpbroadcastq 40(%rdi), %ymm5
    vpbroadcastq 48(%rdi), %ymm6
    vpbroadcastq 56(%rdi), %ymm7
    vpxor %ymm11, %ymm4, %ymm4
    vpand %ymm12, %ymm11, %ymm8
    vpsrlw $4, %ymm11, %ymm9
    vpand %ymm12, %ymm9, %ymm9
    vpshufb %ymm8, %ymm13, %ymm8
    vpsllw $4, %ymm8, %ymm8
    vpshufb %ymm9, %ymm13, %ymm9
    vpor %ymm9, %ymm8, %ymm8
    vpshufb %ymm14, %ymm8, %ymm8
    vpxor %ymm8, %ymm5, %ymm5
    vpcmpeqq %ymm8, %ymm8, %ymm8
    vpsllq $2, %ymm8, %ymm8
    vpsubq %ymm8, %ymm11, %ymm11
    leaq 576(%r8), %r9
    movq $16, %r10
.Lctr4x_avx2_rnd:
    vpbroadcastq 0(%r9), %ymm8
    vpxor %ymm8, %ymm0, %ymm0
    vpmuludq %ymm0, %ymm0, %ymm8
    vpsrlq $32, %ymm0, %ymm9
    vpmuludq %ymm9, %ymm0, %ymm9
    vpsllq $33, %ymm9, %ymm9
    vpaddq %ymm9, %ymm8, %ymm8
    vpbroadcastq 64(%r9), %ymm9
    vpor %ymm9, %ymm8, %ymm8
    vpaddq %ymm8, %ymm0, %ymm0
    vpand %ymm12, %ymm0, %ymm8
    vpsrlw $4, %ymm0, %ymm9
    vpand %ymm12, %ymm9, %ymm9
    vpshufb %ymm8, %ymm13, %ymm8
    vpsllw $4, %ymm8, %ymm8
    vpshufb %ymm9, %ymm13, %ymm9
    vpor %ymm9, %ymm8, %ymm0
    vpshufb %ymm14, %ymm0, %ymm0
    vpxor %ymm15, %ymm0, %ymm8
    vpbroadcastq 128(%r9), %ymm9
    vpxor %ymm15, %ymm9, %ymm9
    vpcmpgtq %ymm8, %ymm9, %ymm8
    vpbroadcastq 192(%r9), %ymm9
    vpsubq %ymm0, %ymm9, %ymm9
    vpxor %ymm0, %ymm9, %ymm9
    vpand %ymm8, %ymm9, %ymm9
    vpxor %ymm9, %ymm0, %ymm0
    vpbroadcastq 8(%r9), %ymm8
    vpxor %ymm8, %ymm1, %ymm1
    vpmuludq %ymm1, %ymm1, %ymm8
    vpsrlq $32, %ymm1, %ymm9
    vpmuludq %ymm9, %ymm1, %ymm9
    vpsllq $33, %ymm9, %ymm9
    vpaddq %ymm9, %ymm8, %ymm8
    vpbroadcastq 72(%r9), %ymm9
    vpor %ymm9, %ymm8, %ymm8
    vpaddq %ymm8, %ymm1, %ymm1
    vpand %ymm12, %ymm1, %ymm8
    vpsrlw $4, %ymm1, %ymm9
    vpand %ymm12, %ymm9, %ymm9
    vpshufb %ymm8, %ymm13, %ymm8
    vpsllw $4, %ymm8, %ymm8
    vpshufb %ymm9, %ymm13, %ymm9
    vpor %ymm9, %ymm8, %ymm1
    vpshufb %ymm14, %ymm1, %ymm1
    vpsllq $11, %ymm1, %ymm8
    vpsrlq $53, %ymm1, %ymm9
    vpor %ymm9, %ymm8, %ymm1
    vpxor %ymm15, %ymm1, %ymm8
    vpbroadcastq 136(%r9), %ymm9
    vpxor %ymm15, %ymm9, %ymm9
    vpcmpgtq %ymm8, %ymm9, %ymm8
    vpbroadcastq 200(%r9), %ymm9
    vpsubq %ymm1, %ymm9, %ymm9
    vpxor %ymm1, %ymm9, %ymm9
    vpand %ymm8, %ymm9, %ymm9
    vpxor %ymm9, %ymm1, %ymm1
    vpbroadcastq 16(%r9), %ymm8
    vpxor %ymm8, %ymm2, %ymm2
    vpmuludq %ymm2, %ymm2, %ymm8
    vpsrlq $32, %ymm2, %ymm9
    vpmuludq %ymm9, %ymm2, %ymm9
    vpsllq $33, %ymm9, %ymm9
    vpaddq %ymm9, %ymm8, %ymm8
    vpbroadcastq 80(%r9), %ymm9
    vpor %ymm9, %ymm8, %ymm8
    vpaddq %ymm8, %ymm2, %ymm2
    vpand %ymm12, %ymm2, %ymm8
    vpsrlw $4, %ymm2, %ymm9
    vpand %ymm12, %ymm9, %ymm9
    vpshufb %ymm8, %ymm13, %ymm8
    vpsllw $4, %ymm8, %ymm8
    vpshufb %ymm9, %ymm13, %ymm9
    vpor %ymm9, %ymm8, %ymm2
    vpshufb %ymm14, %ymm2, %ymm2
    vpsllq $23, %ymm2, %ymm8
    vpsrlq $41, %ymm2, %ymm9
    vpor %ymm9, %ymm8, %ymm2
    vpxor %ymm15, %ymm2, %ymm8
    vpbroadcastq 144(%r9), %ymm9
    vpxor %ymm15, %ymm9, %ymm9
    vpcmpgtq %ymm8, %ymm9, %ymm8
    vpbroadcastq 208(%r9), %ymm9
    vpsubq %ymm2, %ymm9, %ymm9
    vpxor %ymm2, %ymm9, %ymm9
    vpand %ymm8, %ymm9, %ymm9
    vpxor %ymm9, %ymm2, %ymm2
    vpbroadcastq 24(%r9), %ymm8
    vpxor %ymm8, %ymm3, %ymm3
    vpmuludq %ymm3, %ymm3, %ymm8
    vpsrlq $32, %ymm3, %ymm9
    vpmuludq %ymm9, %ymm3, %ymm9
    vpsllq $33, %ymm9, %ymm9
    vpaddq %ymm9, %ymm8, %ymm8
    vpbroadcastq 88(%r9), %ymm9
    vpor %ymm9, %ymm8, %ymm8
    vpaddq %ymm8, %ymm3, %ymm3
    vpand %ymm12, %ymm3, %ymm8
    vpsrlw $4, %ymm3, %ymm9
    vpand %ymm12, %ymm9, %ymm9
    vpshufb %ymm8, %ymm13, %ymm8
    vpsllw $4, %ymm8, %ymm8
    vpshufb %ymm9, %ymm13, %ymm9
    vpor %ymm9, %ymm8, %ymm3
    vpshufb %ymm14, %ymm3, %ymm3
    vpsllq $37, %ymm3, %ymm8
    vpsrlq $27, %ymm3, %ymm9
    vpor %ymm9, %ymm8, %ymm3
    vpxor %ymm15, %ymm3, %ymm8
    vpbroadcastq 152(%r9), %ymm9
    vpxor %ymm15, %ymm9, %ymm9
    vpcmpgtq %ymm8, %ymm9, %ymm8
    vpbroadcastq 216(%r9), %ymm9
    vpsubq %ymm3, %ymm9, %ymm9
    vpxor %ymm3, %ymm9, %ymm9
    vpand %ymm8, %ymm9, %ymm9
    vpxor %ymm9, %ymm3, %ymm3
    vpbroadcastq 32(%r9), %ymm8
    vpxor %ymm8, %ymm4, %ymm4
    vpmuludq %ymm4, %ymm4, %ymm8
    vpsrlq $32, %ymm4, %ymm9
    vpmuludq %ymm9, %ymm4, %ymm9
    vpsllq $33, %ymm9, %ymm9
    vpaddq %ymm9, %ymm8, %ymm8
    vpbroadcastq 96(%r9), %ymm9
    vpor %ymm9, %ymm8, %ymm8
    vpaddq %ymm8, %ymm4, %ymm4
    vpand %ymm12, %ymm4, %ymm8
    vpsrlw $4, %ymm4, %ymm9
    vpand %ymm12, %ymm9, %ymm9
    vpshufb %ymm8, %ymm13, %ymm8
    vpsllw $4, %ymm8, %ymm8
    vpshufb %ymm9, %ymm13, %ymm9
    vpor %ymm9, %ymm8, %ymm4
    vpshufb %ymm14, %ymm4, %ymm4
    vpsllq $7, %ymm4, %ymm8
    vpsrlq $57, %ymm4, %ymm9
    vpor %ymm9, %ymm8, %ymm4
    vpxor %ymm15, %ymm4, %ymm8
    vpbroadcastq 160(%r9), %ymm9
    vpxor %ymm15, %ymm9, %ymm9
    vpcmpgtq %ymm8, %ymm9, %ymm8
    vpbroadcastq 224(%r9), %ymm9
    vpsubq %ymm4, %ymm9, %ymm9
    vpxor %ymm4, %ymm9, %ymm9
    vpand %ymm8, %ymm9, %ymm9
    vpxor %ymm9, %ymm4, %ymm4
    vpbroadcastq 40(%r9), %ymm8
    vpxor %ymm8, %ymm5, %ymm5
    vpmuludq %ymm5, %ymm5, %ymm8
    vpsrlq $32, %ymm5, %ymm9
    vpmuludq %ymm9, %ymm5, %ymm9
    vpsllq $33, %ymm9, %ymm9
    vpaddq %ymm9, %ymm8, %ymm8
    vpbroadcastq 104(%r9), %ymm9
    vpor %ymm9, %ymm8, %ymm8
    vpaddq %ymm8, %ymm5, %ymm5
    vpand %ymm12, %ymm5, %ymm8
    vpsrlw $4, %ymm5, %ymm9
    vpand %ymm12, %ymm9, %ymm9
    vpshufb %ymm8, %ymm13, %ymm8
    vpsllw $4, %ymm8, %ymm8
    vpshufb %ymm9, %ymm13, %ymm9
    vpor %ymm9, %ymm8, %ymm5
    vpshufb %ymm14, %ymm5, %ymm5
    vpsllq $19, %ymm5, %ymm8
    vpsrlq $45, %ymm5, %ymm9
    vpor %ymm9, %ymm8, %ymm5
    vpxor %ymm15, %ymm5, %ymm8
    vpbroadcastq 168(%r9), %ymm9
    vpxor %ymm15, %ymm9, %ymm9
    vpcmpgtq %ymm8, %ymm9, %ymm8
    vpbroadcastq 232(%r9), %ymm9
    vpsubq %ymm5, %ymm9, %ymm9
    vpxor %ymm5, %ymm9, %ymm9
    vpand %ymm8, %ymm9, %ymm9
    vpxor %ymm9, %ymm5, %ymm5
    vpbroadcastq 48(%r9), %ymm8
    vpxor %ymm8, %ymm6, %ymm6
    vpmuludq %ymm6, %ymm6, %ymm8
    vpsrlq $32, %ymm6, %ymm9
    vpmuludq %ymm9, %ymm6, %ymm9
    vpsllq $33, %ymm9, %ymm9
    vpaddq %ymm9, %ymm8, %ymm8
    vpbroadcastq 112(%r9), %ymm9
    vpor %ymm9, %ymm8, %ymm8
    vpaddq %ymm8, %ymm6, %ymm6
    vpand %ymm12, %ymm6, %ymm8
    vpsrlw $4, %ymm6, %ymm9
    vpand %ymm12, %ymm9, %ymm9
    vpshufb %ymm8, %ymm13, %ymm8
    vpsllw $4, %ymm8, %ymm8
    vpshufb %ymm9, %ymm13, %ymm9
    vpor %ymm9, %ymm8, %ymm6
    vpshufb %ymm14, %ymm6, %ymm6
    vpsllq $31, %ymm6, %ymm8
    vpsrlq $33, %ymm6, %ymm9
    vpor %ymm9, %ymm8, %ymm6
    vpxor %ymm15, %ymm6, %ymm8
    vpbroadcastq 176(%r9), %ymm9
    vpxor %ymm15, %ymm9, %ymm9
    vpcmpgtq %ymm8, %ymm9, %ymm8
    vpbroadcastq 240(%r9), %ymm9
    vpsubq %ymm6, %ymm9, %ymm9
    vpxor %ymm6, %ymm9, %ymm9
    vpand %ymm8, %ymm9, %ymm9
    vpxor %ymm9, %ymm6, %ymm6
    vpbroadcastq 56(%r9), %ymm8
    vpxor %ymm8, %ymm7, %ymm7
    vpmuludq %ymm7, %ymm7, %ymm8
    vpsrlq $32, %ymm7, %ymm9
    vpmuludq %ymm9, %ymm7, %ymm9
    vpsllq $33, %ymm9, %ymm9
    vpaddq %ymm9, %ymm8, %ymm8
    vpbroadcastq 120(%r9), %ymm9
    vpor %ymm9, %ymm8, %ymm8
    vpaddq %ymm8, %ymm7, %ymm7
    vpand %ymm12, %ymm7, %ymm8
    vpsrlw $4, %ymm7, %ymm9
    vpand %ymm12, %ymm9, %ymm9
    vpshufb %ymm8, %ymm13, %ymm8
    vpsllw $4, %ymm8, %ymm8
    vpshufb %ymm9, %ymm13, %ymm9
    vpor %ymm9, %ymm8, %ymm7
    vpshufb %ymm14, %ymm7, %ymm7
    vpsllq $43, %ymm7, %ymm8
    vpsrlq $21, %ymm7, %ymm9
    vpor %ymm9, %ymm8, %ymm7
    vpxor %ymm15, %ymm7, %ymm8
    vpbroadcastq 184(%r9), %ymm9
    vpxor %ymm15, %ymm9, %ymm9
    vpcmpgtq %ymm8, %ymm9, %ymm8
    vpbroadcastq 248(%r9), %ymm9
    vpsubq %ymm7, %ymm9, %ymm9
    vpxor %ymm7, %ymm9, %ymm9
    vpand %ymm8, %ymm9, %ymm9
    vpxor %ymm9, %ymm7, %ymm7
    vpbroadcastq 256(%r9), %ymm10
    vpxor %ymm15, %ymm10, %ymm10
    vpaddq %ymm1, %ymm0, %ymm8
    vpxor %ymm15, %ymm8, %ymm9
    vpcmpgtq %ymm9, %ymm10, %ymm9
    vpxor %ymm1, %ymm0, %ymm0
    vpand %ymm9, %ymm0, %ymm0
    vpxor %ymm0, %ymm1, %ymm1
    vmovdqa %ymm8, %ymm0
    vpsllq $13, %ymm1, %ymm8
    vpsrlq $51, %ymm1, %ymm1
    vpor %ymm8, %ymm1, %ymm1
    vpxor %ymm0, %ymm1, %ymm1
    vpaddq %ymm3, %ymm2, %ymm8
    vpxor %ymm15, %ymm8, %ymm9
    vpcmpgtq %ymm9, %ymm10, %ymm9
    vpxor %ymm3, %ymm2, %ymm2
    vpand %ymm9, %ymm2, %ymm2
    vpxor %ymm2, %ymm3, %ymm3
    vmovdqa %ymm8, %ymm2
    vpsllq $29, %ymm3, %ymm8
    vpsrlq $35, %ymm3, %ymm3
    vpor %ymm8, %ymm3, %ymm3
    vpxor %ymm2, %ymm3, %ymm3
    vpaddq %ymm5, %ymm4, %ymm8
    vpxor %ymm15, %ymm8, %ymm9
    vpcmpgtq %ymm9, %ymm10, %ymm9
    vpxor %ymm5, %ymm4, %ymm4
    vpand %ymm9, %ymm4, %ymm4
    vpxor %ymm4, %ymm5, %ymm5
    vmovdqa %ymm8, %ymm4
    vpsllq $41, %ymm5, %ymm8
    vpsrlq $23, %ymm5, %ymm5
    vpor %ymm8, %ymm5, %ymm5
    vpxor %ymm4, %ymm5, %ymm5
    vpaddq %ymm7, %ymm6, %ymm8
    vpxor %ymm15, %ymm8, %ymm9
    vpcmpgtq %ymm9, %ymm10, %ymm9
    vpxor %ymm7, %ymm6, %ymm6
    vpand %ymm9, %ymm6, %ymm6
    vpxor %ymm6, %ymm7, %ymm7
    vmovdqa %ymm8, %ymm6
    vpsllq $53, %ymm7, %ymm8
    vpsrlq $11, %ymm7, %ymm7
    vpor %ymm8, %ymm7, %ymm7
    vpxor %ymm6, %ymm7, %ymm7
    vpaddq %ymm2, %ymm0, %ymm0
    vpsllq $17, %ymm2, %ymm8
    vpsrlq $47, %ymm2, %ymm2
    vpor %ymm8, %ymm2, %ymm2
    vpxor %ymm0, %ymm2, %ymm2
    vpaddq %ymm3, %ymm1, %ymm1
    vpsllq $31, %ymm3, %ymm8
    vpsrlq $33, %ymm3, %ymm3
    vpor %ymm8, %ymm3, %ymm3
    vpxor %ymm1, %ymm3, %ymm3
    vpaddq %ymm6, %ymm4, %ymm4
    vpsllq $47, %ymm6, %ymm8
    vpsrlq $17, %ymm6, %ymm6
    vpor %ymm8, %ymm6, %ymm6
    vpxor %ymm4, %ymm6, %ymm6
    vpaddq %ymm7, %ymm5, %ymm5
    vpsllq $59, %ymm7, %ymm8
    vpsrlq $5, %ymm7, %ymm7
    vpor %ymm8, %ymm7, %ymm7
    vpxor %ymm5, %ymm7, %ymm7
    vpaddq %ymm4, %ymm0, %ymm0
    vpsllq $19, %ymm4, %ymm8
    vpsrlq $45, %ymm4, %ymm4
    vpor %ymm8, %ymm4, %ymm4
    vpxor %ymm0, %ymm4, %ymm4
    vpaddq %ymm5, %ymm1, %ymm1
    vpsllq $37, %ymm5, %ymm8
    vpsrlq $27, %ymm5, %ymm5
    vpor %ymm8, %ymm5, %ymm5
    vpxor %ymm1, %ymm5, %ymm5
    vpaddq %ymm6, %ymm2, %ymm2
    vpsllq $43, %ymm6, %ymm8
    vpsrlq $21, %ymm6, %ymm6
    vpor %ymm8, %ymm6, %ymm6
    vpxor %ymm2, %ymm6, %ymm6
    vpaddq %ymm7, %ymm3, %ymm3
    vpsllq $61, %ymm7, %ymm8
    vpsrlq $3, %ymm7, %ymm7
    vpor %ymm8, %ymm7, %ymm7
    vpxor %ymm3, %ymm7, %ymm7
    addq $320, %r9
    decq %r10
    jnz .Lctr4x_avx2_rnd
    vpunpcklqdq %ymm1, %ymm0, %ymm8
    vpunpckhqdq %ymm1, %ymm0, %ymm9
    vpunpcklqdq %ymm3, %ymm2, %ymm10
    vpunpckhqdq %ymm3, %ymm2, %ymm0
    vperm2i128 $0x20, %ymm10, %ymm8, %ymm1
    vperm2i128 $0x20, %ymm0, %ymm9, %ymm2
    vperm2i128 $0x31, %ymm10, %ymm8, %ymm3
    vperm2i128 $0x31, %ymm0, %ymm9, %ymm4
    vmovdqu 0(%rsi), %ymm5
    vmovdqu 32(%rsi), %ymm6
    vmovdqu 64(%rsi), %ymm7
    vmovdqu 96(%rsi), %ymm8
    vpxor %ymm1, %ymm5, %ymm5
    vpxor %ymm2, %ymm6, %ymm6
    vpxor %ymm3, %ymm7, %ymm7
    vpxor %ymm4, %ymm8, %ymm8
    vmovdqu %ymm5, 0(%rsi)
    vmovdqu %ymm6, 32(%rsi)
    vmovdqu %ymm7, 64(%rsi)
    vmovdqu %ymm8, 96(%rsi)
    addq $128, %rsi
    decq %rcx
    jnz .Lctr4x_avx2_quad
.Lctr4x_avx2_done:
    vpxor %ymm0, %ymm0, %ymm0
    vpxor %ymm1, %ymm1, %ymm1
    vpxor %ymm2, %ymm2, %ymm2
    vpxor %ymm3, %ymm3, %ymm3
    vpxor %ymm4, %ymm4, %ymm4
    vpxor %ymm5, %ymm5, %ymm5
    vpxor %ymm6, %ymm6, %ymm6
    vpxor %ymm7, %ymm7, %ymm7
    vpxor %ymm8, %ymm8, %ymm8
    vpxor %ymm9, %ymm9, %ymm9
    vpxor %ymm10, %ymm10, %ymm10
    vpxor %ymm11, %ymm11, %ymm11
    vpxor %ymm12, %ymm12, %ymm12
    vpxor %ymm13, %ymm13, %ymm13
    vpxor %ymm14, %ymm14, %ymm14
    vpxor %ymm15, %ymm15, %ymm15
#if defined(_WIN64)
    vmovdqu 16(%rsp), %xmm6
    movq $0, 16(%rsp)
    movq $0, 24(%rsp)
    vmovdqu 32(%rsp), %xmm7
    movq $0, 32(%rsp)
    movq $0, 40(%rsp)
    vmovdqu 48(%rsp), %xmm8
    movq $0, 48(%rsp)
    movq $0, 56(%rsp)
    vmovdqu 64(%rsp), %xmm9
    movq $0, 64(%rsp)
    movq $0, 72(%rsp)
    vmovdqu 80(%rsp), %xmm10
    movq $0, 80(%rsp)
    movq $0, 88(%rsp)
    vmovdqu 96(%rsp), %xmm11
    movq $0, 96(%rsp)
    movq $0, 104(%rsp)
    vmovdqu 112(%rsp), %xmm12
    movq $0, 112(%rsp)
    movq $0, 120(%rsp)
    vmovdqu 128(%rsp), %xmm13
    movq $0, 128(%rsp)
    movq $0, 136(%rsp)
    vmovdqu 144(%rsp), %xmm14
    movq $0, 144(%rsp)
    movq $0, 152(%rsp)
    vmovdqu 160(%rsp), %xmm15
    movq $0, 160(%rsp)
    movq $0, 168(%rsp)
    movq 0(%rsp), %rdi
    movq $0, 0(%rsp)
    movq 8(%rsp), %rsi
    movq $0, 8(%rsp)
    addq $184, %rsp
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
#else
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %rdi, %rdi
    xorq %rsi, %rsi
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
#endif
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_origami_counter_xor4x_avx2)

OHQC_FUNC_START(ohqc_origami_counter_xor_pclmul)
#if defined(_WIN64)
    subq $88, %rsp
    movq %rdi, 0(%rsp)
    movq %rsi, 8(%rsp)
    movdqu %xmm6, 16(%rsp)
    movdqu %xmm7, 32(%rsp)
    movdqu %xmm8, 48(%rsp)
    movdqu %xmm9, 64(%rsp)
    movq %rcx, %rdi
    movq %rdx, %rsi
    movq %r8, %r10
    movq %r9, %xmm8
    movq 128(%rsp), %rax
    movq 136(%rsp), %r9
#else
    movq %rdx, %r10
    movq %rcx, %xmm8
    movq %r8, %rax
#endif
    movdqa 0(%r9), %xmm5
    movdqa 32(%r9), %xmm6
    movdqa 64(%r9), %xmm7
    leaq 576(%r9), %r8
    testq %rax, %rax
    jz .Lctr_pclmul_done
    movq %rax, %xmm9
.Lctr_pclmul_blk:
    movdqu 0(%rsi), %xmm0
    movdqu 16(%rsi), %xmm1
    movdqu 32(%rsi), %xmm2
    movdqu 48(%rsi), %xmm3
    movdqu %xmm0, 0(%rdi)
    movdqu %xmm1, 16(%rdi)
    movdqu %xmm2, 32(%rdi)
    movdqu %xmm3, 48(%rdi)
    movq %xmm8, %rcx
    xorq %rcx, 32(%rdi)
    movdqa %xmm8, %xmm0
    movdqa %xmm0, %xmm1
    pand %xmm5, %xmm1
    psrlw $4, %xmm0
    pand %xmm5, %xmm0
    movdqa %xmm6, %xmm2
    pshufb %xmm1, %xmm2
    psllw $4, %xmm2
    movdqa %xmm6, %xmm3
    pshufb %xmm0, %xmm3
    por %xmm3, %xmm2
    pshufb %xmm7, %xmm2
    movq %xmm2, %rax
    xorq %rax, 40(%rdi)
    incq %rcx
    movq %rcx, %xmm8
    movq $16, %r9
.Lctr_pclmul_rnd:
    movq 0(%rdi), %rax
    xorq 0(%r8), %rax
    movq %rax, %rdx
    imulq %rdx, %rdx
    orq 64(%r8), %rdx
    addq %rdx, %rax
    movq %rax, 0(%rdi)
    movq 8(%rdi), %rax
    xorq 8(%r8), %rax
    movq %rax, %rdx
    imulq %rdx, %rdx
    orq 72(%r8), %rdx
    addq %rdx, %rax
    movq %rax, 8(%rdi)
    movq 16(%rdi), %rax
    xorq 16(%r8), %rax
    movq %rax, %rdx
    imulq %rdx, %rdx
    orq 80(%r8), %rdx
    addq %rdx, %rax
    movq %rax, 16(%rdi)
    movq 24(%rdi), %rax
    xorq 24(%r8), %rax
    movq %rax, %rdx
    imulq %rdx, %rdx
    orq 88(%r8), %rdx
    addq %rdx, %rax
    movq %rax, 24(%rdi)
    movq 32(%rdi), %rax
    xorq 32(%r8), %rax
    movq %rax, %rdx
    imulq %rdx, %rdx
    orq 96(%r8), %rdx
    addq %rdx, %rax
    movq %rax, 32(%rdi)
    movq 40(%rdi), %rax
    xorq 40(%r8), %rax
    movq %rax, %rdx
    imulq %rdx, %rdx
    orq 104(%r8), %rdx
    addq %rdx, %rax
    movq %rax, 40(%rdi)
    movq 48(%rdi), %rax
    xorq 48(%r8), %rax
    movq %rax, %rdx
    imulq %rdx, %rdx
    orq 112(%r8), %rdx
    addq %rdx, %rax
    movq %rax, 48(%rdi)
    movq 56(%rdi), %rax
    xorq 56(%r8), %rax
    movq %rax, %rdx
    imulq %rdx, %rdx
    orq 120(%r8), %rdx
    addq %rdx, %rax
    movq %rax, 56(%rdi)
    movdqu 0(%rdi), %xmm0
    movdqa %xmm0, %xmm1
    pand %xmm5, %xmm1
    movdqa %xmm0, %xmm2
    psrlw $4, %xmm2
    pand %xmm5, %xmm2
    movdqa %xmm6, %xmm3
    pshufb %xmm1, %xmm3
    psllw $4, %xmm3
    movdqa %xmm6, %xmm4
    pshufb %xmm2, %xmm4
    por %xmm4, %xmm3
    pshufb %xmm7, %xmm3
    movdqu %xmm3, 0(%rdi)
    movdqu 16(%rdi), %xmm0
    movdqa %xmm0, %xmm1
    pand %xmm5, %xmm1
    movdqa %xmm0, %xmm2
    psrlw $4, %xmm2
    pand %xmm5, %xmm2
    movdqa %xmm6, %xmm3
    pshufb %xmm1, %xmm3
    psllw $4, %xmm3
    movdqa %xmm6, %xmm4
    pshufb %xmm2, %xmm4
    por %xmm4, %xmm3
    pshufb %xmm7, %xmm3
    movdqu %xmm3, 16(%rdi)
    movdqu 32(%rdi), %xmm0
    movdqa %xmm0, %xmm1
    pand %xmm5, %xmm1
    movdqa %xmm0, %xmm2
    psrlw $4, %xmm2
    pand %xmm5, %xmm2
    movdqa %xmm6, %xmm3
    pshufb %xmm1, %xmm3
    psllw $4, %xmm3
    movdqa %xmm6, %xmm4
    pshufb %xmm2, %xmm4
    por %xmm4, %xmm3
    pshufb %xmm7, %xmm3
    movdqu %xmm3, 32(%rdi)
    movdqu 48(%rdi), %xmm0
    movdqa %xmm0, %xmm1
    pand %xmm5, %xmm1
    movdqa %xmm0, %xmm2
    psrlw $4, %xmm2
    pand %xmm5, %xmm2
    movdqa %xmm6, %xmm3
    pshufb %xmm1, %xmm3
    psllw $4, %xmm3
    movdqa %xmm6, %xmm4
    pshufb %xmm2, %xmm4
    por %xmm4, %xmm3
    pshufb %xmm7, %xmm3
    movdqu %xmm3, 48(%rdi)
    movq 0(%rdi), %rax
    movq 192(%r8), %rcx
    subq %rax, %rcx
    cmpq 128(%r8), %rax
    sbbq %rdx, %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rax, 0(%rdi)
    movq 8(%rdi), %rax
    rolq $11, %rax
    movq 200(%r8), %rcx
    subq %rax, %rcx
    cmpq 136(%r8), %rax
    sbbq %rdx, %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rax, 8(%rdi)
    movq 16(%rdi), %rax
    rolq $23, %rax
    movq 208(%r8), %rcx
    subq %rax, %rcx
    cmpq 144(%r8), %rax
    sbbq %rdx, %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rax, 16(%rdi)
    movq 24(%rdi), %rax
    rolq $37, %rax
    movq 216(%r8), %rcx
    subq %rax, %rcx
    cmpq 152(%r8), %rax
    sbbq %rdx, %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rax, 24(%rdi)
    movq 32(%rdi), %rax
    rolq $7, %rax
    movq 224(%r8), %rcx
    subq %rax, %rcx
    cmpq 160(%r8), %rax
    sbbq %rdx, %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rax, 32(%rdi)
    movq 40(%rdi), %rax
    rolq $19, %rax
    movq 232(%r8), %rcx
    subq %rax, %rcx
    cmpq 168(%r8), %rax
    sbbq %rdx, %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rax, 40(%rdi)
    movq 48(%rdi), %rax
    rolq $31, %rax
    movq 240(%r8), %rcx
    subq %rax, %rcx
    cmpq 176(%r8), %rax
    sbbq %rdx, %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rax, 48(%rdi)
    movq 56(%rdi), %rax
    rolq $43, %rax
    movq 248(%r8), %rcx
    subq %rax, %rcx
    cmpq 184(%r8), %rax
    sbbq %rdx, %rdx
    xorq %rax, %rcx
    andq %rdx, %rcx
    xorq %rcx, %rax
    movq %rax, 56(%rdi)
    movq 0(%rdi), %rax
    movq 8(%rdi), %rcx
    leaq (%rax, %rcx), %rdx
    cmpq 256(%r8), %rdx
    sbbq %r11, %r11
    movq %rax, %rdx
    xorq %rcx, %rdx
    andq %r11, %rdx
    xorq %rdx, %rax
    xorq %rdx, %rcx
    addq %rcx, %rax
    rolq $13, %rcx
    xorq %rax, %rcx
    movq %rax, 0(%rdi)
    movq %rcx, 8(%rdi)
    movq 16(%rdi), %rax
    movq 24(%rdi), %rcx
    leaq (%rax, %rcx), %rdx
    cmpq 256(%r8), %rdx
    sbbq %r11, %r11
    movq %rax, %rdx
    xorq %rcx, %rdx
    andq %r11, %rdx
    xorq %rdx, %rax
    xorq %rdx, %rcx
    addq %rcx, %rax
    rolq $29, %rcx
    xorq %rax, %rcx
    movq %rax, 16(%rdi)
    movq %rcx, 24(%rdi)
    movq 32(%rdi), %rax
    movq 40(%rdi), %rcx
    leaq (%rax, %rcx), %rdx
    cmpq 256(%r8), %rdx
    sbbq %r11, %r11
    movq %rax, %rdx
    xorq %rcx, %rdx
    andq %r11, %rdx
    xorq %rdx, %rax
    xorq %rdx, %rcx
    addq %rcx, %rax
    rolq $41, %rcx
    xorq %rax, %rcx
    movq %rax, 32(%rdi)
    movq %rcx, 40(%rdi)
    movq 48(%rdi), %rax
    movq 56(%rdi), %rcx
    leaq (%rax, %rcx), %rdx
    cmpq 256(%r8), %rdx
    sbbq %r11, %r11
    movq %rax, %rdx
    xorq %rcx, %rdx
    andq %r11, %rdx
    xorq %rdx, %rax
    xorq %rdx, %rcx
    addq %rcx, %rax
    rolq $53, %rcx
    xorq %rax, %rcx
    movq %rax, 48(%rdi)
    movq %rcx, 56(%rdi)
    movq 0(%rdi), %rax
    movq 16(%rdi), %rcx
    addq %rcx, %rax
    rolq $17, %rcx
    xorq %rax, %rcx
    movq %rax, 0(%rdi)
    movq %rcx, 16(%rdi)
    movq 8(%rdi), %rax
    movq 24(%rdi), %rcx
    addq %rcx, %rax
    rolq $31, %rcx
    xorq %rax, %rcx
    movq %rax, 8(%rdi)
    movq %rcx, 24(%rdi)
    movq 32(%rdi), %rax
    movq 48(%rdi), %rcx
    addq %rcx, %rax
    rolq $47, %rcx
    xorq %rax, %rcx
    movq %rax, 32(%rdi)
    movq %rcx, 48(%rdi)
    movq 40(%rdi), %rax
    movq 56(%rdi), %rcx
    addq %rcx, %rax
    rolq $59, %rcx
    xorq %rax, %rcx
    movq %rax, 40(%rdi)
    movq %rcx, 56(%rdi)
    movq 0(%rdi), %rax
    movq 32(%rdi), %rcx
    addq %rcx, %rax
    rolq $19, %rcx
    xorq %rax, %rcx
    movq %rax, 0(%rdi)
    movq %rcx, 32(%rdi)
    movq 8(%rdi), %rax
    movq 40(%rdi), %rcx
    addq %rcx, %rax
    rolq $37, %rcx
    xorq %rax, %rcx
    movq %rax, 8(%rdi)
    movq %rcx, 40(%rdi)
    movq 16(%rdi), %rax
    movq 48(%rdi), %rcx
    addq %rcx, %rax
    rolq $43, %rcx
    xorq %rax, %rcx
    movq %rax, 16(%rdi)
    movq %rcx, 48(%rdi)
    movq 24(%rdi), %rax
    movq 56(%rdi), %rcx
    addq %rcx, %rax
    rolq $61, %rcx
    xorq %rax, %rcx
    movq %rax, 24(%rdi)
    movq %rcx, 56(%rdi)
    addq $320, %r8
    decq %r9
    jnz .Lctr_pclmul_rnd
    subq $5120, %r8
    movdqu 0(%rdi), %xmm0
    movdqu 16(%rdi), %xmm1
    movdqu 0(%r10), %xmm2
    movdqu 16(%r10), %xmm3
    pxor %xmm0, %xmm2
    pxor %xmm1, %xmm3
    movdqu %xmm2, 0(%r10)
    movdqu %xmm3, 16(%r10)
    addq $32, %r10
    movq %xmm9, %rax
    decq %rax
    movq %rax, %xmm9
    jnz .Lctr_pclmul_blk
    pxor %xmm0, %xmm0
    movdqu %xmm0, 0(%rdi)
    movdqu %xmm0, 16(%rdi)
    movdqu %xmm0, 32(%rdi)
    movdqu %xmm0, 48(%rdi)
.Lctr_pclmul_done:
    pxor %xmm0, %xmm0
    pxor %xmm1, %xmm1
    pxor %xmm2, %xmm2
    pxor %xmm3, %xmm3
    pxor %xmm4, %xmm4
    pxor %xmm5, %xmm5
    pxor %xmm6, %xmm6
    pxor %xmm7, %xmm7
    pxor %xmm8, %xmm8
    pxor %xmm9, %xmm9
#if defined(_WIN64)
    movdqu 16(%rsp), %xmm6
    movq $0, 16(%rsp)
    movq $0, 24(%rsp)
    movdqu 32(%rsp), %xmm7
    movq $0, 32(%rsp)
    movq $0, 40(%rsp)
    movdqu 48(%rsp), %xmm8
    movq $0, 48(%rsp)
    movq $0, 56(%rsp)
    movdqu 64(%rsp), %xmm9
    movq $0, 64(%rsp)
    movq $0, 72(%rsp)
    movq 0(%rsp), %rdi
    movq $0, 0(%rsp)
    movq 8(%rsp), %rsi
    movq $0, 8(%rsp)
    addq $88, %rsp
    xorq %r10, %r10
    xorq %r11, %r11
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
#else
    xorq %r10, %r10
    xorq %r11, %r11
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdi, %rdi
    xorq %rdx, %rdx
    xorq %rsi, %rsi
#endif
    ret
OHQC_FUNC_END(ohqc_origami_counter_xor_pclmul)

OHQC_FUNC_START(ohqc_scatter_support_avx512)
#if defined(_WIN64)
    subq $24, %rsp
    movq %rdi, 0(%rsp)
    movq %rsi, 8(%rsp)
    movq %rcx, %rdi
    movq %rdx, %rsi
    movq %r8, %rdx
    movq %r9, %rcx
    movq 64(%rsp), %r8
    movq 72(%rsp), %r9
#endif
    vmovdqa64 0(%r9), %zmm2
    vmovdqa64 64(%r9), %zmm3
    movl $16, %eax
    vmovq %rax, %xmm0
    vpbroadcastq %xmm0, %zmm16
    testq %rsi, %rsi
    jz .Lscat512_done
.Lscat512_w_loop:
    vpxord %zmm0, %zmm0, %zmm0
    vpxord %zmm1, %zmm1, %zmm1
    testq %r8, %r8
    jz .Lscat512_store
    movq %rdx, %r9
    movq %rcx, %r10
    movq %r8, %r11
.Lscat512_k_loop:
    movl 0(%r9), %eax
    vmovq %rax, %xmm4
    vpbroadcastq %xmm4, %zmm4
    vpbroadcastq 0(%r10), %zmm5
    vpcmpeqq %zmm2, %zmm4, %k1
    vpcmpeqq %zmm3, %zmm4, %k2
    vporq %zmm5, %zmm0, %zmm0{%k1}
    vporq %zmm5, %zmm1, %zmm1{%k2}
    addq $4, %r9
    addq $8, %r10
    decq %r11
    jnz .Lscat512_k_loop
.Lscat512_store:
    vmovdqu64 %zmm0, 0(%rdi)
    vmovdqu64 %zmm1, 64(%rdi)
    vpaddq %zmm16, %zmm2, %zmm2
    vpaddq %zmm16, %zmm3, %zmm3
    addq $128, %rdi
    decq %rsi
    jnz .Lscat512_w_loop
.Lscat512_done:
    kxorw %k1, %k1, %k1
    kxorw %k2, %k2, %k2
    vpxord %zmm0, %zmm0, %zmm0
    vpxord %zmm1, %zmm1, %zmm1
    vpxord %zmm2, %zmm2, %zmm2
    vpxord %zmm3, %zmm3, %zmm3
    vpxord %zmm4, %zmm4, %zmm4
    vpxord %zmm5, %zmm5, %zmm5
    vpxord %zmm16, %zmm16, %zmm16
#if defined(_WIN64)
    movq 0(%rsp), %rdi
    movq $0, 0(%rsp)
    movq 8(%rsp), %rsi
    movq $0, 8(%rsp)
    addq $24, %rsp
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
#else
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %rdi, %rdi
    xorq %rsi, %rsi
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
#endif
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_scatter_support_avx512)

OHQC_FUNC_START(ohqc_scatter_support_avx2)
#if defined(_WIN64)
    subq $72, %rsp
    movq %rdi, 0(%rsp)
    movq %rsi, 8(%rsp)
    vmovdqu %xmm6, 16(%rsp)
    vmovdqu %xmm7, 32(%rsp)
    vmovdqu %xmm8, 48(%rsp)
    movq %rcx, %rdi
    movq %rdx, %rsi
    movq %r8, %rdx
    movq %r9, %rcx
    movq 112(%rsp), %r8
    movq 120(%rsp), %r9
#endif
    vmovdqa 0(%r9), %ymm2
    vmovdqa 32(%r9), %ymm3
    movl $8, %eax
    vmovq %rax, %xmm8
    vpbroadcastq %xmm8, %ymm8
    testq %rsi, %rsi
    jz .Lscat256_done
.Lscat256_w_loop:
    vpxor %ymm0, %ymm0, %ymm0
    vpxor %ymm1, %ymm1, %ymm1
    testq %r8, %r8
    jz .Lscat256_store
    movq %rdx, %r9
    movq %rcx, %r10
    movq %r8, %r11
.Lscat256_k_loop:
    movl 0(%r9), %eax
    vmovq %rax, %xmm4
    vpbroadcastq %xmm4, %ymm4
    vpbroadcastq 0(%r10), %ymm5
    vpcmpeqq %ymm2, %ymm4, %ymm6
    vpcmpeqq %ymm3, %ymm4, %ymm7
    vpand %ymm5, %ymm6, %ymm6
    vpand %ymm5, %ymm7, %ymm7
    vpor %ymm6, %ymm0, %ymm0
    vpor %ymm7, %ymm1, %ymm1
    addq $4, %r9
    addq $8, %r10
    decq %r11
    jnz .Lscat256_k_loop
.Lscat256_store:
    vmovdqu %ymm0, 0(%rdi)
    vmovdqu %ymm1, 32(%rdi)
    vpaddq %ymm8, %ymm2, %ymm2
    vpaddq %ymm8, %ymm3, %ymm3
    addq $64, %rdi
    decq %rsi
    jnz .Lscat256_w_loop
.Lscat256_done:
    vpxor %ymm0, %ymm0, %ymm0
    vpxor %ymm1, %ymm1, %ymm1
    vpxor %ymm2, %ymm2, %ymm2
    vpxor %ymm3, %ymm3, %ymm3
    vpxor %ymm4, %ymm4, %ymm4
    vpxor %ymm5, %ymm5, %ymm5
    vpxor %ymm6, %ymm6, %ymm6
    vpxor %ymm7, %ymm7, %ymm7
    vpxor %ymm8, %ymm8, %ymm8
#if defined(_WIN64)
    vmovdqu 16(%rsp), %xmm6
    movq $0, 16(%rsp)
    movq $0, 24(%rsp)
    vmovdqu 32(%rsp), %xmm7
    movq $0, 32(%rsp)
    movq $0, 40(%rsp)
    vmovdqu 48(%rsp), %xmm8
    movq $0, 48(%rsp)
    movq $0, 56(%rsp)
    movq 0(%rsp), %rdi
    movq $0, 0(%rsp)
    movq 8(%rsp), %rsi
    movq $0, 8(%rsp)
    addq $72, %rsp
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
#else
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %rdi, %rdi
    xorq %rsi, %rsi
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
#endif
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_scatter_support_avx2)

OHQC_FUNC_START(ohqc_scatter_support_sse41)
#if defined(_WIN64)
    subq $56, %rsp
    movq %rdi, 0(%rsp)
    movq %rsi, 8(%rsp)
    movdqu %xmm6, 16(%rsp)
    movdqu %xmm7, 32(%rsp)
    movq %rcx, %rdi
    movq %rdx, %rsi
    movq %r8, %rdx
    movq %r9, %rcx
    movq 96(%rsp), %r8
    movq 104(%rsp), %r9
#endif
    movdqa 0(%r9), %xmm2
    movdqa 16(%r9), %xmm3
    movl $4, %eax
    movq %rax, %xmm7
    pshufd $0x44, %xmm7, %xmm7
    testq %rsi, %rsi
    jz .Lscat128_done
.Lscat128_w_loop:
    pxor %xmm0, %xmm0
    pxor %xmm1, %xmm1
    testq %r8, %r8
    jz .Lscat128_store
    movq %rdx, %r9
    movq %rcx, %r10
    movq %r8, %r11
.Lscat128_k_loop:
    movl 0(%r9), %eax
    movq %rax, %xmm4
    pshufd $0x44, %xmm4, %xmm4
    movq 0(%r10), %xmm5
    pshufd $0x44, %xmm5, %xmm5
    movdqa %xmm4, %xmm6
    pcmpeqq %xmm2, %xmm6
    pand %xmm5, %xmm6
    por %xmm6, %xmm0
    pcmpeqq %xmm3, %xmm4
    pand %xmm5, %xmm4
    por %xmm4, %xmm1
    addq $4, %r9
    addq $8, %r10
    decq %r11
    jnz .Lscat128_k_loop
.Lscat128_store:
    movdqu %xmm0, 0(%rdi)
    movdqu %xmm1, 16(%rdi)
    paddq %xmm7, %xmm2
    paddq %xmm7, %xmm3
    addq $32, %rdi
    decq %rsi
    jnz .Lscat128_w_loop
.Lscat128_done:
    pxor %xmm0, %xmm0
    pxor %xmm1, %xmm1
    pxor %xmm2, %xmm2
    pxor %xmm3, %xmm3
    pxor %xmm4, %xmm4
    pxor %xmm5, %xmm5
    pxor %xmm6, %xmm6
    pxor %xmm7, %xmm7
#if defined(_WIN64)
    movdqu 16(%rsp), %xmm6
    movq $0, 16(%rsp)
    movq $0, 24(%rsp)
    movdqu 32(%rsp), %xmm7
    movq $0, 32(%rsp)
    movq $0, 40(%rsp)
    movq 0(%rsp), %rdi
    movq $0, 0(%rsp)
    movq 8(%rsp), %rsi
    movq $0, 8(%rsp)
    addq $56, %rsp
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
#else
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %rdi, %rdi
    xorq %rsi, %rsi
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
#endif
    ret
OHQC_FUNC_END(ohqc_scatter_support_sse41)

OHQC_FUNC_START(ohqc_gf256_rs_encode_gfni)
#if !defined(_WIN64)
    movq %rdi, %r10
    movq %rsi, %r8
    movq %rdx, %r9
    movq %rcx, %r11
#else
    movq %rcx, %r10
    movq %r8, %rax
    movq %rdx, %r8
    movq %r9, %r11
    movq %rax, %r9
#endif
    vpxord %zmm0, %zmm0, %zmm0
    vpxord %zmm16, %zmm16, %zmm16
    vmovdqu64 0(%r11), %zmm1
    testq %r9, %r9
    jz .Lrs_enc_gfni_done
.Lrs_enc_gfni_loop:
    decq %r9
    vextracti32x4 $3, %zmm0, %xmm2
    vpextrb $15, %xmm2, %eax
    movzbl (%r8, %r9), %ecx
    xorl %ecx, %eax
    vpbroadcastb %eax, %zmm2
    valignq $6, %zmm16, %zmm0, %zmm3
    vpalignr $15, %zmm3, %zmm0, %zmm0
    vgf2p8mulb %zmm1, %zmm2, %zmm2
    vpxorq %zmm2, %zmm0, %zmm0
    testq %r9, %r9
    jnz .Lrs_enc_gfni_loop
.Lrs_enc_gfni_done:
    vmovdqu64 %zmm0, 0(%r10)
    vpxord %zmm0, %zmm0, %zmm0
    vpxord %zmm1, %zmm1, %zmm1
    vpxord %zmm2, %zmm2, %zmm2
    vpxord %zmm3, %zmm3, %zmm3
    vpxord %zmm16, %zmm16, %zmm16
#if !defined(_WIN64)
    xorq %rdi, %rdi
    xorq %rsi, %rsi
#endif
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_gf256_rs_encode_gfni)

OHQC_FUNC_START(ohqc_rs_decode_ct_gfni)
#if defined(_WIN64)
    subq $184, %rsp
    movq %rdi, 0(%rsp)
    movq %rsi, 8(%rsp)
    vmovdqu %xmm6, 16(%rsp)
    vmovdqu %xmm7, 32(%rsp)
    vmovdqu %xmm8, 48(%rsp)
    vmovdqu %xmm9, 64(%rsp)
    vmovdqu %xmm10, 80(%rsp)
    vmovdqu %xmm11, 96(%rsp)
    vmovdqu %xmm12, 112(%rsp)
    vmovdqu %xmm13, 128(%rsp)
    vmovdqu %xmm14, 144(%rsp)
    vmovdqu %xmm15, 160(%rsp)
    vmovq %rcx, %xmm28
    movq %rdx, %rsi
    vmovq %r9, %xmm29
    movq 224(%rsp), %r10
#else
    movq %r8, %r10
    vmovq %rcx, %xmm29
    movq %rdx, %r8
    vmovq %rdi, %xmm28
#endif
    vpxord %zmm8, %zmm8, %zmm8
    movabsq $0x0102040810204080, %rax
    vmovq %rax, %xmm7
    vpbroadcastq %xmm7, %zmm7
    leaq .Lrs_gfni_consts(%rip), %r11
    vmovdqa64 0(%r11), %zmm6
    vmovdqa64 64(%r11), %zmm24
    vmovdqa64 128(%r11), %zmm25
    vmovdqa64 192(%r11), %zmm26
    vmovdqa64 256(%r11), %zmm27

    vpxord %zmm0, %zmm0, %zmm0
    vpxord %zmm1, %zmm1, %zmm1
    cmpq $64, %r8
    jae .Lrs_dec_load_ge64
    vpbroadcastb %r8d, %zmm9
    vpcmpub $1, %zmm9, %zmm24, %k6
    kxorw %k7, %k7, %k7
    vmovdqu8 0(%rsi), %zmm0{%k6}{z}
    jmp .Lrs_dec_syndromes
.Lrs_dec_load_ge64:
    movq $-1, %rax
    kmovq %rax, %k6
    vmovdqu64 0(%rsi), %zmm0
    movq %r8, %rax
    subq $64, %rax
    vpbroadcastb %eax, %zmm9
    vpcmpub $1, %zmm9, %zmm24, %k7
    vmovdqu8 64(%rsi), %zmm1{%k7}{z}

.Lrs_dec_syndromes:
    vpxord %zmm2, %zmm2, %zmm2
    movq %r8, %rcx
.Lrs_dec_syn_loop:
    decq %rcx
    movzbl (%rsi, %rcx), %eax
    vpbroadcastb %eax, %zmm9
    vgf2p8mulb %zmm6, %zmm2, %zmm2
    vpxorq %zmm9, %zmm2, %zmm2
    testq %rcx, %rcx
    jnz .Lrs_dec_syn_loop

    leaq (%r10, %r10), %r11
    vpbroadcastb %r11d, %zmm9
    vpcmpub $1, %zmm9, %zmm24, %k2
    vpcmpub $2, %zmm9, %zmm24, %k3
    vpblendmb %zmm2, %zmm8, %zmm2{%k2}

    movl $1, %eax
    vmovq %rax, %xmm3
    vmovq %rax, %xmm4
    vpxord %zmm5, %zmm5, %zmm5
    vmovdqa64 %zmm2, %zmm13
    xorq %rdi, %rdi
    movq $1, %rsi
    xorq %r9, %r9

.Lrs_dec_bm_loop:
    valignq $6, %zmm8, %zmm5, %zmm9
    vpalignr $15, %zmm9, %zmm5, %zmm5
    vpextrb $0, %xmm13, %eax
    vmovq %rax, %xmm9
    vporq %zmm9, %zmm5, %zmm5
    valignq $2, %zmm13, %zmm8, %zmm9
    vpalignr $1, %zmm13, %zmm9, %zmm13

    vpbroadcastb %edi, %zmm9
    vpcmpub $2, %zmm9, %zmm24, %k1
    vpblendmb %zmm3, %zmm8, %zmm10{%k1}
    vgf2p8mulb %zmm5, %zmm10, %zmm10
    vextracti64x4 $1, %zmm10, %ymm11
    vpxor %ymm11, %ymm10, %ymm10
    vextracti32x4 $1, %ymm10, %xmm11
    vpxor %xmm11, %xmm10, %xmm10
    vpsrldq $8, %xmm10, %xmm11
    vpxor %xmm11, %xmm10, %xmm10
    vmovq %xmm10, %rax
    movq %rax, %rdx
    shrq $32, %rdx
    xorl %edx, %eax
    movl %eax, %edx
    shrl $16, %edx
    xorl %edx, %eax
    movl %eax, %edx
    shrl $8, %edx
    xorl %edx, %eax
    movzbl %al, %eax

    vmovdqa64 %zmm3, %zmm12
    vmovq %rsi, %xmm10
    vgf2p8affineinvqb $0x00, %xmm7, %xmm10, %xmm10
    vmovq %rax, %xmm11
    vgf2p8mulb %xmm10, %xmm11, %xmm11
    vpbroadcastb %xmm11, %zmm11

    valignq $6, %zmm8, %zmm4, %zmm10
    vpalignr $15, %zmm10, %zmm4, %zmm4
    vpblendmb %zmm4, %zmm8, %zmm4{%k3}
    vgf2p8mulb %zmm4, %zmm11, %zmm10
    vpxorq %zmm10, %zmm3, %zmm3
    vpblendmb %zmm3, %zmm8, %zmm3{%k3}

    xorl %edx, %edx
    testq %rax, %rax
    setne %dl
    leaq (%rdi, %rdi), %rcx
    cmpq %r9, %rcx
    setbe %cl
    movzbl %cl, %ecx
    andq %rcx, %rdx
    negq %rdx
    kmovq %rdx, %k1
    vpblendmb %zmm12, %zmm4, %zmm4{%k1}
    leaq 1(%r9), %rcx
    subq %rdi, %rcx
    testq %rdx, %rdx
    cmovneq %rcx, %rdi
    cmovneq %rax, %rsi

    incq %r9
    cmpq %r11, %r9
    jb .Lrs_dec_bm_loop

    vpbroadcastb %r10d, %zmm9
    vpcmpub $1, %zmm9, %zmm24, %k4
    vpcmpub $2, %zmm9, %zmm24, %k5
    vpblendmb %zmm3, %zmm8, %zmm3{%k5}

    vpxord %zmm5, %zmm5, %zmm5
    vmovdqa64 %zmm2, %zmm10
    vmovdqa64 %zmm3, %zmm13
    movq %r10, %rcx
.Lrs_dec_omega_loop:
    vpbroadcastb %xmm13, %zmm11
    vgf2p8mulb %zmm10, %zmm11, %zmm12
    vpxorq %zmm12, %zmm5, %zmm5
    valignq $6, %zmm8, %zmm10, %zmm12
    vpalignr $15, %zmm12, %zmm10, %zmm10
    valignq $2, %zmm13, %zmm8, %zmm12
    vpalignr $1, %zmm13, %zmm12, %zmm13
    decq %rcx
    jnz .Lrs_dec_omega_loop
    vpblendmb %zmm5, %zmm8, %zmm5{%k4}

    vshufi64x2 $0x1B, %zmm3, %zmm3, %zmm14
    vpshufb %zmm25, %zmm14, %zmm14
    vshufi64x2 $0x1B, %zmm5, %zmm5, %zmm15
    vpshufb %zmm25, %zmm15, %zmm15

    xorq %rsi, %rsi
    xorq %r9, %r9

    vmovdqa64 %zmm26, %zmm16
    vgf2p8mulb %zmm16, %zmm16, %zmm17
    vpxord %zmm18, %zmm18, %zmm18
    vpxord %zmm19, %zmm19, %zmm19
    vmovdqa64 %zmm14, %zmm20
    vmovdqa64 %zmm15, %zmm21
    movq $64, %rcx
.Lrs_dec_chien_eval_c0:
    vpbroadcastb %xmm20, %zmm22
    vgf2p8mulb %zmm16, %zmm18, %zmm18
    vpxorq %zmm22, %zmm18, %zmm18
    vpbroadcastb %xmm21, %zmm23
    vgf2p8mulb %zmm16, %zmm19, %zmm19
    vpxorq %zmm23, %zmm19, %zmm19
    valignq $2, %zmm20, %zmm8, %zmm22
    vpalignr $1, %zmm20, %zmm22, %zmm20
    valignq $2, %zmm21, %zmm8, %zmm23
    vpalignr $1, %zmm21, %zmm23, %zmm21
    decq %rcx
    jnz .Lrs_dec_chien_eval_c0

    vpxord %zmm22, %zmm22, %zmm22
    vmovdqa64 %zmm14, %zmm20
    movq $32, %rcx
.Lrs_dec_chien_den_c0:
    vpbroadcastb %xmm20, %zmm23
    vgf2p8mulb %zmm17, %zmm22, %zmm22
    vpxorq %zmm23, %zmm22, %zmm22
    valignq $2, %zmm20, %zmm8, %zmm23
    vpalignr $2, %zmm20, %zmm23, %zmm20
    decq %rcx
    jnz .Lrs_dec_chien_den_c0

    vgf2p8affineinvqb $0x00, %zmm7, %zmm22, %zmm23
    vgf2p8mulb %zmm23, %zmm19, %zmm23
    vpcmpeqb %zmm8, %zmm18, %k1
    kandq %k6, %k1, %k1
    kmovq %k1, %rax
    popcntq %rax, %rcx
    addq %rcx, %rsi
    vpcmpeqb %zmm8, %zmm22, %k4
    kmovq %k4, %rcx
    movq %rax, %rdx
    andq %rcx, %rdx
    testq %rdx, %rdx
    setne %dl
    movzbl %dl, %edx
    orq %rdx, %r9
    notq %rcx
    andq %rcx, %rax
    kmovq %rax, %k1
    vpblendmb %zmm23, %zmm8, %zmm23{%k1}
    vpxorq %zmm23, %zmm0, %zmm0
    vpblendmb %zmm0, %zmm8, %zmm0{%k6}
    cmpq $64, %r8
    jbe .Lrs_dec_resyn

    vmovdqa64 %zmm27, %zmm16
    vgf2p8mulb %zmm16, %zmm16, %zmm17
    vpxord %zmm18, %zmm18, %zmm18
    vpxord %zmm19, %zmm19, %zmm19
    vmovdqa64 %zmm14, %zmm20
    vmovdqa64 %zmm15, %zmm21
    movq $64, %rcx
.Lrs_dec_chien_eval_c1:
    vpbroadcastb %xmm20, %zmm22
    vgf2p8mulb %zmm16, %zmm18, %zmm18
    vpxorq %zmm22, %zmm18, %zmm18
    vpbroadcastb %xmm21, %zmm23
    vgf2p8mulb %zmm16, %zmm19, %zmm19
    vpxorq %zmm23, %zmm19, %zmm19
    valignq $2, %zmm20, %zmm8, %zmm22
    vpalignr $1, %zmm20, %zmm22, %zmm20
    valignq $2, %zmm21, %zmm8, %zmm23
    vpalignr $1, %zmm21, %zmm23, %zmm21
    decq %rcx
    jnz .Lrs_dec_chien_eval_c1

    vpxord %zmm22, %zmm22, %zmm22
    vmovdqa64 %zmm14, %zmm20
    movq $32, %rcx
.Lrs_dec_chien_den_c1:
    vpbroadcastb %xmm20, %zmm23
    vgf2p8mulb %zmm17, %zmm22, %zmm22
    vpxorq %zmm23, %zmm22, %zmm22
    valignq $2, %zmm20, %zmm8, %zmm23
    vpalignr $2, %zmm20, %zmm23, %zmm20
    decq %rcx
    jnz .Lrs_dec_chien_den_c1

    vgf2p8affineinvqb $0x00, %zmm7, %zmm22, %zmm23
    vgf2p8mulb %zmm23, %zmm19, %zmm23
    vpcmpeqb %zmm8, %zmm18, %k1
    kandq %k7, %k1, %k1
    kmovq %k1, %rax
    popcntq %rax, %rcx
    addq %rcx, %rsi
    vpcmpeqb %zmm8, %zmm22, %k4
    kmovq %k4, %rcx
    movq %rax, %rdx
    andq %rcx, %rdx
    testq %rdx, %rdx
    setne %dl
    movzbl %dl, %edx
    orq %rdx, %r9
    notq %rcx
    andq %rcx, %rax
    kmovq %rax, %k1
    vpblendmb %zmm23, %zmm8, %zmm23{%k1}
    vpxorq %zmm23, %zmm1, %zmm1
    vpblendmb %zmm1, %zmm8, %zmm1{%k7}

.Lrs_dec_resyn:
    vpxord %zmm2, %zmm2, %zmm2
    vshufi64x2 $0x1B, %zmm1, %zmm1, %zmm20
    vpshufb %zmm25, %zmm20, %zmm20
    movq $64, %rcx
.Lrs_dec_resyn_hi:
    vpbroadcastb %xmm20, %zmm9
    vgf2p8mulb %zmm6, %zmm2, %zmm2
    vpxorq %zmm9, %zmm2, %zmm2
    valignq $2, %zmm20, %zmm8, %zmm9
    vpalignr $1, %zmm20, %zmm9, %zmm20
    decq %rcx
    jnz .Lrs_dec_resyn_hi

    vshufi64x2 $0x1B, %zmm0, %zmm0, %zmm20
    vpshufb %zmm25, %zmm20, %zmm20
    movq $64, %rcx
.Lrs_dec_resyn_lo:
    vpbroadcastb %xmm20, %zmm9
    vgf2p8mulb %zmm6, %zmm2, %zmm2
    vpxorq %zmm9, %zmm2, %zmm2
    valignq $2, %zmm20, %zmm8, %zmm9
    vpalignr $1, %zmm20, %zmm9, %zmm20
    decq %rcx
    jnz .Lrs_dec_resyn_lo

    vpblendmb %zmm2, %zmm8, %zmm2{%k2}
    vpcmpeqb %zmm8, %zmm2, %k1
    kmovq %k1, %rax
    xorl %edx, %edx
    cmpq $-1, %rax
    sete %dl

    vmovq %xmm29, %r11
    movq %r8, %rcx
    subq %r11, %rcx
.Lrs_dec_shift_msg:
    testq %rcx, %rcx
    jle .Lrs_dec_store_msg
    valignq $2, %zmm0, %zmm1, %zmm9
    vpalignr $1, %zmm0, %zmm9, %zmm0
    valignq $2, %zmm1, %zmm8, %zmm9
    vpalignr $1, %zmm1, %zmm9, %zmm1
    decq %rcx
    jmp .Lrs_dec_shift_msg

.Lrs_dec_store_msg:
    vmovq %xmm28, %rcx
    vpbroadcastb %r11d, %zmm9
    vpcmpub $1, %zmm9, %zmm24, %k1
    vmovdqu8 %zmm0, 0(%rcx){%k1}

    xorl %eax, %eax
    cmpq %r10, %rdi
    setbe %al
    xorl %ecx, %ecx
    cmpq %rdi, %rsi
    sete %cl
    andl %ecx, %eax
    movl $1, %ecx
    subl %r9d, %ecx
    andl %ecx, %eax
    andl %edx, %eax

    kxorw %k1, %k1, %k1
    kxorw %k2, %k2, %k2
    kxorw %k3, %k3, %k3
    kxorw %k4, %k4, %k4
    kxorw %k5, %k5, %k5
    kxorw %k6, %k6, %k6
    kxorw %k7, %k7, %k7
    vpxord %zmm0, %zmm0, %zmm0
    vpxord %zmm1, %zmm1, %zmm1
    vpxord %zmm2, %zmm2, %zmm2
    vpxord %zmm3, %zmm3, %zmm3
    vpxord %zmm4, %zmm4, %zmm4
    vpxord %zmm5, %zmm5, %zmm5
    vpxord %zmm6, %zmm6, %zmm6
    vpxord %zmm7, %zmm7, %zmm7
    vpxord %zmm8, %zmm8, %zmm8
    vpxord %zmm9, %zmm9, %zmm9
    vpxord %zmm10, %zmm10, %zmm10
    vpxord %zmm11, %zmm11, %zmm11
    vpxord %zmm12, %zmm12, %zmm12
    vpxord %zmm13, %zmm13, %zmm13
    vpxord %zmm14, %zmm14, %zmm14
    vpxord %zmm15, %zmm15, %zmm15
    vpxord %zmm16, %zmm16, %zmm16
    vpxord %zmm17, %zmm17, %zmm17
    vpxord %zmm18, %zmm18, %zmm18
    vpxord %zmm19, %zmm19, %zmm19
    vpxord %zmm20, %zmm20, %zmm20
    vpxord %zmm21, %zmm21, %zmm21
    vpxord %zmm22, %zmm22, %zmm22
    vpxord %zmm23, %zmm23, %zmm23
    vpxord %zmm24, %zmm24, %zmm24
    vpxord %zmm25, %zmm25, %zmm25
    vpxord %zmm26, %zmm26, %zmm26
    vpxord %zmm27, %zmm27, %zmm27
    vpxord %zmm28, %zmm28, %zmm28
    vpxord %zmm29, %zmm29, %zmm29
#if defined(_WIN64)
    vmovdqu 16(%rsp), %xmm6
    movq $0, 16(%rsp)
    movq $0, 24(%rsp)
    vmovdqu 32(%rsp), %xmm7
    movq $0, 32(%rsp)
    movq $0, 40(%rsp)
    vmovdqu 48(%rsp), %xmm8
    movq $0, 48(%rsp)
    movq $0, 56(%rsp)
    vmovdqu 64(%rsp), %xmm9
    movq $0, 64(%rsp)
    movq $0, 72(%rsp)
    vmovdqu 80(%rsp), %xmm10
    movq $0, 80(%rsp)
    movq $0, 88(%rsp)
    vmovdqu 96(%rsp), %xmm11
    movq $0, 96(%rsp)
    movq $0, 104(%rsp)
    vmovdqu 112(%rsp), %xmm12
    movq $0, 112(%rsp)
    movq $0, 120(%rsp)
    vmovdqu 128(%rsp), %xmm13
    movq $0, 128(%rsp)
    movq $0, 136(%rsp)
    vmovdqu 144(%rsp), %xmm14
    movq $0, 144(%rsp)
    movq $0, 152(%rsp)
    vmovdqu 160(%rsp), %xmm15
    movq $0, 160(%rsp)
    movq $0, 168(%rsp)
    movq 0(%rsp), %rdi
    movq $0, 0(%rsp)
    movq 8(%rsp), %rsi
    movq $0, 8(%rsp)
    addq $184, %rsp
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
#else
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %rdi, %rdi
    xorq %rsi, %rsi
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
#endif
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_rs_decode_ct_gfni)

OHQC_FUNC_START(ohqc_gf256_syn64_gfni)
#if !defined(_WIN64)
    movq %rdi, %r8
    movq %rsi, %r9
    movq %rdx, %r10
    movq %rcx, %r11
#else
    movq %r9, %r11
    movq %r8, %r10
    movq %rdx, %r9
    movq %rcx, %r8
#endif
    leaq .Lrs_gfni_consts(%rip), %rcx
    vmovdqa64 0(%rcx), %zmm2
    vmovdqa64 64(%rcx), %zmm3
    vpxord %zmm0, %zmm0, %zmm0
    vpxord %zmm1, %zmm1, %zmm1
    testq %r10, %r10
    jz .Lsyn64_gfni_mask
.Lsyn64_gfni_loop:
    decq %r10
    movzbl (%r9, %r10), %eax
    vpbroadcastb %eax, %zmm4
    vgf2p8mulb %zmm2, %zmm0, %zmm0
    vpxorq %zmm4, %zmm0, %zmm0
    testq %r10, %r10
    jnz .Lsyn64_gfni_loop
.Lsyn64_gfni_mask:
    vpbroadcastb %r11d, %zmm4
    vpcmpub $1, %zmm4, %zmm3, %k1
    vpblendmb %zmm0, %zmm1, %zmm0{%k1}
    vmovdqu64 %zmm0, 0(%r8)
    kxorw %k1, %k1, %k1
    vpxord %zmm0, %zmm0, %zmm0
    vpxord %zmm1, %zmm1, %zmm1
    vpxord %zmm2, %zmm2, %zmm2
    vpxord %zmm3, %zmm3, %zmm3
    vpxord %zmm4, %zmm4, %zmm4
#if !defined(_WIN64)
    xorq %rdi, %rdi
    xorq %rsi, %rsi
#endif
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_gf256_syn64_gfni)

OHQC_FUNC_START(ohqc_gmd_rs_trial_ct_gfni)
#if defined(_WIN64)
    subq $184, %rsp
    movq %rdi, 0(%rsp)
    movq %rsi, 8(%rsp)
    vmovdqu %xmm6, 16(%rsp)
    vmovdqu %xmm7, 32(%rsp)
    vmovdqu %xmm8, 48(%rsp)
    vmovdqu %xmm9, 64(%rsp)
    vmovdqu %xmm10, 80(%rsp)
    vmovdqu %xmm11, 96(%rsp)
    vmovdqu %xmm12, 112(%rsp)
    vmovdqu %xmm13, 128(%rsp)
    vmovdqu %xmm14, 144(%rsp)
    vmovdqu %xmm15, 160(%rsp)
    vmovq %rcx, %xmm28
    movq %rdx, %rsi
    vmovdqu64 0(%r8), %zmm31
    vmovdqu64 64(%r8), %zmm30
    movq %r9, %r8
    movq 224(%rsp), %rax
    vmovq %rax, %xmm29
    movq 232(%rsp), %r10
#else
    vmovq %rdi, %xmm28
    vmovdqu64 0(%rdx), %zmm31
    vmovdqu64 64(%rdx), %zmm30
    vmovq %r8, %xmm29
    movq %rcx, %r8
    movq %r9, %r10
#endif
    vpxord %zmm8, %zmm8, %zmm8
    movabsq $0x0102040810204080, %rax
    vmovq %rax, %xmm7
    vpbroadcastq %xmm7, %zmm7
    leaq .Lrs_gfni_consts(%rip), %r11
    vmovdqa64 0(%r11), %zmm6
    vmovdqa64 64(%r11), %zmm24
    vmovdqa64 128(%r11), %zmm25
    vmovdqa64 192(%r11), %zmm26
    vmovdqa64 256(%r11), %zmm27

    vpxord %zmm0, %zmm0, %zmm0
    vpxord %zmm1, %zmm1, %zmm1
    cmpq $64, %r8
    jae .Lgmd_gfni_load_ge64
    vpbroadcastb %r8d, %zmm9
    vpcmpub $1, %zmm9, %zmm24, %k6
    kxorw %k7, %k7, %k7
    vmovdqu8 0(%rsi), %zmm0{%k6}{z}
    jmp .Lgmd_gfni_unpack_ds
.Lgmd_gfni_load_ge64:
    movq $-1, %rax
    kmovq %rax, %k6
    vmovdqu64 0(%rsi), %zmm0
    movq %r8, %rax
    subq $64, %rax
    vpbroadcastb %eax, %zmm9
    vpcmpub $1, %zmm9, %zmm24, %k7
    vmovdqu8 64(%rsi), %zmm1{%k7}{z}

.Lgmd_gfni_unpack_ds:
    movq %r10, %rcx
    andq $0xFF, %rcx
    shrq $8, %r10
    andq $0xFF, %r10
    leaq (%r10, %r10), %r11
    movq %r11, %rdx
    subq %rcx, %rdx
    movq %r11, %r10
    shlq $16, %r10
    movq %rdx, %rax
    shlq $8, %rax
    orq %rax, %r10
    orq %rcx, %r10

    vpbroadcastb %r11d, %zmm9
    vpcmpub $1, %zmm9, %zmm24, %k2
    vpcmpub $2, %zmm9, %zmm24, %k5
    vpbroadcastb %edx, %zmm9
    vpcmpub $2, %zmm9, %zmm24, %k3

    vpxord %zmm2, %zmm2, %zmm2
    vmovdqa64 %zmm31, %zmm10
    vmovdqa64 %zmm30, %zmm13
    leaq 1(%rcx), %rax
.Lgmd_gfni_xi_loop:
    vpbroadcastb %xmm13, %zmm11
    vgf2p8mulb %zmm10, %zmm11, %zmm12
    vpxorq %zmm12, %zmm2, %zmm2
    valignq $6, %zmm8, %zmm10, %zmm12
    vpalignr $15, %zmm12, %zmm10, %zmm10
    valignq $2, %zmm13, %zmm8, %zmm12
    vpalignr $1, %zmm13, %zmm12, %zmm13
    decq %rax
    jnz .Lgmd_gfni_xi_loop
    vpblendmb %zmm2, %zmm8, %zmm2{%k2}

    vmovdqa64 %zmm2, %zmm13
    testq %rcx, %rcx
    jz .Lgmd_gfni_bm_init
.Lgmd_gfni_xi_shift:
    valignq $2, %zmm13, %zmm8, %zmm9
    vpalignr $1, %zmm13, %zmm9, %zmm13
    decq %rcx
    jnz .Lgmd_gfni_xi_shift

.Lgmd_gfni_bm_init:
    movl $1, %eax
    vmovq %rax, %xmm3
    vmovq %rax, %xmm4
    vpxord %zmm5, %zmm5, %zmm5
    xorq %rdi, %rdi
    movq $1, %rsi
    xorq %r9, %r9
    movq %r10, %r11
    shrq $8, %r11
    andq $0xFF, %r11
    testq %r11, %r11
    jz .Lgmd_gfni_after_bm

.Lgmd_gfni_bm_loop:
    valignq $6, %zmm8, %zmm5, %zmm9
    vpalignr $15, %zmm9, %zmm5, %zmm5
    vpextrb $0, %xmm13, %eax
    vmovq %rax, %xmm9
    vporq %zmm9, %zmm5, %zmm5
    valignq $2, %zmm13, %zmm8, %zmm9
    vpalignr $1, %zmm13, %zmm9, %zmm13

    vpbroadcastb %edi, %zmm9
    vpcmpub $2, %zmm9, %zmm24, %k1
    vpblendmb %zmm3, %zmm8, %zmm10{%k1}
    vgf2p8mulb %zmm5, %zmm10, %zmm10
    vextracti64x4 $1, %zmm10, %ymm11
    vpxor %ymm11, %ymm10, %ymm10
    vextracti32x4 $1, %ymm10, %xmm11
    vpxor %xmm11, %xmm10, %xmm10
    vpsrldq $8, %xmm10, %xmm11
    vpxor %xmm11, %xmm10, %xmm10
    vmovq %xmm10, %rax
    movq %rax, %rdx
    shrq $32, %rdx
    xorl %edx, %eax
    movl %eax, %edx
    shrl $16, %edx
    xorl %edx, %eax
    movl %eax, %edx
    shrl $8, %edx
    xorl %edx, %eax
    movzbl %al, %eax

    vmovdqa64 %zmm3, %zmm12
    vmovq %rsi, %xmm10
    vgf2p8affineinvqb $0x00, %xmm7, %xmm10, %xmm10
    vmovq %rax, %xmm11
    vgf2p8mulb %xmm10, %xmm11, %xmm11
    vpbroadcastb %xmm11, %zmm11

    valignq $6, %zmm8, %zmm4, %zmm10
    vpalignr $15, %zmm10, %zmm4, %zmm4
    vpblendmb %zmm4, %zmm8, %zmm4{%k3}
    vgf2p8mulb %zmm4, %zmm11, %zmm10
    vpxorq %zmm10, %zmm3, %zmm3
    vpblendmb %zmm3, %zmm8, %zmm3{%k3}

    xorl %edx, %edx
    testq %rax, %rax
    setne %dl
    leaq (%rdi, %rdi), %rcx
    cmpq %r9, %rcx
    setbe %cl
    movzbl %cl, %ecx
    andq %rcx, %rdx
    negq %rdx
    kmovq %rdx, %k1
    vpblendmb %zmm12, %zmm4, %zmm4{%k1}
    leaq 1(%r9), %rcx
    subq %rdi, %rcx
    testq %rdx, %rdx
    cmovneq %rcx, %rdi
    cmovneq %rax, %rsi

    incq %r9
    cmpq %r11, %r9
    jb .Lgmd_gfni_bm_loop

.Lgmd_gfni_after_bm:
    vpblendmb %zmm3, %zmm8, %zmm3{%k3}

    vpxord %zmm4, %zmm4, %zmm4
    vmovdqa64 %zmm3, %zmm10
    vmovdqa64 %zmm30, %zmm13
    movq %r10, %rcx
    andq $0xFF, %rcx
    incq %rcx
.Lgmd_gfni_psi_loop:
    vpbroadcastb %xmm13, %zmm11
    vgf2p8mulb %zmm10, %zmm11, %zmm12
    vpxorq %zmm12, %zmm4, %zmm4
    valignq $6, %zmm8, %zmm10, %zmm12
    vpalignr $15, %zmm12, %zmm10, %zmm10
    valignq $2, %zmm13, %zmm8, %zmm12
    vpalignr $1, %zmm13, %zmm12, %zmm13
    decq %rcx
    jnz .Lgmd_gfni_psi_loop
    vpblendmb %zmm4, %zmm8, %zmm4{%k5}

    vpxord %zmm5, %zmm5, %zmm5
    vmovdqa64 %zmm31, %zmm10
    vmovdqa64 %zmm4, %zmm13
    movq %r10, %rcx
    shrq $16, %rcx
    andq $0xFF, %rcx
.Lgmd_gfni_omega_loop:
    vpbroadcastb %xmm13, %zmm11
    vgf2p8mulb %zmm10, %zmm11, %zmm12
    vpxorq %zmm12, %zmm5, %zmm5
    valignq $6, %zmm8, %zmm10, %zmm12
    vpalignr $15, %zmm12, %zmm10, %zmm10
    valignq $2, %zmm13, %zmm8, %zmm12
    vpalignr $1, %zmm13, %zmm12, %zmm13
    decq %rcx
    jnz .Lgmd_gfni_omega_loop
    vpblendmb %zmm5, %zmm8, %zmm5{%k2}
    movq %r10, %rax
    andq $0xFF, %rax
    addq %rdi, %rax
    vpbroadcastb %eax, %zmm9
    vpcmpub $1, %zmm9, %zmm24, %k4
    vpblendmb %zmm5, %zmm8, %zmm5{%k4}

    vshufi64x2 $0x1B, %zmm4, %zmm4, %zmm14
    vpshufb %zmm25, %zmm14, %zmm14
    vshufi64x2 $0x1B, %zmm5, %zmm5, %zmm15
    vpshufb %zmm25, %zmm15, %zmm15

    xorq %rsi, %rsi
    xorq %r9, %r9

    vmovdqa64 %zmm26, %zmm16
    vgf2p8mulb %zmm16, %zmm16, %zmm17
    vpxord %zmm18, %zmm18, %zmm18
    vpxord %zmm19, %zmm19, %zmm19
    vmovdqa64 %zmm14, %zmm20
    vmovdqa64 %zmm15, %zmm21
    movq $64, %rcx
.Lgmd_gfni_chien_eval_c0:
    vpbroadcastb %xmm20, %zmm22
    vgf2p8mulb %zmm16, %zmm18, %zmm18
    vpxorq %zmm22, %zmm18, %zmm18
    vpbroadcastb %xmm21, %zmm23
    vgf2p8mulb %zmm16, %zmm19, %zmm19
    vpxorq %zmm23, %zmm19, %zmm19
    valignq $2, %zmm20, %zmm8, %zmm22
    vpalignr $1, %zmm20, %zmm22, %zmm20
    valignq $2, %zmm21, %zmm8, %zmm23
    vpalignr $1, %zmm21, %zmm23, %zmm21
    decq %rcx
    jnz .Lgmd_gfni_chien_eval_c0

    vpxord %zmm22, %zmm22, %zmm22
    vmovdqa64 %zmm14, %zmm20
    movq $32, %rcx
.Lgmd_gfni_chien_den_c0:
    vpbroadcastb %xmm20, %zmm23
    vgf2p8mulb %zmm17, %zmm22, %zmm22
    vpxorq %zmm23, %zmm22, %zmm22
    valignq $2, %zmm20, %zmm8, %zmm23
    vpalignr $2, %zmm20, %zmm23, %zmm20
    decq %rcx
    jnz .Lgmd_gfni_chien_den_c0

    vgf2p8affineinvqb $0x00, %zmm7, %zmm22, %zmm23
    vgf2p8mulb %zmm23, %zmm19, %zmm23
    vpcmpeqb %zmm8, %zmm18, %k1
    kandq %k6, %k1, %k1
    kmovq %k1, %rax
    popcntq %rax, %rcx
    addq %rcx, %rsi
    vpcmpeqb %zmm8, %zmm22, %k4
    kmovq %k4, %rcx
    movq %rax, %rdx
    andq %rcx, %rdx
    testq %rdx, %rdx
    setne %dl
    movzbl %dl, %edx
    orq %rdx, %r9
    notq %rcx
    andq %rcx, %rax
    kmovq %rax, %k1
    vpblendmb %zmm23, %zmm8, %zmm23{%k1}
    vpxorq %zmm23, %zmm0, %zmm0
    vpblendmb %zmm0, %zmm8, %zmm0{%k6}
    cmpq $64, %r8
    jbe .Lgmd_gfni_resyn

    vmovdqa64 %zmm27, %zmm16
    vgf2p8mulb %zmm16, %zmm16, %zmm17
    vpxord %zmm18, %zmm18, %zmm18
    vpxord %zmm19, %zmm19, %zmm19
    vmovdqa64 %zmm14, %zmm20
    vmovdqa64 %zmm15, %zmm21
    movq $64, %rcx
.Lgmd_gfni_chien_eval_c1:
    vpbroadcastb %xmm20, %zmm22
    vgf2p8mulb %zmm16, %zmm18, %zmm18
    vpxorq %zmm22, %zmm18, %zmm18
    vpbroadcastb %xmm21, %zmm23
    vgf2p8mulb %zmm16, %zmm19, %zmm19
    vpxorq %zmm23, %zmm19, %zmm19
    valignq $2, %zmm20, %zmm8, %zmm22
    vpalignr $1, %zmm20, %zmm22, %zmm20
    valignq $2, %zmm21, %zmm8, %zmm23
    vpalignr $1, %zmm21, %zmm23, %zmm21
    decq %rcx
    jnz .Lgmd_gfni_chien_eval_c1

    vpxord %zmm22, %zmm22, %zmm22
    vmovdqa64 %zmm14, %zmm20
    movq $32, %rcx
.Lgmd_gfni_chien_den_c1:
    vpbroadcastb %xmm20, %zmm23
    vgf2p8mulb %zmm17, %zmm22, %zmm22
    vpxorq %zmm23, %zmm22, %zmm22
    valignq $2, %zmm20, %zmm8, %zmm23
    vpalignr $2, %zmm20, %zmm23, %zmm20
    decq %rcx
    jnz .Lgmd_gfni_chien_den_c1

    vgf2p8affineinvqb $0x00, %zmm7, %zmm22, %zmm23
    vgf2p8mulb %zmm23, %zmm19, %zmm23
    vpcmpeqb %zmm8, %zmm18, %k1
    kandq %k7, %k1, %k1
    kmovq %k1, %rax
    popcntq %rax, %rcx
    addq %rcx, %rsi
    vpcmpeqb %zmm8, %zmm22, %k4
    kmovq %k4, %rcx
    movq %rax, %rdx
    andq %rcx, %rdx
    testq %rdx, %rdx
    setne %dl
    movzbl %dl, %edx
    orq %rdx, %r9
    notq %rcx
    andq %rcx, %rax
    kmovq %rax, %k1
    vpblendmb %zmm23, %zmm8, %zmm23{%k1}
    vpxorq %zmm23, %zmm1, %zmm1
    vpblendmb %zmm1, %zmm8, %zmm1{%k7}

.Lgmd_gfni_resyn:
    vpxord %zmm2, %zmm2, %zmm2
    vshufi64x2 $0x1B, %zmm1, %zmm1, %zmm20
    vpshufb %zmm25, %zmm20, %zmm20
    movq $64, %rcx
.Lgmd_gfni_resyn_hi:
    vpbroadcastb %xmm20, %zmm9
    vgf2p8mulb %zmm6, %zmm2, %zmm2
    vpxorq %zmm9, %zmm2, %zmm2
    valignq $2, %zmm20, %zmm8, %zmm9
    vpalignr $1, %zmm20, %zmm9, %zmm20
    decq %rcx
    jnz .Lgmd_gfni_resyn_hi

    vshufi64x2 $0x1B, %zmm0, %zmm0, %zmm20
    vpshufb %zmm25, %zmm20, %zmm20
    movq $64, %rcx
.Lgmd_gfni_resyn_lo:
    vpbroadcastb %xmm20, %zmm9
    vgf2p8mulb %zmm6, %zmm2, %zmm2
    vpxorq %zmm9, %zmm2, %zmm2
    valignq $2, %zmm20, %zmm8, %zmm9
    vpalignr $1, %zmm20, %zmm9, %zmm20
    decq %rcx
    jnz .Lgmd_gfni_resyn_lo

    vpblendmb %zmm2, %zmm8, %zmm2{%k2}
    vpcmpeqb %zmm8, %zmm2, %k1
    kmovq %k1, %rax
    xorl %edx, %edx
    cmpq $-1, %rax
    sete %dl

    vmovq %xmm29, %r11
    movq %r8, %rcx
    subq %r11, %rcx
.Lgmd_gfni_shift_msg:
    testq %rcx, %rcx
    jle .Lgmd_gfni_store_msg
    valignq $2, %zmm0, %zmm1, %zmm9
    vpalignr $1, %zmm0, %zmm9, %zmm0
    valignq $2, %zmm1, %zmm8, %zmm9
    vpalignr $1, %zmm1, %zmm9, %zmm1
    decq %rcx
    jmp .Lgmd_gfni_shift_msg

.Lgmd_gfni_store_msg:
    vmovq %xmm28, %rcx
    vpbroadcastb %r11d, %zmm9
    vpcmpub $1, %zmm9, %zmm24, %k1
    vmovdqu8 %zmm0, 0(%rcx){%k1}

    movq %r10, %r11
    shrq $8, %r11
    andq $0xFF, %r11
    andq $0xFF, %r10
    addq %rdi, %r10
    leaq (%rdi, %rdi), %rcx
    xorl %eax, %eax
    cmpq %r11, %rcx
    setbe %al
    xorl %ecx, %ecx
    cmpq %r10, %rsi
    sete %cl
    andl %ecx, %eax
    movl $1, %ecx
    subl %r9d, %ecx
    andl %ecx, %eax
    andl %edx, %eax

    kxorw %k1, %k1, %k1
    kxorw %k2, %k2, %k2
    kxorw %k3, %k3, %k3
    kxorw %k4, %k4, %k4
    kxorw %k5, %k5, %k5
    kxorw %k6, %k6, %k6
    kxorw %k7, %k7, %k7
    vpxord %zmm0, %zmm0, %zmm0
    vpxord %zmm1, %zmm1, %zmm1
    vpxord %zmm2, %zmm2, %zmm2
    vpxord %zmm3, %zmm3, %zmm3
    vpxord %zmm4, %zmm4, %zmm4
    vpxord %zmm5, %zmm5, %zmm5
    vpxord %zmm6, %zmm6, %zmm6
    vpxord %zmm7, %zmm7, %zmm7
    vpxord %zmm8, %zmm8, %zmm8
    vpxord %zmm9, %zmm9, %zmm9
    vpxord %zmm10, %zmm10, %zmm10
    vpxord %zmm11, %zmm11, %zmm11
    vpxord %zmm12, %zmm12, %zmm12
    vpxord %zmm13, %zmm13, %zmm13
    vpxord %zmm14, %zmm14, %zmm14
    vpxord %zmm15, %zmm15, %zmm15
    vpxord %zmm16, %zmm16, %zmm16
    vpxord %zmm17, %zmm17, %zmm17
    vpxord %zmm18, %zmm18, %zmm18
    vpxord %zmm19, %zmm19, %zmm19
    vpxord %zmm20, %zmm20, %zmm20
    vpxord %zmm21, %zmm21, %zmm21
    vpxord %zmm22, %zmm22, %zmm22
    vpxord %zmm23, %zmm23, %zmm23
    vpxord %zmm24, %zmm24, %zmm24
    vpxord %zmm25, %zmm25, %zmm25
    vpxord %zmm26, %zmm26, %zmm26
    vpxord %zmm27, %zmm27, %zmm27
    vpxord %zmm28, %zmm28, %zmm28
    vpxord %zmm29, %zmm29, %zmm29
    vpxord %zmm30, %zmm30, %zmm30
    vpxord %zmm31, %zmm31, %zmm31
#if defined(_WIN64)
    vmovdqu 16(%rsp), %xmm6
    movq $0, 16(%rsp)
    movq $0, 24(%rsp)
    vmovdqu 32(%rsp), %xmm7
    movq $0, 32(%rsp)
    movq $0, 40(%rsp)
    vmovdqu 48(%rsp), %xmm8
    movq $0, 48(%rsp)
    movq $0, 56(%rsp)
    vmovdqu 64(%rsp), %xmm9
    movq $0, 64(%rsp)
    movq $0, 72(%rsp)
    vmovdqu 80(%rsp), %xmm10
    movq $0, 80(%rsp)
    movq $0, 88(%rsp)
    vmovdqu 96(%rsp), %xmm11
    movq $0, 96(%rsp)
    movq $0, 104(%rsp)
    vmovdqu 112(%rsp), %xmm12
    movq $0, 112(%rsp)
    movq $0, 120(%rsp)
    vmovdqu 128(%rsp), %xmm13
    movq $0, 128(%rsp)
    movq $0, 136(%rsp)
    vmovdqu 144(%rsp), %xmm14
    movq $0, 144(%rsp)
    movq $0, 152(%rsp)
    vmovdqu 160(%rsp), %xmm15
    movq $0, 160(%rsp)
    movq $0, 168(%rsp)
    movq 0(%rsp), %rdi
    movq $0, 0(%rsp)
    movq 8(%rsp), %rsi
    movq $0, 8(%rsp)
    addq $184, %rsp
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
#else
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %rdi, %rdi
    xorq %rsi, %rsi
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
#endif
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_gmd_rs_trial_ct_gfni)

OHQC_FUNC_START(ohqc_gf256_rs_encode_avx2)
#if !defined(_WIN64)
    movq %rdi, %r10
    movq %r8, %r11
    movq %rsi, %r8
    movq %rdx, %r9
    movq %rcx, %rdx
#else
    subq $72, %rsp
    vmovdqu %xmm6, 0(%rsp)
    vmovdqu %xmm7, 16(%rsp)
    vmovdqu %xmm8, 32(%rsp)
    vmovdqu %xmm9, 48(%rsp)
    movq %rcx, %r10
    movq %rdx, %rax
    movq %r8, %rcx
    movq %r9, %rdx
    movq %rax, %r8
    movq %rcx, %r9
    movq 112(%rsp), %r11
#endif
    vpxor %ymm0, %ymm0, %ymm0
    vpxor %ymm1, %ymm1, %ymm1
    vbroadcasti128 80(%r11), %ymm8
    vmovdqu 0(%rdx), %ymm2
    vmovdqu 32(%rdx), %ymm3
    vpsrlw $4, %ymm2, %ymm6
    vpand %ymm8, %ymm6, %ymm6
    vpand %ymm8, %ymm2, %ymm2
    vpsrlw $4, %ymm3, %ymm7
    vpand %ymm8, %ymm7, %ymm7
    vpand %ymm8, %ymm3, %ymm3
    vpxor %xmm8, %xmm8, %xmm8
    testq %r9, %r9
    jz .Lrs_enc_avx2_done
.Lrs_enc_avx2_loop:
    decq %r9
    vextracti128 $1, %ymm1, %xmm4
    vpextrb $15, %xmm4, %eax
    movzbl (%r8, %r9), %ecx
    xorl %ecx, %eax
    vperm2i128 $0x21, %ymm1, %ymm0, %ymm5
    vpalignr $15, %ymm5, %ymm1, %ymm1
    vperm2i128 $0x08, %ymm0, %ymm0, %ymm5
    vpalignr $15, %ymm5, %ymm0, %ymm0
    vmovd %eax, %xmm5
    vpshufb %xmm8, %xmm5, %xmm5
    vpand 0(%r11), %xmm5, %xmm4
    vpcmpgtb %xmm5, %xmm8, %xmm9
    vpand 64(%r11), %xmm9, %xmm9
    vpaddb %xmm5, %xmm5, %xmm5
    vpxor %xmm9, %xmm5, %xmm5
    vpand 16(%r11), %xmm5, %xmm9
    vpxor %xmm9, %xmm4, %xmm4
    vpcmpgtb %xmm5, %xmm8, %xmm9
    vpand 64(%r11), %xmm9, %xmm9
    vpaddb %xmm5, %xmm5, %xmm5
    vpxor %xmm9, %xmm5, %xmm5
    vpand 32(%r11), %xmm5, %xmm9
    vpxor %xmm9, %xmm4, %xmm4
    vpcmpgtb %xmm5, %xmm8, %xmm9
    vpand 64(%r11), %xmm9, %xmm9
    vpaddb %xmm5, %xmm5, %xmm5
    vpxor %xmm9, %xmm5, %xmm5
    vpand 48(%r11), %xmm5, %xmm9
    vpxor %xmm9, %xmm4, %xmm4
    vinserti128 $1, %xmm4, %ymm4, %ymm4
    vpshufb %ymm2, %ymm4, %ymm9
    vpxor %ymm9, %ymm0, %ymm0
    vpshufb %ymm3, %ymm4, %ymm9
    vpxor %ymm9, %ymm1, %ymm1
    vpcmpgtb %xmm5, %xmm8, %xmm9
    vpand 64(%r11), %xmm9, %xmm9
    vpaddb %xmm5, %xmm5, %xmm5
    vpxor %xmm9, %xmm5, %xmm5
    vpand 0(%r11), %xmm5, %xmm4
    vpcmpgtb %xmm5, %xmm8, %xmm9
    vpand 64(%r11), %xmm9, %xmm9
    vpaddb %xmm5, %xmm5, %xmm5
    vpxor %xmm9, %xmm5, %xmm5
    vpand 16(%r11), %xmm5, %xmm9
    vpxor %xmm9, %xmm4, %xmm4
    vpcmpgtb %xmm5, %xmm8, %xmm9
    vpand 64(%r11), %xmm9, %xmm9
    vpaddb %xmm5, %xmm5, %xmm5
    vpxor %xmm9, %xmm5, %xmm5
    vpand 32(%r11), %xmm5, %xmm9
    vpxor %xmm9, %xmm4, %xmm4
    vpcmpgtb %xmm5, %xmm8, %xmm9
    vpand 64(%r11), %xmm9, %xmm9
    vpaddb %xmm5, %xmm5, %xmm5
    vpxor %xmm9, %xmm5, %xmm5
    vpand 48(%r11), %xmm5, %xmm9
    vpxor %xmm9, %xmm4, %xmm4
    vinserti128 $1, %xmm4, %ymm4, %ymm4
    vpshufb %ymm6, %ymm4, %ymm9
    vpxor %ymm9, %ymm0, %ymm0
    vpshufb %ymm7, %ymm4, %ymm9
    vpxor %ymm9, %ymm1, %ymm1
    testq %r9, %r9
    jnz .Lrs_enc_avx2_loop
.Lrs_enc_avx2_done:
    vmovdqu %ymm0, 0(%r10)
    vmovdqu %ymm1, 32(%r10)
    vpxor %ymm0, %ymm0, %ymm0
    vpxor %ymm1, %ymm1, %ymm1
    vpxor %ymm2, %ymm2, %ymm2
    vpxor %ymm3, %ymm3, %ymm3
    vpxor %ymm4, %ymm4, %ymm4
    vpxor %ymm5, %ymm5, %ymm5
    vpxor %ymm6, %ymm6, %ymm6
    vpxor %ymm7, %ymm7, %ymm7
    vpxor %ymm8, %ymm8, %ymm8
    vpxor %ymm9, %ymm9, %ymm9
#if defined(_WIN64)
    vmovdqu 0(%rsp), %xmm6
    movq $0, 0(%rsp)
    movq $0, 8(%rsp)
    vmovdqu 16(%rsp), %xmm7
    movq $0, 16(%rsp)
    movq $0, 24(%rsp)
    vmovdqu 32(%rsp), %xmm8
    movq $0, 32(%rsp)
    movq $0, 40(%rsp)
    vmovdqu 48(%rsp), %xmm9
    movq $0, 48(%rsp)
    movq $0, 56(%rsp)
    addq $72, %rsp
#else
    xorq %rdi, %rdi
    xorq %rsi, %rsi
#endif
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_gf256_rs_encode_avx2)

OHQC_FUNC_START(ohqc_gf256_rs_encode_ssse3)
#if !defined(_WIN64)
    movq %rdi, %r10
    movq %r8, %r11
    movq %rsi, %r8
    movq %rdx, %r9
    movq %rcx, %rdx
#else
    subq $168, %rsp
    movdqu %xmm6, 0(%rsp)
    movdqu %xmm7, 16(%rsp)
    movdqu %xmm8, 32(%rsp)
    movdqu %xmm9, 48(%rsp)
    movdqu %xmm10, 64(%rsp)
    movdqu %xmm11, 80(%rsp)
    movdqu %xmm12, 96(%rsp)
    movdqu %xmm13, 112(%rsp)
    movdqu %xmm14, 128(%rsp)
    movdqu %xmm15, 144(%rsp)
    movq %rcx, %r10
    movq %rdx, %rax
    movq %r8, %rcx
    movq %r9, %rdx
    movq %rax, %r8
    movq %rcx, %r9
    movq 208(%rsp), %r11
#endif
    pxor %xmm0, %xmm0
    pxor %xmm1, %xmm1
    pxor %xmm2, %xmm2
    pxor %xmm3, %xmm3
    movdqa 80(%r11), %xmm12
    movdqu 0(%rdx), %xmm4
    movdqu 16(%rdx), %xmm5
    movdqu 32(%rdx), %xmm6
    movdqu 48(%rdx), %xmm7
    movdqa %xmm4, %xmm8
    psrlw $4, %xmm8
    pand %xmm12, %xmm8
    pand %xmm12, %xmm4
    movdqa %xmm5, %xmm9
    psrlw $4, %xmm9
    pand %xmm12, %xmm9
    pand %xmm12, %xmm5
    movdqa %xmm6, %xmm10
    psrlw $4, %xmm10
    pand %xmm12, %xmm10
    pand %xmm12, %xmm6
    movdqa %xmm7, %xmm11
    psrlw $4, %xmm11
    pand %xmm12, %xmm11
    pand %xmm12, %xmm7
    pxor %xmm12, %xmm12
    testq %r9, %r9
    jz .Lrs_enc_ssse3_done
.Lrs_enc_ssse3_loop:
    decq %r9
    movdqa %xmm3, %xmm13
    psrldq $15, %xmm13
    movd %xmm13, %eax
    movzbl (%r8, %r9), %ecx
    xorl %ecx, %eax
    palignr $15, %xmm2, %xmm3
    palignr $15, %xmm1, %xmm2
    palignr $15, %xmm0, %xmm1
    pslldq $1, %xmm0
    movd %eax, %xmm14
    pshufb %xmm12, %xmm14
    movdqa %xmm14, %xmm13
    pand 0(%r11), %xmm13
    movdqa %xmm12, %xmm15
    pcmpgtb %xmm14, %xmm15
    pand 64(%r11), %xmm15
    paddb %xmm14, %xmm14
    pxor %xmm15, %xmm14
    movdqa %xmm14, %xmm15
    pand 16(%r11), %xmm15
    pxor %xmm15, %xmm13
    movdqa %xmm12, %xmm15
    pcmpgtb %xmm14, %xmm15
    pand 64(%r11), %xmm15
    paddb %xmm14, %xmm14
    pxor %xmm15, %xmm14
    movdqa %xmm14, %xmm15
    pand 32(%r11), %xmm15
    pxor %xmm15, %xmm13
    movdqa %xmm12, %xmm15
    pcmpgtb %xmm14, %xmm15
    pand 64(%r11), %xmm15
    paddb %xmm14, %xmm14
    pxor %xmm15, %xmm14
    movdqa %xmm14, %xmm15
    pand 48(%r11), %xmm15
    pxor %xmm15, %xmm13
    movdqa %xmm13, %xmm15
    pshufb %xmm4, %xmm15
    pxor %xmm15, %xmm0
    movdqa %xmm13, %xmm15
    pshufb %xmm5, %xmm15
    pxor %xmm15, %xmm1
    movdqa %xmm13, %xmm15
    pshufb %xmm6, %xmm15
    pxor %xmm15, %xmm2
    movdqa %xmm13, %xmm15
    pshufb %xmm7, %xmm15
    pxor %xmm15, %xmm3
    movdqa %xmm12, %xmm15
    pcmpgtb %xmm14, %xmm15
    pand 64(%r11), %xmm15
    paddb %xmm14, %xmm14
    pxor %xmm15, %xmm14
    movdqa %xmm14, %xmm13
    pand 0(%r11), %xmm13
    movdqa %xmm12, %xmm15
    pcmpgtb %xmm14, %xmm15
    pand 64(%r11), %xmm15
    paddb %xmm14, %xmm14
    pxor %xmm15, %xmm14
    movdqa %xmm14, %xmm15
    pand 16(%r11), %xmm15
    pxor %xmm15, %xmm13
    movdqa %xmm12, %xmm15
    pcmpgtb %xmm14, %xmm15
    pand 64(%r11), %xmm15
    paddb %xmm14, %xmm14
    pxor %xmm15, %xmm14
    movdqa %xmm14, %xmm15
    pand 32(%r11), %xmm15
    pxor %xmm15, %xmm13
    movdqa %xmm12, %xmm15
    pcmpgtb %xmm14, %xmm15
    pand 64(%r11), %xmm15
    paddb %xmm14, %xmm14
    pxor %xmm15, %xmm14
    movdqa %xmm14, %xmm15
    pand 48(%r11), %xmm15
    pxor %xmm15, %xmm13
    movdqa %xmm13, %xmm15
    pshufb %xmm8, %xmm15
    pxor %xmm15, %xmm0
    movdqa %xmm13, %xmm15
    pshufb %xmm9, %xmm15
    pxor %xmm15, %xmm1
    movdqa %xmm13, %xmm15
    pshufb %xmm10, %xmm15
    pxor %xmm15, %xmm2
    movdqa %xmm13, %xmm15
    pshufb %xmm11, %xmm15
    pxor %xmm15, %xmm3
    testq %r9, %r9
    jnz .Lrs_enc_ssse3_loop
.Lrs_enc_ssse3_done:
    movdqu %xmm0, 0(%r10)
    movdqu %xmm1, 16(%r10)
    movdqu %xmm2, 32(%r10)
    movdqu %xmm3, 48(%r10)
    pxor %xmm0, %xmm0
    pxor %xmm1, %xmm1
    pxor %xmm2, %xmm2
    pxor %xmm3, %xmm3
    pxor %xmm4, %xmm4
    pxor %xmm5, %xmm5
    pxor %xmm6, %xmm6
    pxor %xmm7, %xmm7
    pxor %xmm8, %xmm8
    pxor %xmm9, %xmm9
    pxor %xmm10, %xmm10
    pxor %xmm11, %xmm11
    pxor %xmm12, %xmm12
    pxor %xmm13, %xmm13
    pxor %xmm14, %xmm14
    pxor %xmm15, %xmm15
#if defined(_WIN64)
    movdqu 0(%rsp), %xmm6
    movq $0, 0(%rsp)
    movq $0, 8(%rsp)
    movdqu 16(%rsp), %xmm7
    movq $0, 16(%rsp)
    movq $0, 24(%rsp)
    movdqu 32(%rsp), %xmm8
    movq $0, 32(%rsp)
    movq $0, 40(%rsp)
    movdqu 48(%rsp), %xmm9
    movq $0, 48(%rsp)
    movq $0, 56(%rsp)
    movdqu 64(%rsp), %xmm10
    movq $0, 64(%rsp)
    movq $0, 72(%rsp)
    movdqu 80(%rsp), %xmm11
    movq $0, 80(%rsp)
    movq $0, 88(%rsp)
    movdqu 96(%rsp), %xmm12
    movq $0, 96(%rsp)
    movq $0, 104(%rsp)
    movdqu 112(%rsp), %xmm13
    movq $0, 112(%rsp)
    movq $0, 120(%rsp)
    movdqu 128(%rsp), %xmm14
    movq $0, 128(%rsp)
    movq $0, 136(%rsp)
    movdqu 144(%rsp), %xmm15
    movq $0, 144(%rsp)
    movq $0, 152(%rsp)
    addq $168, %rsp
#else
    xorq %rdi, %rdi
    xorq %rsi, %rsi
#endif
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
    ret
OHQC_FUNC_END(ohqc_gf256_rs_encode_ssse3)

OHQC_FUNC_START(ohqc_gf256_mul_acc_avx2)
#if defined(_WIN64)
    subq $24, %rsp
    movq %rdi, 0(%rsp)
    movq %rsi, 8(%rsp)
    movq %rcx, %rdi
    movq %rdx, %rsi
    movq %r8, %rdx
    movq %r9, %rcx
    movq 64(%rsp), %r8
#endif
    vmovd %edx, %xmm2
    vpxor %xmm3, %xmm3, %xmm3
    vpshufb %xmm3, %xmm2, %xmm2
    vpand 0(%r8), %xmm2, %xmm0
    vpcmpgtb %xmm2, %xmm3, %xmm4
    vpand 64(%r8), %xmm4, %xmm4
    vpaddb %xmm2, %xmm2, %xmm2
    vpxor %xmm4, %xmm2, %xmm2
    vpand 16(%r8), %xmm2, %xmm4
    vpxor %xmm4, %xmm0, %xmm0
    vpcmpgtb %xmm2, %xmm3, %xmm4
    vpand 64(%r8), %xmm4, %xmm4
    vpaddb %xmm2, %xmm2, %xmm2
    vpxor %xmm4, %xmm2, %xmm2
    vpand 32(%r8), %xmm2, %xmm4
    vpxor %xmm4, %xmm0, %xmm0
    vpcmpgtb %xmm2, %xmm3, %xmm4
    vpand 64(%r8), %xmm4, %xmm4
    vpaddb %xmm2, %xmm2, %xmm2
    vpxor %xmm4, %xmm2, %xmm2
    vpand 48(%r8), %xmm2, %xmm4
    vpxor %xmm4, %xmm0, %xmm0
    vpcmpgtb %xmm2, %xmm3, %xmm4
    vpand 64(%r8), %xmm4, %xmm4
    vpaddb %xmm2, %xmm2, %xmm2
    vpxor %xmm4, %xmm2, %xmm2
    vpand 0(%r8), %xmm2, %xmm1
    vpcmpgtb %xmm2, %xmm3, %xmm4
    vpand 64(%r8), %xmm4, %xmm4
    vpaddb %xmm2, %xmm2, %xmm2
    vpxor %xmm4, %xmm2, %xmm2
    vpand 16(%r8), %xmm2, %xmm4
    vpxor %xmm4, %xmm1, %xmm1
    vpcmpgtb %xmm2, %xmm3, %xmm4
    vpand 64(%r8), %xmm4, %xmm4
    vpaddb %xmm2, %xmm2, %xmm2
    vpxor %xmm4, %xmm2, %xmm2
    vpand 32(%r8), %xmm2, %xmm4
    vpxor %xmm4, %xmm1, %xmm1
    vpcmpgtb %xmm2, %xmm3, %xmm4
    vpand 64(%r8), %xmm4, %xmm4
    vpaddb %xmm2, %xmm2, %xmm2
    vpxor %xmm4, %xmm2, %xmm2
    vpand 48(%r8), %xmm2, %xmm4
    vpxor %xmm4, %xmm1, %xmm1
    vinserti128 $1, %xmm0, %ymm0, %ymm0
    vinserti128 $1, %xmm1, %ymm1, %ymm1
    vbroadcasti128 80(%r8), %ymm2
    testq %rcx, %rcx
    jz .Lgf256_avx2_done
.Lgf256_avx2_loop:
    vmovdqu 0(%rsi), %ymm3
    vpand %ymm2, %ymm3, %ymm4
    vpsrlw $4, %ymm3, %ymm3
    vpand %ymm2, %ymm3, %ymm3
    vpshufb %ymm4, %ymm0, %ymm4
    vpshufb %ymm3, %ymm1, %ymm3
    vpxor %ymm3, %ymm4, %ymm4
    vpxor 0(%rdi), %ymm4, %ymm4
    vmovdqu %ymm4, 0(%rdi)
    addq $32, %rsi
    addq $32, %rdi
    decq %rcx
    jnz .Lgf256_avx2_loop
.Lgf256_avx2_done:
    vpxor %ymm0, %ymm0, %ymm0
    vpxor %ymm1, %ymm1, %ymm1
    vpxor %ymm2, %ymm2, %ymm2
    vpxor %ymm3, %ymm3, %ymm3
    vpxor %ymm4, %ymm4, %ymm4
#if defined(_WIN64)
    movq 0(%rsp), %rdi
    movq $0, 0(%rsp)
    movq 8(%rsp), %rsi
    movq $0, 8(%rsp)
    addq $24, %rsp
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %rcx, %rcx
    xorq %rdx, %rdx
#else
    xorq %r8, %r8
    xorq %rcx, %rcx
    xorq %rdi, %rdi
    xorq %rdx, %rdx
    xorq %rsi, %rsi
#endif
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_gf256_mul_acc_avx2)

OHQC_FUNC_START(ohqc_gf256_mul_acc_ssse3)
#if defined(_WIN64)
    subq $24, %rsp
    movq %rdi, 0(%rsp)
    movq %rsi, 8(%rsp)
    movq %rcx, %rdi
    movq %rdx, %rsi
    movq %r8, %rdx
    movq %r9, %rcx
    movq 64(%rsp), %r8
#endif
    movd %edx, %xmm2
    pxor %xmm3, %xmm3
    pshufb %xmm3, %xmm2
    movdqa %xmm2, %xmm0
    pand 0(%r8), %xmm0
    movdqa %xmm3, %xmm4
    pcmpgtb %xmm2, %xmm4
    pand 64(%r8), %xmm4
    paddb %xmm2, %xmm2
    pxor %xmm4, %xmm2
    movdqa %xmm2, %xmm4
    pand 16(%r8), %xmm4
    pxor %xmm4, %xmm0
    movdqa %xmm3, %xmm4
    pcmpgtb %xmm2, %xmm4
    pand 64(%r8), %xmm4
    paddb %xmm2, %xmm2
    pxor %xmm4, %xmm2
    movdqa %xmm2, %xmm4
    pand 32(%r8), %xmm4
    pxor %xmm4, %xmm0
    movdqa %xmm3, %xmm4
    pcmpgtb %xmm2, %xmm4
    pand 64(%r8), %xmm4
    paddb %xmm2, %xmm2
    pxor %xmm4, %xmm2
    movdqa %xmm2, %xmm4
    pand 48(%r8), %xmm4
    pxor %xmm4, %xmm0
    movdqa %xmm3, %xmm4
    pcmpgtb %xmm2, %xmm4
    pand 64(%r8), %xmm4
    paddb %xmm2, %xmm2
    pxor %xmm4, %xmm2
    movdqa %xmm2, %xmm1
    pand 0(%r8), %xmm1
    movdqa %xmm3, %xmm4
    pcmpgtb %xmm2, %xmm4
    pand 64(%r8), %xmm4
    paddb %xmm2, %xmm2
    pxor %xmm4, %xmm2
    movdqa %xmm2, %xmm4
    pand 16(%r8), %xmm4
    pxor %xmm4, %xmm1
    movdqa %xmm3, %xmm4
    pcmpgtb %xmm2, %xmm4
    pand 64(%r8), %xmm4
    paddb %xmm2, %xmm2
    pxor %xmm4, %xmm2
    movdqa %xmm2, %xmm4
    pand 32(%r8), %xmm4
    pxor %xmm4, %xmm1
    movdqa %xmm3, %xmm4
    pcmpgtb %xmm2, %xmm4
    pand 64(%r8), %xmm4
    paddb %xmm2, %xmm2
    pxor %xmm4, %xmm2
    movdqa %xmm2, %xmm4
    pand 48(%r8), %xmm4
    pxor %xmm4, %xmm1
    movdqa 80(%r8), %xmm2
    testq %rcx, %rcx
    jz .Lgf256_sse_done
.Lgf256_sse_loop:
    movdqu 0(%rsi), %xmm3
    movdqa %xmm3, %xmm4
    pand %xmm2, %xmm4
    psrlw $4, %xmm3
    pand %xmm2, %xmm3
    movdqa %xmm0, %xmm5
    pshufb %xmm4, %xmm5
    movdqa %xmm1, %xmm4
    pshufb %xmm3, %xmm4
    pxor %xmm4, %xmm5
    movdqu 0(%rdi), %xmm3
    pxor %xmm3, %xmm5
    movdqu %xmm5, 0(%rdi)
    addq $16, %rsi
    addq $16, %rdi
    decq %rcx
    jnz .Lgf256_sse_loop
.Lgf256_sse_done:
    pxor %xmm0, %xmm0
    pxor %xmm1, %xmm1
    pxor %xmm2, %xmm2
    pxor %xmm3, %xmm3
    pxor %xmm4, %xmm4
    pxor %xmm5, %xmm5
#if defined(_WIN64)
    movq 0(%rsp), %rdi
    movq $0, 0(%rsp)
    movq 8(%rsp), %rsi
    movq $0, 8(%rsp)
    addq $24, %rsp
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %rcx, %rcx
    xorq %rdx, %rdx
#else
    xorq %r8, %r8
    xorq %rcx, %rcx
    xorq %rdi, %rdi
    xorq %rdx, %rdx
    xorq %rsi, %rsi
#endif
    ret
OHQC_FUNC_END(ohqc_gf256_mul_acc_ssse3)

OHQC_FUNC_START(ohqc_gf256_rs_encode_gfni_avx2)
#if !defined(_WIN64)
    movq %rdi, %r10
    movq %rsi, %r8
    movq %rdx, %r9
    movq %rcx, %r11
#else
    movq %rcx, %r10
    movq %r8, %rax
    movq %rdx, %r8
    movq %r9, %r11
    movq %rax, %r9
#endif
    vpxor %ymm0, %ymm0, %ymm0
    vpxor %ymm1, %ymm1, %ymm1
    vmovdqu 0(%r11), %ymm2
    vmovdqu 32(%r11), %ymm3
    testq %r9, %r9
    jz .Lrs_enc_gfni2_done
.Lrs_enc_gfni2_loop:
    decq %r9
    vextracti128 $1, %ymm1, %xmm4
    vpextrb $15, %xmm4, %eax
    movzbl (%r8, %r9), %ecx
    xorl %ecx, %eax
    vperm2i128 $0x21, %ymm1, %ymm0, %ymm5
    vpalignr $15, %ymm5, %ymm1, %ymm1
    vperm2i128 $0x08, %ymm0, %ymm0, %ymm5
    vpalignr $15, %ymm5, %ymm0, %ymm0
    vmovd %eax, %xmm4
    vpbroadcastb %xmm4, %ymm4
    vgf2p8mulb %ymm2, %ymm4, %ymm5
    vpxor %ymm5, %ymm0, %ymm0
    vgf2p8mulb %ymm3, %ymm4, %ymm5
    vpxor %ymm5, %ymm1, %ymm1
    testq %r9, %r9
    jnz .Lrs_enc_gfni2_loop
.Lrs_enc_gfni2_done:
    vmovdqu %ymm0, 0(%r10)
    vmovdqu %ymm1, 32(%r10)
    vpxor %ymm0, %ymm0, %ymm0
    vpxor %ymm1, %ymm1, %ymm1
    vpxor %ymm2, %ymm2, %ymm2
    vpxor %ymm3, %ymm3, %ymm3
    vpxor %ymm4, %ymm4, %ymm4
    vpxor %ymm5, %ymm5, %ymm5
#if !defined(_WIN64)
    xorq %rdi, %rdi
    xorq %rsi, %rsi
#endif
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_gf256_rs_encode_gfni_avx2)

OHQC_FUNC_START(ohqc_rs_decode_ct_gfni_avx2)
#if defined(_WIN64)
    subq $184, %rsp
    movq %rdi, 0(%rsp)
    movq %rsi, 8(%rsp)
    vmovdqu %xmm6, 16(%rsp)
    vmovdqu %xmm7, 32(%rsp)
    vmovdqu %xmm8, 48(%rsp)
    vmovdqu %xmm9, 64(%rsp)
    vmovdqu %xmm10, 80(%rsp)
    vmovdqu %xmm11, 96(%rsp)
    vmovdqu %xmm12, 112(%rsp)
    vmovdqu %xmm13, 128(%rsp)
    vmovdqu %xmm14, 144(%rsp)
    vmovdqu %xmm15, 160(%rsp)
    vmovq %rdx, %xmm15
    vmovq %rcx, %xmm14
    vpunpcklqdq %xmm14, %xmm15, %xmm15
    vmovq %r9, %xmm14
    vinserti128 $1, %xmm14, %ymm15, %ymm15
    movq %rdx, %rsi
    movq 224(%rsp), %r10
#else
    movq %r8, %r10
    movq %rdx, %r8
    vmovq %rsi, %xmm15
    vmovq %rdi, %xmm14
    vpunpcklqdq %xmm14, %xmm15, %xmm15
    vmovq %rcx, %xmm14
    vinserti128 $1, %xmm14, %ymm15, %ymm15
#endif
    leaq .Lrs_gfni_consts(%rip), %r11
    vmovdqa 0(%r11), %ymm12
    vmovdqa 32(%r11), %ymm13
    vpxor %ymm0, %ymm0, %ymm0
    vpxor %ymm1, %ymm1, %ymm1
    movq %r8, %rcx
.Lrs_dec2_syn_loop:
    decq %rcx
    movzbl (%rsi, %rcx), %eax
    vmovd %eax, %xmm9
    vpbroadcastb %xmm9, %ymm9
    vgf2p8mulb %ymm12, %ymm0, %ymm0
    vgf2p8mulb %ymm13, %ymm1, %ymm1
    vpxor %ymm9, %ymm0, %ymm0
    vpxor %ymm9, %ymm1, %ymm1
    testq %rcx, %rcx
    jnz .Lrs_dec2_syn_loop

    vmovdqa 64(%r11), %ymm12
    vmovdqa 96(%r11), %ymm13
    leaq (%r10, %r10), %r11
    vmovd %r11d, %xmm9
    vpbroadcastb %xmm9, %ymm9
    vpcmpgtb %ymm12, %ymm9, %ymm10
    vpcmpgtb %ymm13, %ymm9, %ymm11
    vpand %ymm10, %ymm0, %ymm0
    vpand %ymm11, %ymm1, %ymm1

    movl $1, %eax
    vmovq %rax, %xmm2
    vpxor %ymm3, %ymm3, %ymm3
    vmovq %rax, %xmm4
    vpxor %ymm5, %ymm5, %ymm5
    vpxor %ymm6, %ymm6, %ymm6
    vpxor %ymm7, %ymm7, %ymm7
    vmovdqa %ymm0, %ymm8
    vmovdqa %ymm1, %ymm9
    xorq %rdi, %rdi
    movq $1, %rsi
    xorq %r9, %r9

.Lrs_dec2_bm_loop:
    vperm2i128 $0x21, %ymm7, %ymm6, %ymm10
    vpalignr $15, %ymm10, %ymm7, %ymm7
    vperm2i128 $0x08, %ymm6, %ymm6, %ymm10
    vpalignr $15, %ymm10, %ymm6, %ymm6
    vpextrb $0, %xmm8, %eax
    vmovd %eax, %xmm10
    vpor %ymm10, %ymm6, %ymm6
    vperm2i128 $0x21, %ymm9, %ymm8, %ymm10
    vpalignr $1, %ymm8, %ymm10, %ymm8
    vperm2i128 $0x81, %ymm9, %ymm9, %ymm10
    vpalignr $1, %ymm9, %ymm10, %ymm9

    vmovd %edi, %xmm10
    vpbroadcastb %xmm10, %ymm10
    vpcmpgtb %ymm10, %ymm12, %ymm11
    vpandn %ymm2, %ymm11, %ymm11
    vgf2p8mulb %ymm6, %ymm11, %ymm11
    vpcmpgtb %ymm10, %ymm13, %ymm10
    vpandn %ymm3, %ymm10, %ymm10
    vgf2p8mulb %ymm7, %ymm10, %ymm10
    vpxor %ymm10, %ymm11, %ymm10
    vextracti128 $1, %ymm10, %xmm11
    vpxor %xmm11, %xmm10, %xmm10
    vpsrldq $8, %xmm10, %xmm11
    vpxor %xmm11, %xmm10, %xmm10
    vmovq %xmm10, %rax
    movq %rax, %rdx
    shrq $32, %rdx
    xorl %edx, %eax
    movl %eax, %edx
    shrl $16, %edx
    xorl %edx, %eax
    movl %eax, %edx
    shrl $8, %edx
    xorl %edx, %eax
    movzbl %al, %eax

    movabsq $0x0102040810204080, %rcx
    vmovq %rcx, %xmm14
    vmovq %rsi, %xmm10
    vgf2p8affineinvqb $0x00, %xmm14, %xmm10, %xmm10
    vmovd %eax, %xmm11
    vgf2p8mulb %xmm10, %xmm11, %xmm11
    vpbroadcastb %xmm11, %ymm10

    vperm2i128 $0x21, %ymm5, %ymm4, %ymm11
    vpalignr $15, %ymm11, %ymm5, %ymm5
    vperm2i128 $0x08, %ymm4, %ymm4, %ymm11
    vpalignr $15, %ymm11, %ymm4, %ymm4

    xorl %edx, %edx
    testq %rax, %rax
    setne %dl
    leaq (%rdi, %rdi), %rcx
    cmpq %r9, %rcx
    setbe %cl
    movzbl %cl, %ecx
    andq %rcx, %rdx
    negq %rdx
    vmovq %rdx, %xmm14
    vpbroadcastq %xmm14, %ymm14

    vgf2p8mulb %ymm4, %ymm10, %ymm11
    vpxor %ymm2, %ymm4, %ymm4
    vpandn %ymm4, %ymm14, %ymm4
    vpxor %ymm2, %ymm4, %ymm4
    vpxor %ymm11, %ymm2, %ymm2

    vgf2p8mulb %ymm5, %ymm10, %ymm11
    vpxor %ymm3, %ymm5, %ymm5
    vpandn %ymm5, %ymm14, %ymm5
    vpxor %ymm3, %ymm5, %ymm5
    vpxor %ymm11, %ymm3, %ymm3

    leaq 1(%r9), %rcx
    subq %rdi, %rcx
    testq %rdx, %rdx
    cmovneq %rcx, %rdi
    cmovneq %rax, %rsi

    incq %r9
    cmpq %r11, %r9
    jb .Lrs_dec2_bm_loop

    vmovd %r10d, %xmm9
    vpbroadcastb %xmm9, %ymm9
    vpcmpgtb %ymm9, %ymm12, %ymm10
    vpandn %ymm2, %ymm10, %ymm2
    vpcmpgtb %ymm9, %ymm13, %ymm10
    vpandn %ymm3, %ymm10, %ymm3

    vpxor %ymm4, %ymm4, %ymm4
    vpxor %ymm5, %ymm5, %ymm5
    vmovdqa %ymm0, %ymm6
    vmovdqa %ymm1, %ymm7
    vmovdqa %ymm2, %ymm8
    vmovdqa %ymm3, %ymm9
    movq %r10, %rcx
.Lrs_dec2_omega_loop:
    vpbroadcastb %xmm8, %ymm10
    vgf2p8mulb %ymm6, %ymm10, %ymm11
    vpxor %ymm11, %ymm4, %ymm4
    vgf2p8mulb %ymm7, %ymm10, %ymm11
    vpxor %ymm11, %ymm5, %ymm5
    vperm2i128 $0x21, %ymm7, %ymm6, %ymm10
    vpalignr $15, %ymm10, %ymm7, %ymm7
    vperm2i128 $0x08, %ymm6, %ymm6, %ymm10
    vpalignr $15, %ymm10, %ymm6, %ymm6
    vperm2i128 $0x21, %ymm9, %ymm8, %ymm10
    vpalignr $1, %ymm8, %ymm10, %ymm8
    vperm2i128 $0x81, %ymm9, %ymm9, %ymm10
    vpalignr $1, %ymm9, %ymm10, %ymm9
    decq %rcx
    jnz .Lrs_dec2_omega_loop

    vmovd %r10d, %xmm9
    vpbroadcastb %xmm9, %ymm9
    vpcmpgtb %ymm12, %ymm9, %ymm10
    vpand %ymm10, %ymm4, %ymm4

    leaq .Lrs_gfni_consts(%rip), %rax
    vmovdqa 128(%rax), %ymm13
    vperm2i128 $0x01, %ymm2, %ymm2, %ymm3
    vpshufb %ymm13, %ymm3, %ymm3
    vperm2i128 $0x01, %ymm4, %ymm4, %ymm4
    vpshufb %ymm13, %ymm4, %ymm4

    vpxor %ymm0, %ymm0, %ymm0
    vpxor %ymm1, %ymm1, %ymm1
    vpxor %ymm2, %ymm2, %ymm2
    vpxor %ymm14, %ymm14, %ymm14
    movabsq $0x0102040810204080, %rax
    vmovq %rax, %xmm5
    vpbroadcastq %xmm5, %ymm5

    xorq %rsi, %rsi
    xorq %r9, %r9
    xorq %r11, %r11

.Lrs_dec2_chien_chunk_loop:
    leaq .Lrs_gfni_consts(%rip), %rax
    addq %r11, %rax
    vmovdqa 192(%rax), %ymm6
    vpxor %ymm8, %ymm8, %ymm8
    vpxor %ymm9, %ymm9, %ymm9
    vmovdqa %ymm3, %ymm10
    vmovdqa %ymm4, %ymm11
    movq $32, %rcx
.Lrs_dec2_chien_eval:
    vpbroadcastb %xmm10, %ymm7
    vgf2p8mulb %ymm6, %ymm8, %ymm8
    vpxor %ymm7, %ymm8, %ymm8
    vpbroadcastb %xmm11, %ymm7
    vgf2p8mulb %ymm6, %ymm9, %ymm9
    vpxor %ymm7, %ymm9, %ymm9
    vperm2i128 $0x81, %ymm10, %ymm10, %ymm7
    vpalignr $1, %ymm10, %ymm7, %ymm10
    vperm2i128 $0x81, %ymm11, %ymm11, %ymm7
    vpalignr $1, %ymm11, %ymm7, %ymm11
    decq %rcx
    jnz .Lrs_dec2_chien_eval

    vgf2p8mulb %ymm6, %ymm6, %ymm7
    vpxor %ymm6, %ymm6, %ymm6
    vmovdqa %ymm3, %ymm10
    movq $16, %rcx
.Lrs_dec2_chien_den:
    vpbroadcastb %xmm10, %ymm11
    vgf2p8mulb %ymm7, %ymm6, %ymm6
    vpxor %ymm11, %ymm6, %ymm6
    vperm2i128 $0x81, %ymm10, %ymm10, %ymm11
    vpalignr $2, %ymm10, %ymm11, %ymm10
    decq %rcx
    jnz .Lrs_dec2_chien_den

    movq %r8, %rax
    subq %r11, %rax
    cmpq $32, %rax
    jbe .Lrs_dec2_rem_ok
    movq $32, %rax
.Lrs_dec2_rem_ok:
    vmovd %eax, %xmm10
    vpbroadcastb %xmm10, %ymm10
    vpcmpgtb %ymm12, %ymm10, %ymm10

    vgf2p8affineinvqb $0x00, %ymm5, %ymm6, %ymm7
    vgf2p8mulb %ymm7, %ymm9, %ymm7
    vpcmpeqb %ymm14, %ymm8, %ymm8
    vpand %ymm10, %ymm8, %ymm8
    vpcmpeqb %ymm14, %ymm6, %ymm6

    vpmovmskb %ymm8, %eax
    vpmovmskb %ymm6, %ecx
    andl %eax, %ecx
    xorl %edx, %edx
    testl %ecx, %ecx
    setne %dl
    orq %rdx, %r9

    movl %eax, %edx
    shrl $1, %edx
    andl $0x55555555, %edx
    subl %edx, %eax
    movl %eax, %edx
    andl $0x33333333, %eax
    shrl $2, %edx
    andl $0x33333333, %edx
    addl %edx, %eax
    movl %eax, %edx
    shrl $4, %edx
    addl %edx, %eax
    andl $0x0F0F0F0F, %eax
    movl $0x01010101, %edx
    imulq %rdx, %rax
    shrq $24, %rax
    movzbl %al, %eax
    addq %rax, %rsi

    vpandn %ymm8, %ymm6, %ymm8
    vpand %ymm8, %ymm7, %ymm7

    vmovq %xmm15, %rax
    addq %r11, %rax
    movq %r8, %rcx
    subq %r11, %rcx
    cmpq $32, %rcx
    jb .Lrs_dec2_load_tail
    vmovdqu 0(%rax), %ymm11
    jmp .Lrs_dec2_load_done
.Lrs_dec2_load_tail:
    cmpq $16, %rcx
    jb .Lrs_dec2_load_lt16
    vmovdqu 0(%rax), %xmm11
    je .Lrs_dec2_load_done
    vpxor %xmm10, %xmm10, %xmm10
.Lrs_dec2_load_hi_loop:
    decq %rcx
    vpslldq $1, %xmm10, %xmm10
    movzbl (%rax, %rcx), %edx
    vmovd %edx, %xmm6
    vpor %xmm6, %xmm10, %xmm10
    cmpq $16, %rcx
    ja .Lrs_dec2_load_hi_loop
    vinserti128 $1, %xmm10, %ymm11, %ymm11
    jmp .Lrs_dec2_load_done
.Lrs_dec2_load_lt16:
    vpxor %ymm11, %ymm11, %ymm11
.Lrs_dec2_load_lo_loop:
    decq %rcx
    vpslldq $1, %xmm11, %xmm11
    movzbl (%rax, %rcx), %edx
    vmovd %edx, %xmm6
    vpor %xmm6, %xmm11, %xmm11
    testq %rcx, %rcx
    jnz .Lrs_dec2_load_lo_loop
.Lrs_dec2_load_done:
    vpxor %ymm7, %ymm11, %ymm11
    cmpq $0, %r11
    je .Lrs_dec2_store_c0
    cmpq $32, %r11
    je .Lrs_dec2_store_c1
    vmovdqa %ymm11, %ymm2
    jmp .Lrs_dec2_next_chunk
.Lrs_dec2_store_c0:
    vmovdqa %ymm11, %ymm0
    jmp .Lrs_dec2_next_chunk
.Lrs_dec2_store_c1:
    vmovdqa %ymm11, %ymm1
.Lrs_dec2_next_chunk:
    addq $32, %r11
    cmpq %r8, %r11
    jb .Lrs_dec2_chien_chunk_loop

    leaq .Lrs_gfni_consts(%rip), %rax
    vmovdqa 0(%rax), %ymm6
    vmovdqa 32(%rax), %ymm7
    vmovdqa 96(%rax), %ymm10
    vpxor %ymm4, %ymm4, %ymm4
    vpxor %ymm5, %ymm5, %ymm5

    cmpq $64, %r8
    jbe .Lrs_dec2_resyn_c1
    vperm2i128 $0x01, %ymm2, %ymm2, %ymm8
    vpshufb %ymm13, %ymm8, %ymm8
    movq $32, %rcx
.Lrs_dec2_resyn_loop2:
    vpbroadcastb %xmm8, %ymm9
    vgf2p8mulb %ymm6, %ymm4, %ymm4
    vgf2p8mulb %ymm7, %ymm5, %ymm5
    vpxor %ymm9, %ymm4, %ymm4
    vpxor %ymm9, %ymm5, %ymm5
    vperm2i128 $0x81, %ymm8, %ymm8, %ymm9
    vpalignr $1, %ymm8, %ymm9, %ymm8
    decq %rcx
    jnz .Lrs_dec2_resyn_loop2

.Lrs_dec2_resyn_c1:
    cmpq $32, %r8
    jbe .Lrs_dec2_resyn_c0
    vperm2i128 $0x01, %ymm1, %ymm1, %ymm8
    vpshufb %ymm13, %ymm8, %ymm8
    movq $32, %rcx
.Lrs_dec2_resyn_loop1:
    vpbroadcastb %xmm8, %ymm9
    vgf2p8mulb %ymm6, %ymm4, %ymm4
    vgf2p8mulb %ymm7, %ymm5, %ymm5
    vpxor %ymm9, %ymm4, %ymm4
    vpxor %ymm9, %ymm5, %ymm5
    vperm2i128 $0x81, %ymm8, %ymm8, %ymm9
    vpalignr $1, %ymm8, %ymm9, %ymm8
    decq %rcx
    jnz .Lrs_dec2_resyn_loop1

.Lrs_dec2_resyn_c0:
    vperm2i128 $0x01, %ymm0, %ymm0, %ymm8
    vpshufb %ymm13, %ymm8, %ymm8
    movq $32, %rcx
.Lrs_dec2_resyn_loop0:
    vpbroadcastb %xmm8, %ymm9
    vgf2p8mulb %ymm6, %ymm4, %ymm4
    vgf2p8mulb %ymm7, %ymm5, %ymm5
    vpxor %ymm9, %ymm4, %ymm4
    vpxor %ymm9, %ymm5, %ymm5
    vperm2i128 $0x81, %ymm8, %ymm8, %ymm9
    vpalignr $1, %ymm8, %ymm9, %ymm8
    decq %rcx
    jnz .Lrs_dec2_resyn_loop0

    leaq (%r10, %r10), %rax
    vmovd %eax, %xmm9
    vpbroadcastb %xmm9, %ymm9
    vpcmpgtb %ymm12, %ymm9, %ymm11
    vpand %ymm11, %ymm4, %ymm4
    vpcmpgtb %ymm10, %ymm9, %ymm11
    vpand %ymm11, %ymm5, %ymm5
    vpor %ymm5, %ymm4, %ymm4
    xorl %edx, %edx
    vptest %ymm4, %ymm4
    sete %dl

    vextracti128 $1, %ymm15, %xmm10
    vmovq %xmm10, %r11
    movq %r8, %rcx
    subq %r11, %rcx
.Lrs_dec2_shift_msg:
    testq %rcx, %rcx
    jbe .Lrs_dec2_store_init
    vperm2i128 $0x21, %ymm1, %ymm0, %ymm9
    vpalignr $1, %ymm0, %ymm9, %ymm0
    vperm2i128 $0x21, %ymm2, %ymm1, %ymm9
    vpalignr $1, %ymm1, %ymm9, %ymm1
    vperm2i128 $0x81, %ymm2, %ymm2, %ymm9
    vpalignr $1, %ymm2, %ymm9, %ymm2
    decq %rcx
    jmp .Lrs_dec2_shift_msg

.Lrs_dec2_store_init:
    vpsrldq $8, %xmm15, %xmm10
    vmovq %xmm10, %r8
    xorq %rcx, %rcx
.Lrs_dec2_store_loop:
    vpextrb $0, %xmm0, %eax
    movb %al, (%r8, %rcx)
    vperm2i128 $0x21, %ymm1, %ymm0, %ymm9
    vpalignr $1, %ymm0, %ymm9, %ymm0
    vperm2i128 $0x21, %ymm2, %ymm1, %ymm9
    vpalignr $1, %ymm1, %ymm9, %ymm1
    vperm2i128 $0x81, %ymm2, %ymm2, %ymm9
    vpalignr $1, %ymm2, %ymm9, %ymm2
    incq %rcx
    cmpq %r11, %rcx
    jb .Lrs_dec2_store_loop

    xorl %eax, %eax
    cmpq %r10, %rdi
    setbe %al
    xorl %ecx, %ecx
    cmpq %rdi, %rsi
    sete %cl
    andl %ecx, %eax
    movl $1, %ecx
    subl %r9d, %ecx
    andl %ecx, %eax
    andl %edx, %eax

    vpxor %ymm0, %ymm0, %ymm0
    vpxor %ymm1, %ymm1, %ymm1
    vpxor %ymm2, %ymm2, %ymm2
    vpxor %ymm3, %ymm3, %ymm3
    vpxor %ymm4, %ymm4, %ymm4
    vpxor %ymm5, %ymm5, %ymm5
    vpxor %ymm6, %ymm6, %ymm6
    vpxor %ymm7, %ymm7, %ymm7
    vpxor %ymm8, %ymm8, %ymm8
    vpxor %ymm9, %ymm9, %ymm9
    vpxor %ymm10, %ymm10, %ymm10
    vpxor %ymm11, %ymm11, %ymm11
    vpxor %ymm12, %ymm12, %ymm12
    vpxor %ymm13, %ymm13, %ymm13
    vpxor %ymm14, %ymm14, %ymm14
    vpxor %ymm15, %ymm15, %ymm15
#if defined(_WIN64)
    vmovdqu 16(%rsp), %xmm6
    movq $0, 16(%rsp)
    movq $0, 24(%rsp)
    vmovdqu 32(%rsp), %xmm7
    movq $0, 32(%rsp)
    movq $0, 40(%rsp)
    vmovdqu 48(%rsp), %xmm8
    movq $0, 48(%rsp)
    movq $0, 56(%rsp)
    vmovdqu 64(%rsp), %xmm9
    movq $0, 64(%rsp)
    movq $0, 72(%rsp)
    vmovdqu 80(%rsp), %xmm10
    movq $0, 80(%rsp)
    movq $0, 88(%rsp)
    vmovdqu 96(%rsp), %xmm11
    movq $0, 96(%rsp)
    movq $0, 104(%rsp)
    vmovdqu 112(%rsp), %xmm12
    movq $0, 112(%rsp)
    movq $0, 120(%rsp)
    vmovdqu 128(%rsp), %xmm13
    movq $0, 128(%rsp)
    movq $0, 136(%rsp)
    vmovdqu 144(%rsp), %xmm14
    movq $0, 144(%rsp)
    movq $0, 152(%rsp)
    vmovdqu 160(%rsp), %xmm15
    movq $0, 160(%rsp)
    movq $0, 168(%rsp)
    movq 0(%rsp), %rdi
    movq $0, 0(%rsp)
    movq 8(%rsp), %rsi
    movq $0, 8(%rsp)
    addq $184, %rsp
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
#else
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %rdi, %rdi
    xorq %rsi, %rsi
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
#endif
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_rs_decode_ct_gfni_avx2)

OHQC_FUNC_START(ohqc_gf256_syn64_gfni_avx2)
#if !defined(_WIN64)
    movq %rdi, %r8
    movq %rsi, %r9
    movq %rdx, %r10
    movq %rcx, %r11
#else
    movq %r9, %r11
    movq %r8, %r10
    movq %rdx, %r9
    movq %rcx, %r8
#endif
    leaq .Lrs_gfni_consts(%rip), %rcx
    vmovdqa 0(%rcx), %ymm2
    vmovdqa 32(%rcx), %ymm3
    vpxor %ymm0, %ymm0, %ymm0
    vpxor %ymm1, %ymm1, %ymm1
    testq %r10, %r10
    jz .Lsyn64_gfni2_mask
.Lsyn64_gfni2_loop:
    decq %r10
    movzbl (%r9, %r10), %eax
    vmovd %eax, %xmm4
    vpbroadcastb %xmm4, %ymm4
    vgf2p8mulb %ymm2, %ymm0, %ymm0
    vgf2p8mulb %ymm3, %ymm1, %ymm1
    vpxor %ymm4, %ymm0, %ymm0
    vpxor %ymm4, %ymm1, %ymm1
    testq %r10, %r10
    jnz .Lsyn64_gfni2_loop
.Lsyn64_gfni2_mask:
    vmovd %r11d, %xmm4
    vpbroadcastb %xmm4, %ymm4
    vmovdqa 64(%rcx), %ymm5
    vpcmpgtb %ymm5, %ymm4, %ymm5
    vpand %ymm5, %ymm0, %ymm0
    vmovdqa 96(%rcx), %ymm5
    vpcmpgtb %ymm5, %ymm4, %ymm5
    vpand %ymm5, %ymm1, %ymm1
    vmovdqu %ymm0, 0(%r8)
    vmovdqu %ymm1, 32(%r8)
    vpxor %ymm0, %ymm0, %ymm0
    vpxor %ymm1, %ymm1, %ymm1
    vpxor %ymm2, %ymm2, %ymm2
    vpxor %ymm3, %ymm3, %ymm3
    vpxor %ymm4, %ymm4, %ymm4
    vpxor %ymm5, %ymm5, %ymm5
#if !defined(_WIN64)
    xorq %rdi, %rdi
    xorq %rsi, %rsi
#endif
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_gf256_syn64_gfni_avx2)

OHQC_FUNC_START(ohqc_gmd_rs_trial_ct_gfni_avx2)
#if defined(_WIN64)
    subq $184, %rsp
    movq %rdi, 0(%rsp)
    movq %rsi, 8(%rsp)
    vmovdqu %xmm6, 16(%rsp)
    vmovdqu %xmm7, 32(%rsp)
    vmovdqu %xmm8, 48(%rsp)
    vmovdqu %xmm9, 64(%rsp)
    vmovdqu %xmm10, 80(%rsp)
    vmovdqu %xmm11, 96(%rsp)
    vmovdqu %xmm12, 112(%rsp)
    vmovdqu %xmm13, 128(%rsp)
    vmovdqu %xmm14, 144(%rsp)
    vmovdqu %xmm15, 160(%rsp)
    vmovq %rdx, %xmm15
    vmovq %rcx, %xmm14
    vpunpcklqdq %xmm14, %xmm15, %xmm15
    movq 224(%rsp), %rax
    vmovq %rax, %xmm14
    movq 232(%rsp), %rcx
    vmovq %rcx, %xmm13
    vpunpcklqdq %xmm13, %xmm14, %xmm14
    vinserti128 $1, %xmm14, %ymm15, %ymm15
    movq %r8, %r10
    movq %r9, %r8
#else
    vmovq %rsi, %xmm15
    vmovq %rdi, %xmm14
    vpunpcklqdq %xmm14, %xmm15, %xmm15
    vmovq %r8, %xmm14
    vmovq %r9, %xmm13
    vpunpcklqdq %xmm13, %xmm14, %xmm14
    vinserti128 $1, %xmm14, %ymm15, %ymm15
    movq %rdx, %r10
    movq %rcx, %r8
    movq %r9, %rcx
#endif
    leaq .Lrs_gfni_consts(%rip), %r11
    vmovdqa 64(%r11), %ymm12
    vmovdqa 96(%r11), %ymm13

    movq %rcx, %rdx
    andq $0xFF, %rdx
    shrq $8, %rcx
    andq $0xFF, %rcx
    leaq (%rcx, %rcx), %r11

    vpxor %ymm0, %ymm0, %ymm0
    vpxor %ymm1, %ymm1, %ymm1
    vmovdqu 0(%r10), %ymm6
    vmovdqu 32(%r10), %ymm7
    vmovdqu 64(%r10), %ymm8
    vmovdqu 96(%r10), %ymm9
    leaq 1(%rdx), %rax
.Lgmd2_xi_loop:
    vpbroadcastb %xmm8, %ymm10
    vgf2p8mulb %ymm6, %ymm10, %ymm11
    vpxor %ymm11, %ymm0, %ymm0
    vgf2p8mulb %ymm7, %ymm10, %ymm11
    vpxor %ymm11, %ymm1, %ymm1
    vperm2i128 $0x21, %ymm7, %ymm6, %ymm10
    vpalignr $15, %ymm10, %ymm7, %ymm7
    vperm2i128 $0x08, %ymm6, %ymm6, %ymm10
    vpalignr $15, %ymm10, %ymm6, %ymm6
    vperm2i128 $0x21, %ymm9, %ymm8, %ymm10
    vpalignr $1, %ymm8, %ymm10, %ymm8
    vperm2i128 $0x81, %ymm9, %ymm9, %ymm10
    vpalignr $1, %ymm9, %ymm10, %ymm9
    decq %rax
    jnz .Lgmd2_xi_loop

    vmovd %r11d, %xmm9
    vpbroadcastb %xmm9, %ymm9
    vpcmpgtb %ymm12, %ymm9, %ymm10
    vpcmpgtb %ymm13, %ymm9, %ymm11
    vpand %ymm10, %ymm0, %ymm0
    vpand %ymm11, %ymm1, %ymm1

    vmovdqa %ymm0, %ymm8
    vmovdqa %ymm1, %ymm9
    movq %rdx, %rax
    testq %rax, %rax
    jz .Lgmd2_bm_init
.Lgmd2_xi_shift:
    vperm2i128 $0x21, %ymm9, %ymm8, %ymm10
    vpalignr $1, %ymm8, %ymm10, %ymm8
    vperm2i128 $0x81, %ymm9, %ymm9, %ymm10
    vpalignr $1, %ymm9, %ymm10, %ymm9
    decq %rax
    jnz .Lgmd2_xi_shift

.Lgmd2_bm_init:
    subq %rdx, %r11
    movl $1, %eax
    vmovq %rax, %xmm2
    vpxor %ymm3, %ymm3, %ymm3
    vmovq %rax, %xmm4
    vpxor %ymm5, %ymm5, %ymm5
    vpxor %ymm6, %ymm6, %ymm6
    vpxor %ymm7, %ymm7, %ymm7
    xorq %rdi, %rdi
    movq $1, %rsi
    xorq %r9, %r9
    testq %r11, %r11
    jz .Lgmd2_after_bm

.Lgmd2_bm_loop:
    vperm2i128 $0x21, %ymm7, %ymm6, %ymm10
    vpalignr $15, %ymm10, %ymm7, %ymm7
    vperm2i128 $0x08, %ymm6, %ymm6, %ymm10
    vpalignr $15, %ymm10, %ymm6, %ymm6
    vpextrb $0, %xmm8, %eax
    vmovd %eax, %xmm10
    vpor %ymm10, %ymm6, %ymm6
    vperm2i128 $0x21, %ymm9, %ymm8, %ymm10
    vpalignr $1, %ymm8, %ymm10, %ymm8
    vperm2i128 $0x81, %ymm9, %ymm9, %ymm10
    vpalignr $1, %ymm9, %ymm10, %ymm9

    vmovd %edi, %xmm10
    vpbroadcastb %xmm10, %ymm10
    vpcmpgtb %ymm10, %ymm12, %ymm11
    vpandn %ymm2, %ymm11, %ymm11
    vgf2p8mulb %ymm6, %ymm11, %ymm11
    vpcmpgtb %ymm10, %ymm13, %ymm10
    vpandn %ymm3, %ymm10, %ymm10
    vgf2p8mulb %ymm7, %ymm10, %ymm10
    vpxor %ymm10, %ymm11, %ymm10
    vextracti128 $1, %ymm10, %xmm11
    vpxor %xmm11, %xmm10, %xmm10
    vpsrldq $8, %xmm10, %xmm11
    vpxor %xmm11, %xmm10, %xmm10
    vmovq %xmm10, %rax
    movq %rax, %rdx
    shrq $32, %rdx
    xorl %edx, %eax
    movl %eax, %edx
    shrl $16, %edx
    xorl %edx, %eax
    movl %eax, %edx
    shrl $8, %edx
    xorl %edx, %eax
    movzbl %al, %eax

    movabsq $0x0102040810204080, %rcx
    vmovq %rcx, %xmm14
    vmovq %rsi, %xmm10
    vgf2p8affineinvqb $0x00, %xmm14, %xmm10, %xmm10
    vmovd %eax, %xmm11
    vgf2p8mulb %xmm10, %xmm11, %xmm11
    vpbroadcastb %xmm11, %ymm10

    vperm2i128 $0x21, %ymm5, %ymm4, %ymm11
    vpalignr $15, %ymm11, %ymm5, %ymm5
    vperm2i128 $0x08, %ymm4, %ymm4, %ymm11
    vpalignr $15, %ymm11, %ymm4, %ymm4

    xorl %edx, %edx
    testq %rax, %rax
    setne %dl
    leaq (%rdi, %rdi), %rcx
    cmpq %r9, %rcx
    setbe %cl
    movzbl %cl, %ecx
    andq %rcx, %rdx
    negq %rdx
    vmovq %rdx, %xmm14
    vpbroadcastq %xmm14, %ymm14

    vgf2p8mulb %ymm4, %ymm10, %ymm11
    vpxor %ymm2, %ymm4, %ymm4
    vpandn %ymm4, %ymm14, %ymm4
    vpxor %ymm2, %ymm4, %ymm4
    vpxor %ymm11, %ymm2, %ymm2

    vgf2p8mulb %ymm5, %ymm10, %ymm11
    vpxor %ymm3, %ymm5, %ymm5
    vpandn %ymm5, %ymm14, %ymm5
    vpxor %ymm3, %ymm5, %ymm5
    vpxor %ymm11, %ymm3, %ymm3

    leaq 1(%r9), %rcx
    subq %rdi, %rcx
    testq %rdx, %rdx
    cmovneq %rcx, %rdi
    cmovneq %rax, %rsi

    incq %r9
    cmpq %r11, %r9
    jb .Lgmd2_bm_loop

.Lgmd2_after_bm:
    vmovd %r11d, %xmm9
    vpbroadcastb %xmm9, %ymm9
    vpcmpgtb %ymm9, %ymm12, %ymm10
    vpandn %ymm2, %ymm10, %ymm2
    vpcmpgtb %ymm9, %ymm13, %ymm10
    vpandn %ymm3, %ymm10, %ymm3

    vextracti128 $1, %ymm15, %xmm10
    vpextrq $1, %xmm10, %rcx
    movq %rcx, %rdx
    andq $0xFF, %rdx
    shrq $8, %rcx
    andq $0xFF, %rcx
    leaq (%rcx, %rcx), %rsi

    vpxor %ymm4, %ymm4, %ymm4
    vpxor %ymm5, %ymm5, %ymm5
    vmovdqa %ymm2, %ymm6
    vmovdqa %ymm3, %ymm7
    vmovdqu 64(%r10), %ymm8
    vmovdqu 96(%r10), %ymm9
    leaq 1(%rdx), %rcx
.Lgmd2_psi_loop:
    vpbroadcastb %xmm8, %ymm10
    vgf2p8mulb %ymm6, %ymm10, %ymm11
    vpxor %ymm11, %ymm4, %ymm4
    vgf2p8mulb %ymm7, %ymm10, %ymm11
    vpxor %ymm11, %ymm5, %ymm5
    vperm2i128 $0x21, %ymm7, %ymm6, %ymm10
    vpalignr $15, %ymm10, %ymm7, %ymm7
    vperm2i128 $0x08, %ymm6, %ymm6, %ymm10
    vpalignr $15, %ymm10, %ymm6, %ymm6
    vperm2i128 $0x21, %ymm9, %ymm8, %ymm10
    vpalignr $1, %ymm8, %ymm10, %ymm8
    vperm2i128 $0x81, %ymm9, %ymm9, %ymm10
    vpalignr $1, %ymm9, %ymm10, %ymm9
    decq %rcx
    jnz .Lgmd2_psi_loop

    vmovd %esi, %xmm9
    vpbroadcastb %xmm9, %ymm9
    vpcmpgtb %ymm9, %ymm12, %ymm10
    vpandn %ymm4, %ymm10, %ymm2
    vpcmpgtb %ymm9, %ymm13, %ymm10
    vpandn %ymm5, %ymm10, %ymm3

    vpxor %ymm4, %ymm4, %ymm4
    vpxor %ymm5, %ymm5, %ymm5
    vmovdqu 0(%r10), %ymm6
    vmovdqu 32(%r10), %ymm7
    vmovdqa %ymm2, %ymm8
    vmovdqa %ymm3, %ymm9
    movq %rsi, %rcx
.Lgmd2_omega_loop:
    vpbroadcastb %xmm8, %ymm10
    vgf2p8mulb %ymm6, %ymm10, %ymm11
    vpxor %ymm11, %ymm4, %ymm4
    vgf2p8mulb %ymm7, %ymm10, %ymm11
    vpxor %ymm11, %ymm5, %ymm5
    vperm2i128 $0x21, %ymm7, %ymm6, %ymm10
    vpalignr $15, %ymm10, %ymm7, %ymm7
    vperm2i128 $0x08, %ymm6, %ymm6, %ymm10
    vpalignr $15, %ymm10, %ymm6, %ymm6
    vperm2i128 $0x21, %ymm9, %ymm8, %ymm10
    vpalignr $1, %ymm8, %ymm10, %ymm8
    vperm2i128 $0x81, %ymm9, %ymm9, %ymm10
    vpalignr $1, %ymm9, %ymm10, %ymm9
    decq %rcx
    jnz .Lgmd2_omega_loop

    vmovd %esi, %xmm9
    vpbroadcastb %xmm9, %ymm9
    vpcmpgtb %ymm12, %ymm9, %ymm10
    vpand %ymm10, %ymm4, %ymm4
    vpcmpgtb %ymm13, %ymm9, %ymm10
    vpand %ymm10, %ymm5, %ymm5

    leaq (%rdx, %rdi), %rax
    vmovd %eax, %xmm9
    vpbroadcastb %xmm9, %ymm9
    vpcmpgtb %ymm12, %ymm9, %ymm10
    vpand %ymm10, %ymm4, %ymm4
    vpcmpgtb %ymm13, %ymm9, %ymm10
    vpand %ymm10, %ymm5, %ymm5

    leaq .Lrs_gfni_consts(%rip), %rax
    vmovdqa 128(%rax), %ymm10
    vperm2i128 $0x01, %ymm2, %ymm2, %ymm6
    vpshufb %ymm10, %ymm6, %ymm6
    vperm2i128 $0x01, %ymm3, %ymm3, %ymm2
    vpshufb %ymm10, %ymm2, %ymm2
    vmovdqa %ymm6, %ymm3

    vperm2i128 $0x01, %ymm4, %ymm4, %ymm6
    vpshufb %ymm10, %ymm6, %ymm6
    vperm2i128 $0x01, %ymm5, %ymm5, %ymm4
    vpshufb %ymm10, %ymm4, %ymm4
    vmovdqa %ymm6, %ymm5

    vpxor %ymm0, %ymm0, %ymm0
    vpxor %ymm1, %ymm1, %ymm1
    vpxor %ymm13, %ymm13, %ymm13
    movabsq $0x0102040810204080, %rax
    vmovq %rax, %xmm14
    vpbroadcastq %xmm14, %ymm14

    xorq %rsi, %rsi
    xorq %r9, %r9
    xorq %r11, %r11

.Lgmd2_chien_chunk_loop:
    leaq .Lrs_gfni_consts(%rip), %rax
    addq %r11, %rax
    vmovdqa 192(%rax), %ymm6
    vpxor %ymm8, %ymm8, %ymm8
    vpxor %ymm9, %ymm9, %ymm9
    vmovdqa %ymm2, %ymm10
    vmovdqa %ymm4, %ymm11
    movq $32, %rcx
.Lgmd2_chien_eval_hi:
    vpbroadcastb %xmm10, %ymm7
    vgf2p8mulb %ymm6, %ymm8, %ymm8
    vpxor %ymm7, %ymm8, %ymm8
    vpbroadcastb %xmm11, %ymm7
    vgf2p8mulb %ymm6, %ymm9, %ymm9
    vpxor %ymm7, %ymm9, %ymm9
    vperm2i128 $0x81, %ymm10, %ymm10, %ymm7
    vpalignr $1, %ymm10, %ymm7, %ymm10
    vperm2i128 $0x81, %ymm11, %ymm11, %ymm7
    vpalignr $1, %ymm11, %ymm7, %ymm11
    decq %rcx
    jnz .Lgmd2_chien_eval_hi

    vmovdqa %ymm3, %ymm10
    vmovdqa %ymm5, %ymm11
    movq $32, %rcx
.Lgmd2_chien_eval_lo:
    vpbroadcastb %xmm10, %ymm7
    vgf2p8mulb %ymm6, %ymm8, %ymm8
    vpxor %ymm7, %ymm8, %ymm8
    vpbroadcastb %xmm11, %ymm7
    vgf2p8mulb %ymm6, %ymm9, %ymm9
    vpxor %ymm7, %ymm9, %ymm9
    vperm2i128 $0x81, %ymm10, %ymm10, %ymm7
    vpalignr $1, %ymm10, %ymm7, %ymm10
    vperm2i128 $0x81, %ymm11, %ymm11, %ymm7
    vpalignr $1, %ymm11, %ymm7, %ymm11
    decq %rcx
    jnz .Lgmd2_chien_eval_lo

    vgf2p8mulb %ymm6, %ymm6, %ymm7
    vpxor %ymm6, %ymm6, %ymm6
    vmovdqa %ymm2, %ymm10
    movq $16, %rcx
.Lgmd2_chien_den_hi:
    vpbroadcastb %xmm10, %ymm11
    vgf2p8mulb %ymm7, %ymm6, %ymm6
    vpxor %ymm11, %ymm6, %ymm6
    vperm2i128 $0x81, %ymm10, %ymm10, %ymm11
    vpalignr $2, %ymm10, %ymm11, %ymm10
    decq %rcx
    jnz .Lgmd2_chien_den_hi

    vmovdqa %ymm3, %ymm10
    movq $16, %rcx
.Lgmd2_chien_den_lo:
    vpbroadcastb %xmm10, %ymm11
    vgf2p8mulb %ymm7, %ymm6, %ymm6
    vpxor %ymm11, %ymm6, %ymm6
    vperm2i128 $0x81, %ymm10, %ymm10, %ymm11
    vpalignr $2, %ymm10, %ymm11, %ymm10
    decq %rcx
    jnz .Lgmd2_chien_den_lo

    movq %r8, %rax
    subq %r11, %rax
    cmpq $32, %rax
    jbe .Lgmd2_rem_ok
    movq $32, %rax
.Lgmd2_rem_ok:
    vmovd %eax, %xmm10
    vpbroadcastb %xmm10, %ymm10
    vpcmpgtb %ymm12, %ymm10, %ymm10

    vgf2p8affineinvqb $0x00, %ymm14, %ymm6, %ymm7
    vgf2p8mulb %ymm7, %ymm9, %ymm7
    vpxor %ymm11, %ymm11, %ymm11
    vpcmpeqb %ymm11, %ymm8, %ymm8
    vpand %ymm10, %ymm8, %ymm8
    vpcmpeqb %ymm11, %ymm6, %ymm6

    vpmovmskb %ymm8, %eax
    vpmovmskb %ymm6, %ecx
    andl %eax, %ecx
    xorl %edx, %edx
    testl %ecx, %ecx
    setne %dl
    orq %rdx, %r9

    movl %eax, %edx
    shrl $1, %edx
    andl $0x55555555, %edx
    subl %edx, %eax
    movl %eax, %edx
    andl $0x33333333, %eax
    shrl $2, %edx
    andl $0x33333333, %edx
    addl %edx, %eax
    movl %eax, %edx
    shrl $4, %edx
    addl %edx, %eax
    andl $0x0F0F0F0F, %eax
    movl $0x01010101, %edx
    imulq %rdx, %rax
    shrq $24, %rax
    movzbl %al, %eax
    addq %rax, %rsi

    vpandn %ymm8, %ymm6, %ymm8
    vpand %ymm8, %ymm7, %ymm7

    vmovq %xmm15, %rax
    addq %r11, %rax
    movq %r8, %rcx
    subq %r11, %rcx
    cmpq $32, %rcx
    jb .Lgmd2_load_tail
    vmovdqu 0(%rax), %ymm11
    jmp .Lgmd2_load_done
.Lgmd2_load_tail:
    cmpq $16, %rcx
    jb .Lgmd2_load_lt16
    vmovdqu 0(%rax), %xmm11
    je .Lgmd2_load_done
    vpxor %xmm10, %xmm10, %xmm10
.Lgmd2_load_hi_loop:
    decq %rcx
    vpslldq $1, %xmm10, %xmm10
    movzbl (%rax, %rcx), %edx
    vmovd %edx, %xmm6
    vpor %xmm6, %xmm10, %xmm10
    cmpq $16, %rcx
    ja .Lgmd2_load_hi_loop
    vinserti128 $1, %xmm10, %ymm11, %ymm11
    jmp .Lgmd2_load_done
.Lgmd2_load_lt16:
    vpxor %ymm11, %ymm11, %ymm11
.Lgmd2_load_lo_loop:
    decq %rcx
    vpslldq $1, %xmm11, %xmm11
    movzbl (%rax, %rcx), %edx
    vmovd %edx, %xmm6
    vpor %xmm6, %xmm11, %xmm11
    testq %rcx, %rcx
    jnz .Lgmd2_load_lo_loop
.Lgmd2_load_done:
    vpxor %ymm7, %ymm11, %ymm11
    cmpq $0, %r11
    je .Lgmd2_store_c0
    cmpq $32, %r11
    je .Lgmd2_store_c1
    vmovdqa %ymm11, %ymm13
    jmp .Lgmd2_next_chunk
.Lgmd2_store_c0:
    vmovdqa %ymm11, %ymm0
    jmp .Lgmd2_next_chunk
.Lgmd2_store_c1:
    vmovdqa %ymm11, %ymm1
.Lgmd2_next_chunk:
    addq $32, %r11
    cmpq %r8, %r11
    jb .Lgmd2_chien_chunk_loop

    vmovdqa %ymm13, %ymm2
    leaq .Lrs_gfni_consts(%rip), %rax
    vmovdqa 0(%rax), %ymm6
    vmovdqa 32(%rax), %ymm7
    vmovdqa 96(%rax), %ymm10
    vmovdqa 128(%rax), %ymm13
    vpxor %ymm4, %ymm4, %ymm4
    vpxor %ymm5, %ymm5, %ymm5

    cmpq $64, %r8
    jbe .Lgmd2_resyn_c1
    vperm2i128 $0x01, %ymm2, %ymm2, %ymm8
    vpshufb %ymm13, %ymm8, %ymm8
    movq $32, %rcx
.Lgmd2_resyn_loop2:
    vpbroadcastb %xmm8, %ymm9
    vgf2p8mulb %ymm6, %ymm4, %ymm4
    vgf2p8mulb %ymm7, %ymm5, %ymm5
    vpxor %ymm9, %ymm4, %ymm4
    vpxor %ymm9, %ymm5, %ymm5
    vperm2i128 $0x81, %ymm8, %ymm8, %ymm9
    vpalignr $1, %ymm8, %ymm9, %ymm8
    decq %rcx
    jnz .Lgmd2_resyn_loop2

.Lgmd2_resyn_c1:
    cmpq $32, %r8
    jbe .Lgmd2_resyn_c0
    vperm2i128 $0x01, %ymm1, %ymm1, %ymm8
    vpshufb %ymm13, %ymm8, %ymm8
    movq $32, %rcx
.Lgmd2_resyn_loop1:
    vpbroadcastb %xmm8, %ymm9
    vgf2p8mulb %ymm6, %ymm4, %ymm4
    vgf2p8mulb %ymm7, %ymm5, %ymm5
    vpxor %ymm9, %ymm4, %ymm4
    vpxor %ymm9, %ymm5, %ymm5
    vperm2i128 $0x81, %ymm8, %ymm8, %ymm9
    vpalignr $1, %ymm8, %ymm9, %ymm8
    decq %rcx
    jnz .Lgmd2_resyn_loop1

.Lgmd2_resyn_c0:
    vperm2i128 $0x01, %ymm0, %ymm0, %ymm8
    vpshufb %ymm13, %ymm8, %ymm8
    movq $32, %rcx
.Lgmd2_resyn_loop0:
    vpbroadcastb %xmm8, %ymm9
    vgf2p8mulb %ymm6, %ymm4, %ymm4
    vgf2p8mulb %ymm7, %ymm5, %ymm5
    vpxor %ymm9, %ymm4, %ymm4
    vpxor %ymm9, %ymm5, %ymm5
    vperm2i128 $0x81, %ymm8, %ymm8, %ymm9
    vpalignr $1, %ymm8, %ymm9, %ymm8
    decq %rcx
    jnz .Lgmd2_resyn_loop0

    vextracti128 $1, %ymm15, %xmm8
    vpextrq $1, %xmm8, %rcx
    movq %rcx, %r10
    andq $0xFF, %r10
    shrq $8, %rcx
    andq $0xFF, %rcx
    leaq (%rcx, %rcx), %rax

    vmovd %eax, %xmm9
    vpbroadcastb %xmm9, %ymm9
    vpcmpgtb %ymm12, %ymm9, %ymm11
    vpand %ymm11, %ymm4, %ymm4
    vpcmpgtb %ymm10, %ymm9, %ymm11
    vpand %ymm11, %ymm5, %ymm5
    vpor %ymm5, %ymm4, %ymm4
    xorl %edx, %edx
    vptest %ymm4, %ymm4
    sete %dl

    vmovq %xmm8, %r11
    movq %r8, %rcx
    subq %r11, %rcx
.Lgmd2_shift_msg:
    testq %rcx, %rcx
    jbe .Lgmd2_store_init
    vperm2i128 $0x21, %ymm1, %ymm0, %ymm9
    vpalignr $1, %ymm0, %ymm9, %ymm0
    vperm2i128 $0x21, %ymm2, %ymm1, %ymm9
    vpalignr $1, %ymm1, %ymm9, %ymm1
    vperm2i128 $0x81, %ymm2, %ymm2, %ymm9
    vpalignr $1, %ymm2, %ymm9, %ymm2
    decq %rcx
    jmp .Lgmd2_shift_msg

.Lgmd2_store_init:
    vpsrldq $8, %xmm15, %xmm10
    vmovq %xmm10, %r8
    xorq %rcx, %rcx
.Lgmd2_store_loop:
    vpextrb $0, %xmm0, %ecx
    movb %cl, (%r8)
    incq %r8
    vperm2i128 $0x21, %ymm1, %ymm0, %ymm9
    vpalignr $1, %ymm0, %ymm9, %ymm0
    vperm2i128 $0x21, %ymm2, %ymm1, %ymm9
    vpalignr $1, %ymm1, %ymm9, %ymm1
    vperm2i128 $0x81, %ymm2, %ymm2, %ymm9
    vpalignr $1, %ymm2, %ymm9, %ymm2
    decq %r11
    jnz .Lgmd2_store_loop

    movq %rax, %r11
    subq %r10, %r11
    addq %rdi, %r10
    leaq (%rdi, %rdi), %rcx
    xorl %eax, %eax
    cmpq %r11, %rcx
    setbe %al
    xorl %ecx, %ecx
    cmpq %r10, %rsi
    sete %cl
    andl %ecx, %eax
    movl $1, %ecx
    subl %r9d, %ecx
    andl %ecx, %eax
    andl %edx, %eax

    vpxor %ymm0, %ymm0, %ymm0
    vpxor %ymm1, %ymm1, %ymm1
    vpxor %ymm2, %ymm2, %ymm2
    vpxor %ymm3, %ymm3, %ymm3
    vpxor %ymm4, %ymm4, %ymm4
    vpxor %ymm5, %ymm5, %ymm5
    vpxor %ymm6, %ymm6, %ymm6
    vpxor %ymm7, %ymm7, %ymm7
    vpxor %ymm8, %ymm8, %ymm8
    vpxor %ymm9, %ymm9, %ymm9
    vpxor %ymm10, %ymm10, %ymm10
    vpxor %ymm11, %ymm11, %ymm11
    vpxor %ymm12, %ymm12, %ymm12
    vpxor %ymm13, %ymm13, %ymm13
    vpxor %ymm14, %ymm14, %ymm14
    vpxor %ymm15, %ymm15, %ymm15
#if defined(_WIN64)
    vmovdqu 16(%rsp), %xmm6
    movq $0, 16(%rsp)
    movq $0, 24(%rsp)
    vmovdqu 32(%rsp), %xmm7
    movq $0, 32(%rsp)
    movq $0, 40(%rsp)
    vmovdqu 48(%rsp), %xmm8
    movq $0, 48(%rsp)
    movq $0, 56(%rsp)
    vmovdqu 64(%rsp), %xmm9
    movq $0, 64(%rsp)
    movq $0, 72(%rsp)
    vmovdqu 80(%rsp), %xmm10
    movq $0, 80(%rsp)
    movq $0, 88(%rsp)
    vmovdqu 96(%rsp), %xmm11
    movq $0, 96(%rsp)
    movq $0, 104(%rsp)
    vmovdqu 112(%rsp), %xmm12
    movq $0, 112(%rsp)
    movq $0, 120(%rsp)
    vmovdqu 128(%rsp), %xmm13
    movq $0, 128(%rsp)
    movq $0, 136(%rsp)
    vmovdqu 144(%rsp), %xmm14
    movq $0, 144(%rsp)
    movq $0, 152(%rsp)
    vmovdqu 160(%rsp), %xmm15
    movq $0, 160(%rsp)
    movq $0, 168(%rsp)
    movq 0(%rsp), %rdi
    movq $0, 0(%rsp)
    movq 8(%rsp), %rsi
    movq $0, 8(%rsp)
    addq $184, %rsp
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
#else
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %rdi, %rdi
    xorq %rsi, %rsi
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
#endif
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_gmd_rs_trial_ct_gfni_avx2)

OHQC_FUNC_START(ohqc_rm17_xor_popcnt_avx512)
#if !defined(_WIN64)
    movq %rdi, %r8
    movq %rsi, %r9
    movq %rdx, %r10
    movq %rcx, %r11
#else
    movq %r9, %r11
    movq %r8, %r10
    movq %rdx, %r9
    movq %rcx, %r8
#endif
    vpxord %zmm0, %zmm0, %zmm0
    vpxord %zmm5, %zmm5, %zmm5
    vpxord %zmm21, %zmm21, %zmm21
    leaq .Lrm17_consts(%rip), %rcx
    vbroadcasti32x4 0(%rcx), %zmm16
    vbroadcasti32x4 32(%rcx), %zmm17
    vbroadcasti32x4 48(%rcx), %zmm18
    vbroadcasti32x4 64(%rcx), %zmm19
    vbroadcasti32x4 80(%rcx), %zmm20
    testq %r10, %r10
    jz .Lrm17_512_reduce
    testq %r11, %r11
    jz .Lrm17_512_reduce
.Lrm17_512_sym_loop:
    movzbl 0(%r8), %eax
    incq %r8
    vpbroadcastb %eax, %xmm2
    vpandq %xmm16, %xmm2, %xmm3
    vpshufb %xmm3, %xmm18, %xmm4
    vpsrlw $3, %xmm2, %xmm3
    vpandq %xmm17, %xmm3, %xmm3
    vpshufb %xmm3, %xmm19, %xmm3
    vpxor %xmm3, %xmm4, %xmm4
    vpcmpgtb %xmm2, %xmm5, %xmm2
    vpxor %xmm4, %xmm2, %xmm2
    vinserti32x4 $1, %xmm2, %ymm2, %ymm2
    vshufi64x2 $0x44, %zmm2, %zmm2, %zmm2
    movq %r11, %rdx
.Lrm17_512_rep4:
    cmpq $4, %rdx
    jb .Lrm17_512_rep1
    vpxorq 0(%r9), %zmm2, %zmm3
    addq $64, %r9
    subq $4, %rdx
    vpandq %zmm16, %zmm3, %zmm4
    vpsrlw $4, %zmm3, %zmm3
    vpandq %zmm16, %zmm3, %zmm3
    vpshufb %zmm4, %zmm20, %zmm4
    vpshufb %zmm3, %zmm20, %zmm3
    vpaddb %zmm3, %zmm4, %zmm4
    vpsadbw %zmm21, %zmm4, %zmm4
    vpaddq %zmm4, %zmm0, %zmm0
    jmp .Lrm17_512_rep4
.Lrm17_512_rep1:
    testq %rdx, %rdx
    jz .Lrm17_512_next_sym
    vmovdqu 0(%r9), %xmm3
    addq $16, %r9
    decq %rdx
    vpxor %xmm2, %xmm3, %xmm3
    vpandq %xmm16, %xmm3, %xmm4
    vpsrlw $4, %xmm3, %xmm3
    vpandq %xmm16, %xmm3, %xmm3
    vpshufb %xmm4, %xmm20, %xmm4
    vpshufb %xmm3, %xmm20, %xmm3
    vpaddb %xmm3, %xmm4, %xmm4
    vpsadbw %xmm21, %xmm4, %xmm4
    vpaddq %zmm4, %zmm0, %zmm0
    jmp .Lrm17_512_rep1
.Lrm17_512_next_sym:
    decq %r10
    jnz .Lrm17_512_sym_loop
.Lrm17_512_reduce:
    vextracti64x4 $1, %zmm0, %ymm1
    vpaddq %ymm1, %ymm0, %ymm0
    vextracti128 $1, %ymm0, %xmm1
    vpaddq %xmm1, %xmm0, %xmm0
    vpsrldq $8, %xmm0, %xmm1
    vpaddq %xmm1, %xmm0, %xmm0
    vmovd %xmm0, %eax
    vpxord %zmm0, %zmm0, %zmm0
    vpxord %zmm1, %zmm1, %zmm1
    vpxord %zmm2, %zmm2, %zmm2
    vpxord %zmm3, %zmm3, %zmm3
    vpxord %zmm4, %zmm4, %zmm4
    vpxord %zmm5, %zmm5, %zmm5
    vpxord %zmm16, %zmm16, %zmm16
    vpxord %zmm17, %zmm17, %zmm17
    vpxord %zmm18, %zmm18, %zmm18
    vpxord %zmm19, %zmm19, %zmm19
    vpxord %zmm20, %zmm20, %zmm20
    vpxord %zmm21, %zmm21, %zmm21
#if !defined(_WIN64)
    xorq %rdi, %rdi
    xorq %rsi, %rsi
#endif
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_rm17_xor_popcnt_avx512)

OHQC_FUNC_START(ohqc_rm17_xor_popcnt_avx2)
#if !defined(_WIN64)
    movq %rdi, %r8
    movq %rsi, %r9
    movq %rdx, %r10
    movq %rcx, %r11
#else
    movq %r9, %r11
    movq %r8, %r10
    movq %rdx, %r9
    movq %rcx, %r8
#endif
    vpxor %ymm0, %ymm0, %ymm0
    vpxor %ymm1, %ymm1, %ymm1
    leaq .Lrm17_consts(%rip), %rcx
    vbroadcasti128 80(%rcx), %ymm5
    testq %r10, %r10
    jz .Lrm17_256_reduce
    testq %r11, %r11
    jz .Lrm17_256_reduce
.Lrm17_256_sym_loop:
    movzbl 0(%r8), %eax
    incq %r8
    vmovd %eax, %xmm2
    vpbroadcastb %xmm2, %xmm2
    vpand 0(%rcx), %xmm2, %xmm3
    vmovdqa 48(%rcx), %xmm4
    vpshufb %xmm3, %xmm4, %xmm4
    vpsrlw $3, %xmm2, %xmm3
    vpand 32(%rcx), %xmm3, %xmm3
    vmovdqa 64(%rcx), %xmm2
    vpshufb %xmm3, %xmm2, %xmm3
    vpxor %xmm3, %xmm4, %xmm4
    vmovd %eax, %xmm2
    vpbroadcastb %xmm2, %xmm2
    vpcmpgtb %xmm2, %xmm1, %xmm2
    vpxor %xmm4, %xmm2, %xmm2
    vinserti128 $1, %xmm2, %ymm2, %ymm2
    movq %r11, %rdx
.Lrm17_256_rep2:
    cmpq $2, %rdx
    jb .Lrm17_256_rep1
    vpxor 0(%r9), %ymm2, %ymm3
    addq $32, %r9
    subq $2, %rdx
    vpand 0(%rcx), %ymm3, %ymm4
    vpsrlw $4, %ymm3, %ymm3
    vpand 0(%rcx), %ymm3, %ymm3
    vpshufb %ymm4, %ymm5, %ymm4
    vpshufb %ymm3, %ymm5, %ymm3
    vpaddb %ymm3, %ymm4, %ymm4
    vpsadbw %ymm1, %ymm4, %ymm4
    vpaddq %ymm4, %ymm0, %ymm0
    jmp .Lrm17_256_rep2
.Lrm17_256_rep1:
    testq %rdx, %rdx
    jz .Lrm17_256_next_sym
    vpxor 0(%r9), %xmm2, %xmm3
    addq $16, %r9
    decq %rdx
    vpand 0(%rcx), %xmm3, %xmm4
    vpsrlw $4, %xmm3, %xmm3
    vpand 0(%rcx), %xmm3, %xmm3
    vpshufb %xmm4, %xmm5, %xmm4
    vpshufb %xmm3, %xmm5, %xmm3
    vpaddb %xmm3, %xmm4, %xmm4
    vpsadbw %xmm1, %xmm4, %xmm4
    vpaddq %ymm4, %ymm0, %ymm0
    jmp .Lrm17_256_rep1
.Lrm17_256_next_sym:
    decq %r10
    jnz .Lrm17_256_sym_loop
.Lrm17_256_reduce:
    vextracti128 $1, %ymm0, %xmm1
    vpaddq %xmm1, %xmm0, %xmm0
    vpsrldq $8, %xmm0, %xmm1
    vpaddq %xmm1, %xmm0, %xmm0
    vmovd %xmm0, %eax
    vpxor %ymm0, %ymm0, %ymm0
    vpxor %ymm1, %ymm1, %ymm1
    vpxor %ymm2, %ymm2, %ymm2
    vpxor %ymm3, %ymm3, %ymm3
    vpxor %ymm4, %ymm4, %ymm4
    vpxor %ymm5, %ymm5, %ymm5
#if !defined(_WIN64)
    xorq %rdi, %rdi
    xorq %rsi, %rsi
#endif
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_rm17_xor_popcnt_avx2)

OHQC_FUNC_START(ohqc_rm17_xor_popcnt_ssse3)
#if !defined(_WIN64)
    movq %rdi, %r8
    movq %rsi, %r9
    movq %rdx, %r10
    movq %rcx, %r11
#else
    movq %r9, %r11
    movq %r8, %r10
    movq %rdx, %r9
    movq %rcx, %r8
#endif
    pxor %xmm0, %xmm0
    pxor %xmm1, %xmm1
    pxor %xmm2, %xmm2
    pxor %xmm3, %xmm3
    pxor %xmm4, %xmm4
    leaq .Lrm17_consts(%rip), %rcx
    movdqa 80(%rcx), %xmm5
    testq %r10, %r10
    jz .Lrm17_128_reduce
    testq %r11, %r11
    jz .Lrm17_128_reduce
.Lrm17_128_sym_loop:
    pxor %xmm1, %xmm1
    movzbl 0(%r8), %eax
    incq %r8
    movd %eax, %xmm2
    pshufb %xmm1, %xmm2
    movdqa %xmm2, %xmm3
    pand 0(%rcx), %xmm3
    movdqa 48(%rcx), %xmm4
    pshufb %xmm3, %xmm4
    movdqa %xmm2, %xmm3
    psrlw $3, %xmm3
    pand 32(%rcx), %xmm3
    pcmpgtb %xmm2, %xmm1
    movdqa 64(%rcx), %xmm2
    pshufb %xmm3, %xmm2
    pxor %xmm2, %xmm4
    pxor %xmm1, %xmm4
    movq %r11, %rdx
.Lrm17_128_rep_loop:
    movdqu 0(%r9), %xmm2
    addq $16, %r9
    pxor %xmm4, %xmm2
    movdqa %xmm2, %xmm3
    pand 0(%rcx), %xmm3
    psrlw $4, %xmm2
    pand 0(%rcx), %xmm2
    movdqa %xmm5, %xmm1
    pshufb %xmm3, %xmm1
    movdqa %xmm5, %xmm3
    pshufb %xmm2, %xmm3
    paddb %xmm3, %xmm1
    pxor %xmm2, %xmm2
    psadbw %xmm2, %xmm1
    paddq %xmm1, %xmm0
    decq %rdx
    jnz .Lrm17_128_rep_loop
    decq %r10
    jnz .Lrm17_128_sym_loop
.Lrm17_128_reduce:
    movdqa %xmm0, %xmm1
    psrldq $8, %xmm1
    paddq %xmm1, %xmm0
    movd %xmm0, %eax
    pxor %xmm0, %xmm0
    pxor %xmm1, %xmm1
    pxor %xmm2, %xmm2
    pxor %xmm3, %xmm3
    pxor %xmm4, %xmm4
    pxor %xmm5, %xmm5
#if !defined(_WIN64)
    xorq %rdi, %rdi
    xorq %rsi, %rsi
#endif
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %r10, %r10
    xorq %r11, %r11
    ret
OHQC_FUNC_END(ohqc_rm17_xor_popcnt_ssse3)

OHQC_FUNC_START(ohqc_fht128_decode_avx512)
#if defined(_WIN64)
    subq $24, %rsp
    movq %rdi, 0(%rsp)
    movq %rsi, 8(%rsp)
    movq %rcx, %rdi
    movq %rdx, %rsi
    movq %r8, %rdx
    movq %r9, %rcx
    movq 64(%rsp), %r8
    movq 72(%rsp), %r9
#endif
    vmovdqa64 0(%r9), %zmm16
    vmovdqa64 64(%r9), %zmm17
    vmovdqa64 128(%r9), %zmm18
    vmovdqa64 192(%r9), %zmm19
    vmovdqa64 256(%r9), %zmm20
    vmovdqa64 320(%r9), %zmm21
    vmovdqa64 384(%r9), %zmm22
    vmovdqa64 448(%r9), %zmm23
    vmovdqa64 512(%r9), %zmm24
    movl $2, %eax
    vpbroadcastb %eax, %zmm25
    vpbroadcastb %r8d, %zmm26
    testq %rcx, %rcx
    jz .Lfht512_done
.Lfht512_sym_loop:
    movq 0(%rdx), %rax
    movq 8(%rdx), %r11
    andl $1, %r11d
    shll $7, %r11d
    orl $1, %r11d
    movl %eax, %r10d
    andl $6, %r10d
    orl %r10d, %r11d
    movl %eax, %r10d
    shrl $1, %r10d
    andl $8, %r10d
    orl %r10d, %r11d
    movl %eax, %r10d
    shrl $4, %r10d
    andl $16, %r10d
    orl %r10d, %r11d
    movl %eax, %r10d
    shrl $11, %r10d
    andl $32, %r10d
    orl %r10d, %r11d
    shrq $26, %rax
    andl $64, %eax
    orl %eax, %r11d
    movl 0(%rdx), %r10d
    andl $1, %r10d
    xorl %eax, %eax
    subl %r10d, %eax
    andl $0xFF, %eax
    xorl %eax, %r11d
    vmovd %r10d, %xmm4
    vpbroadcastw %xmm4, %ymm28
    vmovd %r11d, %xmm4
    vpbroadcastd %xmm4, %zmm29
    vmovdqa64 %zmm26, %zmm4
    vmovdqa64 %zmm26, %zmm5
    movq %r8, %r10
.Lfht512_mdup_loop:
    kmovq 0(%rdx), %k1
    kmovq 8(%rdx), %k2
    vpsubb %zmm25, %zmm4, %zmm4{%k1}
    vpsubb %zmm25, %zmm5, %zmm5{%k2}
    addq $16, %rdx
    decq %r10
    jnz .Lfht512_mdup_loop
    vpmovsxbw %ymm4, %zmm0
    vextracti64x4 $1, %zmm4, %ymm1
    vpmovsxbw %ymm1, %zmm1
    vpmovsxbw %ymm5, %zmm2
    vextracti64x4 $1, %zmm5, %ymm3
    vpmovsxbw %ymm3, %zmm3
    vpshufb %zmm16, %zmm0, %zmm4
    vpshufb %zmm17, %zmm0, %zmm5
    vpmullw %zmm18, %zmm5, %zmm5
    vpaddw %zmm5, %zmm4, %zmm0
    vpshufb %zmm19, %zmm0, %zmm4
    vpshufb %zmm20, %zmm0, %zmm5
    vpmullw %zmm21, %zmm5, %zmm5
    vpaddw %zmm5, %zmm4, %zmm0
    vpshufd $0x44, %zmm0, %zmm4
    vpshufd $0xEE, %zmm0, %zmm5
    vpmullw %zmm22, %zmm5, %zmm5
    vpaddw %zmm5, %zmm4, %zmm0
    vshufi64x2 $0xA0, %zmm0, %zmm0, %zmm4
    vshufi64x2 $0xF5, %zmm0, %zmm0, %zmm5
    vpmullw %zmm23, %zmm5, %zmm5
    vpaddw %zmm5, %zmm4, %zmm0
    vshufi64x2 $0x44, %zmm0, %zmm0, %zmm4
    vshufi64x2 $0xEE, %zmm0, %zmm0, %zmm5
    vpmullw %zmm24, %zmm5, %zmm5
    vpaddw %zmm5, %zmm4, %zmm0
    vpshufb %zmm16, %zmm1, %zmm4
    vpshufb %zmm17, %zmm1, %zmm5
    vpmullw %zmm18, %zmm5, %zmm5
    vpaddw %zmm5, %zmm4, %zmm1
    vpshufb %zmm19, %zmm1, %zmm4
    vpshufb %zmm20, %zmm1, %zmm5
    vpmullw %zmm21, %zmm5, %zmm5
    vpaddw %zmm5, %zmm4, %zmm1
    vpshufd $0x44, %zmm1, %zmm4
    vpshufd $0xEE, %zmm1, %zmm5
    vpmullw %zmm22, %zmm5, %zmm5
    vpaddw %zmm5, %zmm4, %zmm1
    vshufi64x2 $0xA0, %zmm1, %zmm1, %zmm4
    vshufi64x2 $0xF5, %zmm1, %zmm1, %zmm5
    vpmullw %zmm23, %zmm5, %zmm5
    vpaddw %zmm5, %zmm4, %zmm1
    vshufi64x2 $0x44, %zmm1, %zmm1, %zmm4
    vshufi64x2 $0xEE, %zmm1, %zmm1, %zmm5
    vpmullw %zmm24, %zmm5, %zmm5
    vpaddw %zmm5, %zmm4, %zmm1
    vpshufb %zmm16, %zmm2, %zmm4
    vpshufb %zmm17, %zmm2, %zmm5
    vpmullw %zmm18, %zmm5, %zmm5
    vpaddw %zmm5, %zmm4, %zmm2
    vpshufb %zmm19, %zmm2, %zmm4
    vpshufb %zmm20, %zmm2, %zmm5
    vpmullw %zmm21, %zmm5, %zmm5
    vpaddw %zmm5, %zmm4, %zmm2
    vpshufd $0x44, %zmm2, %zmm4
    vpshufd $0xEE, %zmm2, %zmm5
    vpmullw %zmm22, %zmm5, %zmm5
    vpaddw %zmm5, %zmm4, %zmm2
    vshufi64x2 $0xA0, %zmm2, %zmm2, %zmm4
    vshufi64x2 $0xF5, %zmm2, %zmm2, %zmm5
    vpmullw %zmm23, %zmm5, %zmm5
    vpaddw %zmm5, %zmm4, %zmm2
    vshufi64x2 $0x44, %zmm2, %zmm2, %zmm4
    vshufi64x2 $0xEE, %zmm2, %zmm2, %zmm5
    vpmullw %zmm24, %zmm5, %zmm5
    vpaddw %zmm5, %zmm4, %zmm2
    vpshufb %zmm16, %zmm3, %zmm4
    vpshufb %zmm17, %zmm3, %zmm5
    vpmullw %zmm18, %zmm5, %zmm5
    vpaddw %zmm5, %zmm4, %zmm3
    vpshufb %zmm19, %zmm3, %zmm4
    vpshufb %zmm20, %zmm3, %zmm5
    vpmullw %zmm21, %zmm5, %zmm5
    vpaddw %zmm5, %zmm4, %zmm3
    vpshufd $0x44, %zmm3, %zmm4
    vpshufd $0xEE, %zmm3, %zmm5
    vpmullw %zmm22, %zmm5, %zmm5
    vpaddw %zmm5, %zmm4, %zmm3
    vshufi64x2 $0xA0, %zmm3, %zmm3, %zmm4
    vshufi64x2 $0xF5, %zmm3, %zmm3, %zmm5
    vpmullw %zmm23, %zmm5, %zmm5
    vpaddw %zmm5, %zmm4, %zmm3
    vshufi64x2 $0x44, %zmm3, %zmm3, %zmm4
    vshufi64x2 $0xEE, %zmm3, %zmm3, %zmm5
    vpmullw %zmm24, %zmm5, %zmm5
    vpaddw %zmm5, %zmm4, %zmm3
    vpaddw %zmm1, %zmm0, %zmm4
    vpsubw %zmm1, %zmm0, %zmm1
    vmovdqa64 %zmm4, %zmm0
    vpaddw %zmm3, %zmm2, %zmm4
    vpsubw %zmm3, %zmm2, %zmm3
    vmovdqa64 %zmm4, %zmm2
    vpaddw %zmm2, %zmm0, %zmm4
    vpsubw %zmm2, %zmm0, %zmm2
    vmovdqa64 %zmm4, %zmm0
    vpaddw %zmm3, %zmm1, %zmm4
    vpsubw %zmm3, %zmm1, %zmm3
    vmovdqa64 %zmm4, %zmm1
    vpxord %zmm27, %zmm27, %zmm27
    vpxord %zmm30, %zmm30, %zmm30
    vmovdqa %ymm0, %ymm4
    vpabsw %ymm4, %ymm5
    vpsubw %ymm28, %ymm4, %ymm4
    vpsrlw $15, %ymm4, %ymm4
    vpmovzxwd %ymm5, %zmm5
    vpslld $8, %zmm5, %zmm5
    vpmovzxwd %ymm4, %zmm4
    vpternlogd $0xFE, 576(%r9), %zmm4, %zmm5
    vpxord %zmm29, %zmm5, %zmm27
    vextracti64x4 $1, %zmm0, %ymm4
    vpabsw %ymm4, %ymm5
    vpsubw %ymm28, %ymm4, %ymm4
    vpsrlw $15, %ymm4, %ymm4
    vpmovzxwd %ymm5, %zmm5
    vpslld $8, %zmm5, %zmm5
    vpmovzxwd %ymm4, %zmm4
    vpternlogd $0xFE, 640(%r9), %zmm4, %zmm5
    vpxord %zmm29, %zmm5, %zmm5
    vpminud %zmm5, %zmm27, %zmm4
    vpmaxud %zmm5, %zmm27, %zmm27
    vpmaxud %zmm4, %zmm30, %zmm30
    vmovdqa %ymm1, %ymm4
    vpabsw %ymm4, %ymm5
    vpsubw %ymm28, %ymm4, %ymm4
    vpsrlw $15, %ymm4, %ymm4
    vpmovzxwd %ymm5, %zmm5
    vpslld $8, %zmm5, %zmm5
    vpmovzxwd %ymm4, %zmm4
    vpternlogd $0xFE, 704(%r9), %zmm4, %zmm5
    vpxord %zmm29, %zmm5, %zmm5
    vpminud %zmm5, %zmm27, %zmm4
    vpmaxud %zmm5, %zmm27, %zmm27
    vpmaxud %zmm4, %zmm30, %zmm30
    vextracti64x4 $1, %zmm1, %ymm4
    vpabsw %ymm4, %ymm5
    vpsubw %ymm28, %ymm4, %ymm4
    vpsrlw $15, %ymm4, %ymm4
    vpmovzxwd %ymm5, %zmm5
    vpslld $8, %zmm5, %zmm5
    vpmovzxwd %ymm4, %zmm4
    vpternlogd $0xFE, 768(%r9), %zmm4, %zmm5
    vpxord %zmm29, %zmm5, %zmm5
    vpminud %zmm5, %zmm27, %zmm4
    vpmaxud %zmm5, %zmm27, %zmm27
    vpmaxud %zmm4, %zmm30, %zmm30
    vmovdqa %ymm2, %ymm4
    vpabsw %ymm4, %ymm5
    vpsubw %ymm28, %ymm4, %ymm4
    vpsrlw $15, %ymm4, %ymm4
    vpmovzxwd %ymm5, %zmm5
    vpslld $8, %zmm5, %zmm5
    vpmovzxwd %ymm4, %zmm4
    vpternlogd $0xFE, 832(%r9), %zmm4, %zmm5
    vpxord %zmm29, %zmm5, %zmm5
    vpminud %zmm5, %zmm27, %zmm4
    vpmaxud %zmm5, %zmm27, %zmm27
    vpmaxud %zmm4, %zmm30, %zmm30
    vextracti64x4 $1, %zmm2, %ymm4
    vpabsw %ymm4, %ymm5
    vpsubw %ymm28, %ymm4, %ymm4
    vpsrlw $15, %ymm4, %ymm4
    vpmovzxwd %ymm5, %zmm5
    vpslld $8, %zmm5, %zmm5
    vpmovzxwd %ymm4, %zmm4
    vpternlogd $0xFE, 896(%r9), %zmm4, %zmm5
    vpxord %zmm29, %zmm5, %zmm5
    vpminud %zmm5, %zmm27, %zmm4
    vpmaxud %zmm5, %zmm27, %zmm27
    vpmaxud %zmm4, %zmm30, %zmm30
    vmovdqa %ymm3, %ymm4
    vpabsw %ymm4, %ymm5
    vpsubw %ymm28, %ymm4, %ymm4
    vpsrlw $15, %ymm4, %ymm4
    vpmovzxwd %ymm5, %zmm5
    vpslld $8, %zmm5, %zmm5
    vpmovzxwd %ymm4, %zmm4
    vpternlogd $0xFE, 960(%r9), %zmm4, %zmm5
    vpxord %zmm29, %zmm5, %zmm5
    vpminud %zmm5, %zmm27, %zmm4
    vpmaxud %zmm5, %zmm27, %zmm27
    vpmaxud %zmm4, %zmm30, %zmm30
    vextracti64x4 $1, %zmm3, %ymm4
    vpabsw %ymm4, %ymm5
    vpsubw %ymm28, %ymm4, %ymm4
    vpsrlw $15, %ymm4, %ymm4
    vpmovzxwd %ymm5, %zmm5
    vpslld $8, %zmm5, %zmm5
    vpmovzxwd %ymm4, %zmm4
    vpternlogd $0xFE, 1024(%r9), %zmm4, %zmm5
    vpxord %zmm29, %zmm5, %zmm5
    vpminud %zmm5, %zmm27, %zmm4
    vpmaxud %zmm5, %zmm27, %zmm27
    vpmaxud %zmm4, %zmm30, %zmm30
    vextracti64x4 $1, %zmm27, %ymm0
    vextracti64x4 $1, %zmm30, %ymm1
    vpminud %ymm0, %ymm27, %ymm2
    vpmaxud %ymm0, %ymm27, %ymm27
    vpmaxud %ymm1, %ymm30, %ymm30
    vpmaxud %ymm2, %ymm30, %ymm30
    vextracti32x4 $1, %ymm27, %xmm0
    vextracti32x4 $1, %ymm30, %xmm1
    vpminud %xmm0, %xmm27, %xmm2
    vpmaxud %xmm0, %xmm27, %xmm4
    vpmaxud %xmm1, %xmm30, %xmm30
    vpmaxud %xmm2, %xmm30, %xmm5
    vpshufd $0x4E, %xmm4, %xmm0
    vpshufd $0x4E, %xmm5, %xmm1
    vpminud %xmm0, %xmm4, %xmm2
    vpmaxud %xmm0, %xmm4, %xmm4
    vpmaxud %xmm1, %xmm5, %xmm5
    vpmaxud %xmm2, %xmm5, %xmm5
    vpshufd $0xB1, %xmm4, %xmm0
    vpshufd $0xB1, %xmm5, %xmm1
    vpminud %xmm0, %xmm4, %xmm2
    vpmaxud %xmm0, %xmm4, %xmm4
    vpmaxud %xmm1, %xmm5, %xmm5
    vpmaxud %xmm2, %xmm5, %xmm5
    testq %rsi, %rsi
    jz .Lfht512_skip_margin
    vpsrld $8, %xmm4, %xmm0
    vpsrld $8, %xmm5, %xmm1
    vpsubd %xmm1, %xmm0, %xmm0
    vmovd %xmm0, %r10d
    movw %r10w, 0(%rsi)
    addq $2, %rsi
.Lfht512_skip_margin:
    vmovd %xmm4, %eax
    xorl %r11d, %eax
    movl %eax, %r10d
    notl %eax
    shrl $1, %eax
    andl $0x7F, %eax
    andl $1, %r10d
    shll $7, %r10d
    orl %r10d, %eax
    movb %al, 0(%rdi)
    incq %rdi
    decq %rcx
    jnz .Lfht512_sym_loop
.Lfht512_done:
    kxorw %k1, %k1, %k1
    kxorw %k2, %k2, %k2
    vpxord %zmm0, %zmm0, %zmm0
    vpxord %zmm1, %zmm1, %zmm1
    vpxord %zmm2, %zmm2, %zmm2
    vpxord %zmm3, %zmm3, %zmm3
    vpxord %zmm4, %zmm4, %zmm4
    vpxord %zmm5, %zmm5, %zmm5
    vpxord %zmm16, %zmm16, %zmm16
    vpxord %zmm17, %zmm17, %zmm17
    vpxord %zmm18, %zmm18, %zmm18
    vpxord %zmm19, %zmm19, %zmm19
    vpxord %zmm20, %zmm20, %zmm20
    vpxord %zmm21, %zmm21, %zmm21
    vpxord %zmm22, %zmm22, %zmm22
    vpxord %zmm23, %zmm23, %zmm23
    vpxord %zmm24, %zmm24, %zmm24
    vpxord %zmm25, %zmm25, %zmm25
    vpxord %zmm26, %zmm26, %zmm26
    vpxord %zmm27, %zmm27, %zmm27
    vpxord %zmm28, %zmm28, %zmm28
    vpxord %zmm29, %zmm29, %zmm29
    vpxord %zmm30, %zmm30, %zmm30
#if defined(_WIN64)
    movq 0(%rsp), %rdi
    movq $0, 0(%rsp)
    movq 8(%rsp), %rsi
    movq $0, 8(%rsp)
    addq $24, %rsp
    xorq %r10, %r10
    xorq %r11, %r11
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
#else
    xorq %r10, %r10
    xorq %r11, %r11
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdi, %rdi
    xorq %rdx, %rdx
    xorq %rsi, %rsi
#endif
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_fht128_decode_avx512)

OHQC_FUNC_START(ohqc_fht128_decode_avx2)
#if defined(_WIN64)
    subq $168, %rsp
    movq %rdi, 0(%rsp)
    movq %rsi, 8(%rsp)
    vmovdqu %xmm6, 16(%rsp)
    vmovdqu %xmm7, 32(%rsp)
    vmovdqu %xmm8, 48(%rsp)
    vmovdqu %xmm9, 64(%rsp)
    vmovdqu %xmm10, 80(%rsp)
    vmovdqu %xmm11, 96(%rsp)
    vmovdqu %xmm12, 112(%rsp)
    vmovdqu %xmm13, 128(%rsp)
    vmovdqu %xmm14, 144(%rsp)
    movq %rcx, %rdi
    movq %rdx, %rsi
    movq %r8, %rdx
    movq %r9, %rcx
    movq 208(%rsp), %r8
    movq 216(%rsp), %r9
#endif
    vmovd %r8d, %xmm13
    vpbroadcastb %xmm13, %ymm13
    testq %rcx, %rcx
    jz .Lfht2_done
.Lfht2_sym_loop:
    movq 0(%rdx), %rax
    movq 8(%rdx), %r11
    andl $1, %r11d
    shll $7, %r11d
    orl $1, %r11d
    movl %eax, %r10d
    andl $6, %r10d
    orl %r10d, %r11d
    movl %eax, %r10d
    shrl $1, %r10d
    andl $8, %r10d
    orl %r10d, %r11d
    movl %eax, %r10d
    shrl $4, %r10d
    andl $16, %r10d
    orl %r10d, %r11d
    movl %eax, %r10d
    shrl $11, %r10d
    andl $32, %r10d
    orl %r10d, %r11d
    shrq $26, %rax
    andl $64, %eax
    orl %eax, %r11d
    movl 0(%rdx), %r10d
    andl $1, %r10d
    xorl %eax, %eax
    subl %r10d, %eax
    andl $0xFF, %eax
    xorl %eax, %r11d
    shll $16, %r10d
    orl %r10d, %r11d
    vmovdqa 1088(%r9), %ymm10
    vmovdqa 1120(%r9), %ymm11
    vmovdqa 1152(%r9), %ymm12
    vpxor %ymm0, %ymm0, %ymm0
    vpxor %ymm1, %ymm1, %ymm1
    vpxor %ymm2, %ymm2, %ymm2
    vpxor %ymm3, %ymm3, %ymm3
    movq %r8, %r10
.Lfht2_mdup_loop:
    vbroadcasti128 0(%rdx), %ymm8
    vpshufd $0x44, %ymm8, %ymm14
    vpshufb %ymm10, %ymm14, %ymm4
    vpand %ymm12, %ymm4, %ymm4
    vpcmpeqb %ymm12, %ymm4, %ymm4
    vpaddb %ymm4, %ymm0, %ymm0
    vpshufb %ymm11, %ymm14, %ymm5
    vpand %ymm12, %ymm5, %ymm5
    vpcmpeqb %ymm12, %ymm5, %ymm5
    vpaddb %ymm5, %ymm1, %ymm1
    vpshufd $0xEE, %ymm8, %ymm14
    vpshufb %ymm10, %ymm14, %ymm6
    vpand %ymm12, %ymm6, %ymm6
    vpcmpeqb %ymm12, %ymm6, %ymm6
    vpaddb %ymm6, %ymm2, %ymm2
    vpshufb %ymm11, %ymm14, %ymm7
    vpand %ymm12, %ymm7, %ymm7
    vpcmpeqb %ymm12, %ymm7, %ymm7
    vpaddb %ymm7, %ymm3, %ymm3
    addq $16, %rdx
    decq %r10
    jnz .Lfht2_mdup_loop
    vpaddb %ymm0, %ymm0, %ymm0
    vpaddb %ymm13, %ymm0, %ymm0
    vpaddb %ymm1, %ymm1, %ymm1
    vpaddb %ymm13, %ymm1, %ymm1
    vpaddb %ymm2, %ymm2, %ymm2
    vpaddb %ymm13, %ymm2, %ymm2
    vpaddb %ymm3, %ymm3, %ymm3
    vpaddb %ymm13, %ymm3, %ymm3
    vextracti128 $1, %ymm3, %xmm8
    vpmovsxbw %xmm8, %ymm7
    vpmovsxbw %xmm3, %ymm6
    vextracti128 $1, %ymm2, %xmm8
    vpmovsxbw %xmm8, %ymm5
    vpmovsxbw %xmm2, %ymm4
    vextracti128 $1, %ymm1, %xmm8
    vpmovsxbw %xmm8, %ymm3
    vpmovsxbw %xmm1, %ymm2
    vextracti128 $1, %ymm0, %xmm8
    vpmovsxbw %xmm8, %ymm1
    vpmovsxbw %xmm0, %ymm0
    vpshufb 0(%r9), %ymm0, %ymm8
    vpshufb 64(%r9), %ymm0, %ymm9
    vpmullw 128(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm0
    vpshufb 192(%r9), %ymm0, %ymm8
    vpshufb 256(%r9), %ymm0, %ymm9
    vpmullw 320(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm0
    vpshufd $0x44, %ymm0, %ymm8
    vpshufd $0xEE, %ymm0, %ymm9
    vpmullw 384(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm0
    vperm2i128 $0x00, %ymm0, %ymm0, %ymm8
    vperm2i128 $0x11, %ymm0, %ymm0, %ymm9
    vpmullw 448(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm0
    vpshufb 0(%r9), %ymm1, %ymm8
    vpshufb 64(%r9), %ymm1, %ymm9
    vpmullw 128(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm1
    vpshufb 192(%r9), %ymm1, %ymm8
    vpshufb 256(%r9), %ymm1, %ymm9
    vpmullw 320(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm1
    vpshufd $0x44, %ymm1, %ymm8
    vpshufd $0xEE, %ymm1, %ymm9
    vpmullw 384(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm1
    vperm2i128 $0x00, %ymm1, %ymm1, %ymm8
    vperm2i128 $0x11, %ymm1, %ymm1, %ymm9
    vpmullw 448(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm1
    vpshufb 0(%r9), %ymm2, %ymm8
    vpshufb 64(%r9), %ymm2, %ymm9
    vpmullw 128(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm2
    vpshufb 192(%r9), %ymm2, %ymm8
    vpshufb 256(%r9), %ymm2, %ymm9
    vpmullw 320(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm2
    vpshufd $0x44, %ymm2, %ymm8
    vpshufd $0xEE, %ymm2, %ymm9
    vpmullw 384(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm2
    vperm2i128 $0x00, %ymm2, %ymm2, %ymm8
    vperm2i128 $0x11, %ymm2, %ymm2, %ymm9
    vpmullw 448(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm2
    vpshufb 0(%r9), %ymm3, %ymm8
    vpshufb 64(%r9), %ymm3, %ymm9
    vpmullw 128(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm3
    vpshufb 192(%r9), %ymm3, %ymm8
    vpshufb 256(%r9), %ymm3, %ymm9
    vpmullw 320(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm3
    vpshufd $0x44, %ymm3, %ymm8
    vpshufd $0xEE, %ymm3, %ymm9
    vpmullw 384(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm3
    vperm2i128 $0x00, %ymm3, %ymm3, %ymm8
    vperm2i128 $0x11, %ymm3, %ymm3, %ymm9
    vpmullw 448(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm3
    vpshufb 0(%r9), %ymm4, %ymm8
    vpshufb 64(%r9), %ymm4, %ymm9
    vpmullw 128(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm4
    vpshufb 192(%r9), %ymm4, %ymm8
    vpshufb 256(%r9), %ymm4, %ymm9
    vpmullw 320(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm4
    vpshufd $0x44, %ymm4, %ymm8
    vpshufd $0xEE, %ymm4, %ymm9
    vpmullw 384(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm4
    vperm2i128 $0x00, %ymm4, %ymm4, %ymm8
    vperm2i128 $0x11, %ymm4, %ymm4, %ymm9
    vpmullw 448(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm4
    vpshufb 0(%r9), %ymm5, %ymm8
    vpshufb 64(%r9), %ymm5, %ymm9
    vpmullw 128(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm5
    vpshufb 192(%r9), %ymm5, %ymm8
    vpshufb 256(%r9), %ymm5, %ymm9
    vpmullw 320(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm5
    vpshufd $0x44, %ymm5, %ymm8
    vpshufd $0xEE, %ymm5, %ymm9
    vpmullw 384(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm5
    vperm2i128 $0x00, %ymm5, %ymm5, %ymm8
    vperm2i128 $0x11, %ymm5, %ymm5, %ymm9
    vpmullw 448(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm5
    vpshufb 0(%r9), %ymm6, %ymm8
    vpshufb 64(%r9), %ymm6, %ymm9
    vpmullw 128(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm6
    vpshufb 192(%r9), %ymm6, %ymm8
    vpshufb 256(%r9), %ymm6, %ymm9
    vpmullw 320(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm6
    vpshufd $0x44, %ymm6, %ymm8
    vpshufd $0xEE, %ymm6, %ymm9
    vpmullw 384(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm6
    vperm2i128 $0x00, %ymm6, %ymm6, %ymm8
    vperm2i128 $0x11, %ymm6, %ymm6, %ymm9
    vpmullw 448(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm6
    vpshufb 0(%r9), %ymm7, %ymm8
    vpshufb 64(%r9), %ymm7, %ymm9
    vpmullw 128(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm7
    vpshufb 192(%r9), %ymm7, %ymm8
    vpshufb 256(%r9), %ymm7, %ymm9
    vpmullw 320(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm7
    vpshufd $0x44, %ymm7, %ymm8
    vpshufd $0xEE, %ymm7, %ymm9
    vpmullw 384(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm7
    vperm2i128 $0x00, %ymm7, %ymm7, %ymm8
    vperm2i128 $0x11, %ymm7, %ymm7, %ymm9
    vpmullw 448(%r9), %ymm9, %ymm9
    vpaddw %ymm9, %ymm8, %ymm7
    vpaddw %ymm1, %ymm0, %ymm8
    vpsubw %ymm1, %ymm0, %ymm1
    vmovdqa %ymm8, %ymm0
    vpaddw %ymm3, %ymm2, %ymm8
    vpsubw %ymm3, %ymm2, %ymm3
    vmovdqa %ymm8, %ymm2
    vpaddw %ymm5, %ymm4, %ymm8
    vpsubw %ymm5, %ymm4, %ymm5
    vmovdqa %ymm8, %ymm4
    vpaddw %ymm7, %ymm6, %ymm8
    vpsubw %ymm7, %ymm6, %ymm7
    vmovdqa %ymm8, %ymm6
    vpaddw %ymm2, %ymm0, %ymm8
    vpsubw %ymm2, %ymm0, %ymm2
    vmovdqa %ymm8, %ymm0
    vpaddw %ymm3, %ymm1, %ymm8
    vpsubw %ymm3, %ymm1, %ymm3
    vmovdqa %ymm8, %ymm1
    vpaddw %ymm6, %ymm4, %ymm8
    vpsubw %ymm6, %ymm4, %ymm6
    vmovdqa %ymm8, %ymm4
    vpaddw %ymm7, %ymm5, %ymm8
    vpsubw %ymm7, %ymm5, %ymm7
    vmovdqa %ymm8, %ymm5
    vpaddw %ymm4, %ymm0, %ymm8
    vpsubw %ymm4, %ymm0, %ymm4
    vmovdqa %ymm8, %ymm0
    vpaddw %ymm5, %ymm1, %ymm8
    vpsubw %ymm5, %ymm1, %ymm5
    vmovdqa %ymm8, %ymm1
    vpaddw %ymm6, %ymm2, %ymm8
    vpsubw %ymm6, %ymm2, %ymm6
    vmovdqa %ymm8, %ymm2
    vpaddw %ymm7, %ymm3, %ymm8
    vpsubw %ymm7, %ymm3, %ymm7
    vmovdqa %ymm8, %ymm3
    vpxor %ymm14, %ymm14, %ymm14
    movl %r11d, %r10d
    shrl $16, %r10d
    andl $0xFF, %r11d
    vmovd %r10d, %xmm11
    vpbroadcastw %xmm11, %xmm11
    vmovd %r11d, %xmm12
    vpbroadcastd %xmm12, %ymm12
    vmovdqa %xmm0, %xmm8
    vpabsw %xmm8, %xmm10
    vpsubw %xmm11, %xmm8, %xmm8
    vpsrlw $15, %xmm8, %xmm8
    vpmovzxwd %xmm10, %ymm10
    vpslld $8, %ymm10, %ymm10
    vpmovzxwd %xmm8, %ymm8
    vpor %ymm8, %ymm10, %ymm10
    vpor 576(%r9), %ymm10, %ymm10
    vpxor %ymm12, %ymm10, %ymm9
    vextracti128 $1, %ymm0, %xmm8
    vpabsw %xmm8, %xmm10
    vpsubw %xmm11, %xmm8, %xmm8
    vpsrlw $15, %xmm8, %xmm8
    vpmovzxwd %xmm10, %ymm10
    vpslld $8, %ymm10, %ymm10
    vpmovzxwd %xmm8, %ymm8
    vpor %ymm8, %ymm10, %ymm10
    vpor 608(%r9), %ymm10, %ymm10
    vpxor %ymm12, %ymm10, %ymm10
    vpminud %ymm10, %ymm9, %ymm8
    vpmaxud %ymm10, %ymm9, %ymm9
    vpmaxud %ymm8, %ymm14, %ymm14
    vmovdqa %xmm1, %xmm8
    vpabsw %xmm8, %xmm10
    vpsubw %xmm11, %xmm8, %xmm8
    vpsrlw $15, %xmm8, %xmm8
    vpmovzxwd %xmm10, %ymm10
    vpslld $8, %ymm10, %ymm10
    vpmovzxwd %xmm8, %ymm8
    vpor %ymm8, %ymm10, %ymm10
    vpor 640(%r9), %ymm10, %ymm10
    vpxor %ymm12, %ymm10, %ymm10
    vpminud %ymm10, %ymm9, %ymm8
    vpmaxud %ymm10, %ymm9, %ymm9
    vpmaxud %ymm8, %ymm14, %ymm14
    vextracti128 $1, %ymm1, %xmm8
    vpabsw %xmm8, %xmm10
    vpsubw %xmm11, %xmm8, %xmm8
    vpsrlw $15, %xmm8, %xmm8
    vpmovzxwd %xmm10, %ymm10
    vpslld $8, %ymm10, %ymm10
    vpmovzxwd %xmm8, %ymm8
    vpor %ymm8, %ymm10, %ymm10
    vpor 672(%r9), %ymm10, %ymm10
    vpxor %ymm12, %ymm10, %ymm10
    vpminud %ymm10, %ymm9, %ymm8
    vpmaxud %ymm10, %ymm9, %ymm9
    vpmaxud %ymm8, %ymm14, %ymm14
    vmovdqa %xmm2, %xmm8
    vpabsw %xmm8, %xmm10
    vpsubw %xmm11, %xmm8, %xmm8
    vpsrlw $15, %xmm8, %xmm8
    vpmovzxwd %xmm10, %ymm10
    vpslld $8, %ymm10, %ymm10
    vpmovzxwd %xmm8, %ymm8
    vpor %ymm8, %ymm10, %ymm10
    vpor 704(%r9), %ymm10, %ymm10
    vpxor %ymm12, %ymm10, %ymm10
    vpminud %ymm10, %ymm9, %ymm8
    vpmaxud %ymm10, %ymm9, %ymm9
    vpmaxud %ymm8, %ymm14, %ymm14
    vextracti128 $1, %ymm2, %xmm8
    vpabsw %xmm8, %xmm10
    vpsubw %xmm11, %xmm8, %xmm8
    vpsrlw $15, %xmm8, %xmm8
    vpmovzxwd %xmm10, %ymm10
    vpslld $8, %ymm10, %ymm10
    vpmovzxwd %xmm8, %ymm8
    vpor %ymm8, %ymm10, %ymm10
    vpor 736(%r9), %ymm10, %ymm10
    vpxor %ymm12, %ymm10, %ymm10
    vpminud %ymm10, %ymm9, %ymm8
    vpmaxud %ymm10, %ymm9, %ymm9
    vpmaxud %ymm8, %ymm14, %ymm14
    vmovdqa %xmm3, %xmm8
    vpabsw %xmm8, %xmm10
    vpsubw %xmm11, %xmm8, %xmm8
    vpsrlw $15, %xmm8, %xmm8
    vpmovzxwd %xmm10, %ymm10
    vpslld $8, %ymm10, %ymm10
    vpmovzxwd %xmm8, %ymm8
    vpor %ymm8, %ymm10, %ymm10
    vpor 768(%r9), %ymm10, %ymm10
    vpxor %ymm12, %ymm10, %ymm10
    vpminud %ymm10, %ymm9, %ymm8
    vpmaxud %ymm10, %ymm9, %ymm9
    vpmaxud %ymm8, %ymm14, %ymm14
    vextracti128 $1, %ymm3, %xmm8
    vpabsw %xmm8, %xmm10
    vpsubw %xmm11, %xmm8, %xmm8
    vpsrlw $15, %xmm8, %xmm8
    vpmovzxwd %xmm10, %ymm10
    vpslld $8, %ymm10, %ymm10
    vpmovzxwd %xmm8, %ymm8
    vpor %ymm8, %ymm10, %ymm10
    vpor 800(%r9), %ymm10, %ymm10
    vpxor %ymm12, %ymm10, %ymm10
    vpminud %ymm10, %ymm9, %ymm8
    vpmaxud %ymm10, %ymm9, %ymm9
    vpmaxud %ymm8, %ymm14, %ymm14
    vmovdqa %xmm4, %xmm8
    vpabsw %xmm8, %xmm10
    vpsubw %xmm11, %xmm8, %xmm8
    vpsrlw $15, %xmm8, %xmm8
    vpmovzxwd %xmm10, %ymm10
    vpslld $8, %ymm10, %ymm10
    vpmovzxwd %xmm8, %ymm8
    vpor %ymm8, %ymm10, %ymm10
    vpor 832(%r9), %ymm10, %ymm10
    vpxor %ymm12, %ymm10, %ymm10
    vpminud %ymm10, %ymm9, %ymm8
    vpmaxud %ymm10, %ymm9, %ymm9
    vpmaxud %ymm8, %ymm14, %ymm14
    vextracti128 $1, %ymm4, %xmm8
    vpabsw %xmm8, %xmm10
    vpsubw %xmm11, %xmm8, %xmm8
    vpsrlw $15, %xmm8, %xmm8
    vpmovzxwd %xmm10, %ymm10
    vpslld $8, %ymm10, %ymm10
    vpmovzxwd %xmm8, %ymm8
    vpor %ymm8, %ymm10, %ymm10
    vpor 864(%r9), %ymm10, %ymm10
    vpxor %ymm12, %ymm10, %ymm10
    vpminud %ymm10, %ymm9, %ymm8
    vpmaxud %ymm10, %ymm9, %ymm9
    vpmaxud %ymm8, %ymm14, %ymm14
    vmovdqa %xmm5, %xmm8
    vpabsw %xmm8, %xmm10
    vpsubw %xmm11, %xmm8, %xmm8
    vpsrlw $15, %xmm8, %xmm8
    vpmovzxwd %xmm10, %ymm10
    vpslld $8, %ymm10, %ymm10
    vpmovzxwd %xmm8, %ymm8
    vpor %ymm8, %ymm10, %ymm10
    vpor 896(%r9), %ymm10, %ymm10
    vpxor %ymm12, %ymm10, %ymm10
    vpminud %ymm10, %ymm9, %ymm8
    vpmaxud %ymm10, %ymm9, %ymm9
    vpmaxud %ymm8, %ymm14, %ymm14
    vextracti128 $1, %ymm5, %xmm8
    vpabsw %xmm8, %xmm10
    vpsubw %xmm11, %xmm8, %xmm8
    vpsrlw $15, %xmm8, %xmm8
    vpmovzxwd %xmm10, %ymm10
    vpslld $8, %ymm10, %ymm10
    vpmovzxwd %xmm8, %ymm8
    vpor %ymm8, %ymm10, %ymm10
    vpor 928(%r9), %ymm10, %ymm10
    vpxor %ymm12, %ymm10, %ymm10
    vpminud %ymm10, %ymm9, %ymm8
    vpmaxud %ymm10, %ymm9, %ymm9
    vpmaxud %ymm8, %ymm14, %ymm14
    vmovdqa %xmm6, %xmm8
    vpabsw %xmm8, %xmm10
    vpsubw %xmm11, %xmm8, %xmm8
    vpsrlw $15, %xmm8, %xmm8
    vpmovzxwd %xmm10, %ymm10
    vpslld $8, %ymm10, %ymm10
    vpmovzxwd %xmm8, %ymm8
    vpor %ymm8, %ymm10, %ymm10
    vpor 960(%r9), %ymm10, %ymm10
    vpxor %ymm12, %ymm10, %ymm10
    vpminud %ymm10, %ymm9, %ymm8
    vpmaxud %ymm10, %ymm9, %ymm9
    vpmaxud %ymm8, %ymm14, %ymm14
    vextracti128 $1, %ymm6, %xmm8
    vpabsw %xmm8, %xmm10
    vpsubw %xmm11, %xmm8, %xmm8
    vpsrlw $15, %xmm8, %xmm8
    vpmovzxwd %xmm10, %ymm10
    vpslld $8, %ymm10, %ymm10
    vpmovzxwd %xmm8, %ymm8
    vpor %ymm8, %ymm10, %ymm10
    vpor 992(%r9), %ymm10, %ymm10
    vpxor %ymm12, %ymm10, %ymm10
    vpminud %ymm10, %ymm9, %ymm8
    vpmaxud %ymm10, %ymm9, %ymm9
    vpmaxud %ymm8, %ymm14, %ymm14
    vmovdqa %xmm7, %xmm8
    vpabsw %xmm8, %xmm10
    vpsubw %xmm11, %xmm8, %xmm8
    vpsrlw $15, %xmm8, %xmm8
    vpmovzxwd %xmm10, %ymm10
    vpslld $8, %ymm10, %ymm10
    vpmovzxwd %xmm8, %ymm8
    vpor %ymm8, %ymm10, %ymm10
    vpor 1024(%r9), %ymm10, %ymm10
    vpxor %ymm12, %ymm10, %ymm10
    vpminud %ymm10, %ymm9, %ymm8
    vpmaxud %ymm10, %ymm9, %ymm9
    vpmaxud %ymm8, %ymm14, %ymm14
    vextracti128 $1, %ymm7, %xmm8
    vpabsw %xmm8, %xmm10
    vpsubw %xmm11, %xmm8, %xmm8
    vpsrlw $15, %xmm8, %xmm8
    vpmovzxwd %xmm10, %ymm10
    vpslld $8, %ymm10, %ymm10
    vpmovzxwd %xmm8, %ymm8
    vpor %ymm8, %ymm10, %ymm10
    vpor 1056(%r9), %ymm10, %ymm10
    vpxor %ymm12, %ymm10, %ymm10
    vpminud %ymm10, %ymm9, %ymm8
    vpmaxud %ymm10, %ymm9, %ymm9
    vpmaxud %ymm8, %ymm14, %ymm14
    vextracti128 $1, %ymm9, %xmm0
    vextracti128 $1, %ymm14, %xmm1
    vpminud %xmm0, %xmm9, %xmm2
    vpmaxud %xmm0, %xmm9, %xmm9
    vpmaxud %xmm1, %xmm14, %xmm14
    vpmaxud %xmm2, %xmm14, %xmm14
    vpshufd $0x4E, %xmm9, %xmm0
    vpshufd $0x4E, %xmm14, %xmm1
    vpminud %xmm0, %xmm9, %xmm2
    vpmaxud %xmm0, %xmm9, %xmm9
    vpmaxud %xmm1, %xmm14, %xmm14
    vpmaxud %xmm2, %xmm14, %xmm14
    vpshufd $0xB1, %xmm9, %xmm0
    vpshufd $0xB1, %xmm14, %xmm1
    vpminud %xmm0, %xmm9, %xmm2
    vpmaxud %xmm0, %xmm9, %xmm9
    vpmaxud %xmm1, %xmm14, %xmm14
    vpmaxud %xmm2, %xmm14, %xmm14
    testq %rsi, %rsi
    jz .Lfht2_skip_margin
    vpsrld $8, %xmm9, %xmm0
    vpsrld $8, %xmm14, %xmm1
    vpsubd %xmm1, %xmm0, %xmm0
    vmovd %xmm0, %r10d
    movw %r10w, 0(%rsi)
    addq $2, %rsi
.Lfht2_skip_margin:
    vmovd %xmm9, %eax
    xorl %r11d, %eax
    movl %eax, %r10d
    notl %eax
    shrl $1, %eax
    andl $0x7F, %eax
    andl $1, %r10d
    shll $7, %r10d
    orl %r10d, %eax
    movb %al, 0(%rdi)
    incq %rdi
    decq %rcx
    jnz .Lfht2_sym_loop
.Lfht2_done:
    vpxor %ymm0, %ymm0, %ymm0
    vpxor %ymm1, %ymm1, %ymm1
    vpxor %ymm2, %ymm2, %ymm2
    vpxor %ymm3, %ymm3, %ymm3
    vpxor %ymm4, %ymm4, %ymm4
    vpxor %ymm5, %ymm5, %ymm5
    vpxor %ymm6, %ymm6, %ymm6
    vpxor %ymm7, %ymm7, %ymm7
    vpxor %ymm8, %ymm8, %ymm8
    vpxor %ymm9, %ymm9, %ymm9
    vpxor %ymm10, %ymm10, %ymm10
    vpxor %ymm11, %ymm11, %ymm11
    vpxor %ymm12, %ymm12, %ymm12
    vpxor %ymm13, %ymm13, %ymm13
    vpxor %ymm14, %ymm14, %ymm14
#if defined(_WIN64)
    vmovdqu 16(%rsp), %xmm6
    movq $0, 16(%rsp)
    movq $0, 24(%rsp)
    vmovdqu 32(%rsp), %xmm7
    movq $0, 32(%rsp)
    movq $0, 40(%rsp)
    vmovdqu 48(%rsp), %xmm8
    movq $0, 48(%rsp)
    movq $0, 56(%rsp)
    vmovdqu 64(%rsp), %xmm9
    movq $0, 64(%rsp)
    movq $0, 72(%rsp)
    vmovdqu 80(%rsp), %xmm10
    movq $0, 80(%rsp)
    movq $0, 88(%rsp)
    vmovdqu 96(%rsp), %xmm11
    movq $0, 96(%rsp)
    movq $0, 104(%rsp)
    vmovdqu 112(%rsp), %xmm12
    movq $0, 112(%rsp)
    movq $0, 120(%rsp)
    vmovdqu 128(%rsp), %xmm13
    movq $0, 128(%rsp)
    movq $0, 136(%rsp)
    vmovdqu 144(%rsp), %xmm14
    movq $0, 144(%rsp)
    movq $0, 152(%rsp)
    movq 0(%rsp), %rdi
    movq $0, 0(%rsp)
    movq 8(%rsp), %rsi
    movq $0, 8(%rsp)
    addq $168, %rsp
    xorq %r10, %r10
    xorq %r11, %r11
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
#else
    xorq %r10, %r10
    xorq %r11, %r11
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdi, %rdi
    xorq %rdx, %rdx
    xorq %rsi, %rsi
#endif
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_fht128_decode_avx2)

OHQC_FUNC_START(ohqc_fht128_decode_sse41)
#if defined(_WIN64)
    subq $184, %rsp
    movq %rdi, 0(%rsp)
    movq %rsi, 8(%rsp)
    movdqu %xmm6, 16(%rsp)
    movdqu %xmm7, 32(%rsp)
    movdqu %xmm8, 48(%rsp)
    movdqu %xmm9, 64(%rsp)
    movdqu %xmm10, 80(%rsp)
    movdqu %xmm11, 96(%rsp)
    movdqu %xmm12, 112(%rsp)
    movdqu %xmm13, 128(%rsp)
    movdqu %xmm14, 144(%rsp)
    movdqu %xmm15, 160(%rsp)
    movq %rcx, %rdi
    movq %rdx, %rsi
    movq %r8, %rdx
    movq %r9, %rcx
    movq 224(%rsp), %r8
    movq 232(%rsp), %r9
#endif
    testq %rcx, %rcx
    jz .Lfht41_done
.Lfht41_sym_loop:
    pxor %xmm0, %xmm0
    pxor %xmm1, %xmm1
    pxor %xmm2, %xmm2
    pxor %xmm3, %xmm3
    movdqa 1152(%r9), %xmm12
    movq %r8, %r10
    movq %rdx, %rax
.Lfht41_lo_mdup:
    movq 0(%rax), %xmm8
    punpcklqdq %xmm8, %xmm8
    movdqa %xmm8, %xmm9
    pshufb 1088(%r9), %xmm9
    pand %xmm12, %xmm9
    pcmpeqb %xmm12, %xmm9
    paddb %xmm9, %xmm0
    movdqa %xmm8, %xmm9
    pshufb 1104(%r9), %xmm9
    pand %xmm12, %xmm9
    pcmpeqb %xmm12, %xmm9
    paddb %xmm9, %xmm1
    movdqa %xmm8, %xmm9
    pshufb 1120(%r9), %xmm9
    pand %xmm12, %xmm9
    pcmpeqb %xmm12, %xmm9
    paddb %xmm9, %xmm2
    pshufb 1136(%r9), %xmm8
    pand %xmm12, %xmm8
    pcmpeqb %xmm12, %xmm8
    paddb %xmm8, %xmm3
    addq $16, %rax
    decq %r10
    jnz .Lfht41_lo_mdup
    movd %r8d, %xmm13
    pxor %xmm14, %xmm14
    pshufb %xmm14, %xmm13
    paddb %xmm0, %xmm0
    paddb %xmm13, %xmm0
    paddb %xmm1, %xmm1
    paddb %xmm13, %xmm1
    paddb %xmm2, %xmm2
    paddb %xmm13, %xmm2
    paddb %xmm3, %xmm3
    paddb %xmm13, %xmm3
    movdqa %xmm3, %xmm7
    psrldq $8, %xmm7
    pmovsxbw %xmm7, %xmm7
    pmovsxbw %xmm3, %xmm6
    movdqa %xmm2, %xmm5
    psrldq $8, %xmm5
    pmovsxbw %xmm5, %xmm5
    pmovsxbw %xmm2, %xmm4
    movdqa %xmm1, %xmm3
    psrldq $8, %xmm3
    pmovsxbw %xmm3, %xmm3
    pmovsxbw %xmm1, %xmm2
    movdqa %xmm0, %xmm1
    psrldq $8, %xmm1
    pmovsxbw %xmm1, %xmm1
    pmovsxbw %xmm0, %xmm0
    movdqa %xmm0, %xmm8
    pshufb 0(%r9), %xmm8
    movdqa %xmm0, %xmm9
    pshufb 64(%r9), %xmm9
    pmullw 128(%r9), %xmm9
    paddw %xmm9, %xmm8
    movdqa %xmm8, %xmm9
    pshufb 192(%r9), %xmm8
    pshufb 256(%r9), %xmm9
    pmullw 320(%r9), %xmm9
    paddw %xmm9, %xmm8
    movdqa %xmm8, %xmm9
    pshufd $0x44, %xmm8, %xmm8
    pshufd $0xEE, %xmm9, %xmm9
    pmullw 384(%r9), %xmm9
    paddw %xmm9, %xmm8
    movdqa %xmm8, %xmm0
    movdqa %xmm1, %xmm8
    pshufb 0(%r9), %xmm8
    movdqa %xmm1, %xmm9
    pshufb 64(%r9), %xmm9
    pmullw 128(%r9), %xmm9
    paddw %xmm9, %xmm8
    movdqa %xmm8, %xmm9
    pshufb 192(%r9), %xmm8
    pshufb 256(%r9), %xmm9
    pmullw 320(%r9), %xmm9
    paddw %xmm9, %xmm8
    movdqa %xmm8, %xmm9
    pshufd $0x44, %xmm8, %xmm8
    pshufd $0xEE, %xmm9, %xmm9
    pmullw 384(%r9), %xmm9
    paddw %xmm9, %xmm8
    movdqa %xmm8, %xmm1
    movdqa %xmm2, %xmm8
    pshufb 0(%r9), %xmm8
    movdqa %xmm2, %xmm9
    pshufb 64(%r9), %xmm9
    pmullw 128(%r9), %xmm9
    paddw %xmm9, %xmm8
    movdqa %xmm8, %xmm9
    pshufb 192(%r9), %xmm8
    pshufb 256(%r9), %xmm9
    pmullw 320(%r9), %xmm9
    paddw %xmm9, %xmm8
    movdqa %xmm8, %xmm9
    pshufd $0x44, %xmm8, %xmm8
    pshufd $0xEE, %xmm9, %xmm9
    pmullw 384(%r9), %xmm9
    paddw %xmm9, %xmm8
    movdqa %xmm8, %xmm2
    movdqa %xmm3, %xmm8
    pshufb 0(%r9), %xmm8
    movdqa %xmm3, %xmm9
    pshufb 64(%r9), %xmm9
    pmullw 128(%r9), %xmm9
    paddw %xmm9, %xmm8
    movdqa %xmm8, %xmm9
    pshufb 192(%r9), %xmm8
    pshufb 256(%r9), %xmm9
    pmullw 320(%r9), %xmm9
    paddw %xmm9, %xmm8
    movdqa %xmm8, %xmm9
    pshufd $0x44, %xmm8, %xmm8
    pshufd $0xEE, %xmm9, %xmm9
    pmullw 384(%r9), %xmm9
    paddw %xmm9, %xmm8
    movdqa %xmm8, %xmm3
    movdqa %xmm4, %xmm8
    pshufb 0(%r9), %xmm8
    movdqa %xmm4, %xmm9
    pshufb 64(%r9), %xmm9
    pmullw 128(%r9), %xmm9
    paddw %xmm9, %xmm8
    movdqa %xmm8, %xmm9
    pshufb 192(%r9), %xmm8
    pshufb 256(%r9), %xmm9
    pmullw 320(%r9), %xmm9
    paddw %xmm9, %xmm8
    movdqa %xmm8, %xmm9
    pshufd $0x44, %xmm8, %xmm8
    pshufd $0xEE, %xmm9, %xmm9
    pmullw 384(%r9), %xmm9
    paddw %xmm9, %xmm8
    movdqa %xmm8, %xmm4
    movdqa %xmm5, %xmm8
    pshufb 0(%r9), %xmm8
    movdqa %xmm5, %xmm9
    pshufb 64(%r9), %xmm9
    pmullw 128(%r9), %xmm9
    paddw %xmm9, %xmm8
    movdqa %xmm8, %xmm9
    pshufb 192(%r9), %xmm8
    pshufb 256(%r9), %xmm9
    pmullw 320(%r9), %xmm9
    paddw %xmm9, %xmm8
    movdqa %xmm8, %xmm9
    pshufd $0x44, %xmm8, %xmm8
    pshufd $0xEE, %xmm9, %xmm9
    pmullw 384(%r9), %xmm9
    paddw %xmm9, %xmm8
    movdqa %xmm8, %xmm5
    movdqa %xmm6, %xmm8
    pshufb 0(%r9), %xmm8
    movdqa %xmm6, %xmm9
    pshufb 64(%r9), %xmm9
    pmullw 128(%r9), %xmm9
    paddw %xmm9, %xmm8
    movdqa %xmm8, %xmm9
    pshufb 192(%r9), %xmm8
    pshufb 256(%r9), %xmm9
    pmullw 320(%r9), %xmm9
    paddw %xmm9, %xmm8
    movdqa %xmm8, %xmm9
    pshufd $0x44, %xmm8, %xmm8
    pshufd $0xEE, %xmm9, %xmm9
    pmullw 384(%r9), %xmm9
    paddw %xmm9, %xmm8
    movdqa %xmm8, %xmm6
    movdqa %xmm7, %xmm8
    pshufb 0(%r9), %xmm8
    movdqa %xmm7, %xmm9
    pshufb 64(%r9), %xmm9
    pmullw 128(%r9), %xmm9
    paddw %xmm9, %xmm8
    movdqa %xmm8, %xmm9
    pshufb 192(%r9), %xmm8
    pshufb 256(%r9), %xmm9
    pmullw 320(%r9), %xmm9
    paddw %xmm9, %xmm8
    movdqa %xmm8, %xmm9
    pshufd $0x44, %xmm8, %xmm8
    pshufd $0xEE, %xmm9, %xmm9
    pmullw 384(%r9), %xmm9
    paddw %xmm9, %xmm8
    movdqa %xmm8, %xmm7
    movdqa %xmm0, %xmm8
    paddw %xmm1, %xmm0
    psubw %xmm1, %xmm8
    movdqa %xmm8, %xmm1
    movdqa %xmm2, %xmm8
    paddw %xmm3, %xmm2
    psubw %xmm3, %xmm8
    movdqa %xmm8, %xmm3
    movdqa %xmm4, %xmm8
    paddw %xmm5, %xmm4
    psubw %xmm5, %xmm8
    movdqa %xmm8, %xmm5
    movdqa %xmm6, %xmm8
    paddw %xmm7, %xmm6
    psubw %xmm7, %xmm8
    movdqa %xmm8, %xmm7
    movdqa %xmm0, %xmm8
    paddw %xmm2, %xmm0
    psubw %xmm2, %xmm8
    movdqa %xmm8, %xmm2
    movdqa %xmm1, %xmm8
    paddw %xmm3, %xmm1
    psubw %xmm3, %xmm8
    movdqa %xmm8, %xmm3
    movdqa %xmm4, %xmm8
    paddw %xmm6, %xmm4
    psubw %xmm6, %xmm8
    movdqa %xmm8, %xmm6
    movdqa %xmm5, %xmm8
    paddw %xmm7, %xmm5
    psubw %xmm7, %xmm8
    movdqa %xmm8, %xmm7
    movdqa %xmm0, %xmm8
    paddw %xmm4, %xmm0
    psubw %xmm4, %xmm8
    movdqa %xmm8, %xmm4
    movdqa %xmm1, %xmm8
    paddw %xmm5, %xmm1
    psubw %xmm5, %xmm8
    movdqa %xmm8, %xmm5
    movdqa %xmm2, %xmm8
    paddw %xmm6, %xmm2
    psubw %xmm6, %xmm8
    movdqa %xmm8, %xmm6
    movdqa %xmm3, %xmm8
    paddw %xmm7, %xmm3
    psubw %xmm7, %xmm8
    movdqa %xmm8, %xmm7
    movq %xmm0, %r10
    pextrq $1, %xmm0, %r11
    pxor %xmm8, %xmm8
    pxor %xmm9, %xmm9
    pxor %xmm10, %xmm10
    pxor %xmm11, %xmm11
    movdqa 1152(%r9), %xmm12
    movq %r8, %rax
.Lfht41_hi_mdup:
    movq 8(%rdx), %xmm0
    punpcklqdq %xmm0, %xmm0
    movdqa %xmm0, %xmm13
    pshufb 1088(%r9), %xmm13
    pand %xmm12, %xmm13
    pcmpeqb %xmm12, %xmm13
    paddb %xmm13, %xmm8
    movdqa %xmm0, %xmm13
    pshufb 1104(%r9), %xmm13
    pand %xmm12, %xmm13
    pcmpeqb %xmm12, %xmm13
    paddb %xmm13, %xmm9
    movdqa %xmm0, %xmm13
    pshufb 1120(%r9), %xmm13
    pand %xmm12, %xmm13
    pcmpeqb %xmm12, %xmm13
    paddb %xmm13, %xmm10
    pshufb 1136(%r9), %xmm0
    pand %xmm12, %xmm0
    pcmpeqb %xmm12, %xmm0
    paddb %xmm0, %xmm11
    addq $16, %rdx
    decq %rax
    jnz .Lfht41_hi_mdup
    movd %r8d, %xmm13
    pxor %xmm14, %xmm14
    pshufb %xmm14, %xmm13
    paddb %xmm8, %xmm8
    paddb %xmm13, %xmm8
    paddb %xmm9, %xmm9
    paddb %xmm13, %xmm9
    paddb %xmm10, %xmm10
    paddb %xmm13, %xmm10
    paddb %xmm11, %xmm11
    paddb %xmm13, %xmm11
    movdqa %xmm11, %xmm15
    psrldq $8, %xmm15
    pmovsxbw %xmm15, %xmm15
    pmovsxbw %xmm11, %xmm14
    movdqa %xmm10, %xmm13
    psrldq $8, %xmm13
    pmovsxbw %xmm13, %xmm13
    pmovsxbw %xmm10, %xmm12
    movdqa %xmm9, %xmm11
    psrldq $8, %xmm11
    pmovsxbw %xmm11, %xmm11
    pmovsxbw %xmm9, %xmm10
    movdqa %xmm8, %xmm9
    psrldq $8, %xmm9
    pmovsxbw %xmm9, %xmm9
    pmovsxbw %xmm8, %xmm8
    movdqa %xmm8, %xmm0
    pshufb 0(%r9), %xmm8
    pshufb 64(%r9), %xmm0
    pmullw 128(%r9), %xmm0
    paddw %xmm0, %xmm8
    movdqa %xmm8, %xmm0
    pshufb 192(%r9), %xmm8
    pshufb 256(%r9), %xmm0
    pmullw 320(%r9), %xmm0
    paddw %xmm0, %xmm8
    movdqa %xmm8, %xmm0
    pshufd $0x44, %xmm8, %xmm8
    pshufd $0xEE, %xmm0, %xmm0
    pmullw 384(%r9), %xmm0
    paddw %xmm0, %xmm8
    movdqa %xmm9, %xmm0
    pshufb 0(%r9), %xmm9
    pshufb 64(%r9), %xmm0
    pmullw 128(%r9), %xmm0
    paddw %xmm0, %xmm9
    movdqa %xmm9, %xmm0
    pshufb 192(%r9), %xmm9
    pshufb 256(%r9), %xmm0
    pmullw 320(%r9), %xmm0
    paddw %xmm0, %xmm9
    movdqa %xmm9, %xmm0
    pshufd $0x44, %xmm9, %xmm9
    pshufd $0xEE, %xmm0, %xmm0
    pmullw 384(%r9), %xmm0
    paddw %xmm0, %xmm9
    movdqa %xmm10, %xmm0
    pshufb 0(%r9), %xmm10
    pshufb 64(%r9), %xmm0
    pmullw 128(%r9), %xmm0
    paddw %xmm0, %xmm10
    movdqa %xmm10, %xmm0
    pshufb 192(%r9), %xmm10
    pshufb 256(%r9), %xmm0
    pmullw 320(%r9), %xmm0
    paddw %xmm0, %xmm10
    movdqa %xmm10, %xmm0
    pshufd $0x44, %xmm10, %xmm10
    pshufd $0xEE, %xmm0, %xmm0
    pmullw 384(%r9), %xmm0
    paddw %xmm0, %xmm10
    movdqa %xmm11, %xmm0
    pshufb 0(%r9), %xmm11
    pshufb 64(%r9), %xmm0
    pmullw 128(%r9), %xmm0
    paddw %xmm0, %xmm11
    movdqa %xmm11, %xmm0
    pshufb 192(%r9), %xmm11
    pshufb 256(%r9), %xmm0
    pmullw 320(%r9), %xmm0
    paddw %xmm0, %xmm11
    movdqa %xmm11, %xmm0
    pshufd $0x44, %xmm11, %xmm11
    pshufd $0xEE, %xmm0, %xmm0
    pmullw 384(%r9), %xmm0
    paddw %xmm0, %xmm11
    movdqa %xmm12, %xmm0
    pshufb 0(%r9), %xmm12
    pshufb 64(%r9), %xmm0
    pmullw 128(%r9), %xmm0
    paddw %xmm0, %xmm12
    movdqa %xmm12, %xmm0
    pshufb 192(%r9), %xmm12
    pshufb 256(%r9), %xmm0
    pmullw 320(%r9), %xmm0
    paddw %xmm0, %xmm12
    movdqa %xmm12, %xmm0
    pshufd $0x44, %xmm12, %xmm12
    pshufd $0xEE, %xmm0, %xmm0
    pmullw 384(%r9), %xmm0
    paddw %xmm0, %xmm12
    movdqa %xmm13, %xmm0
    pshufb 0(%r9), %xmm13
    pshufb 64(%r9), %xmm0
    pmullw 128(%r9), %xmm0
    paddw %xmm0, %xmm13
    movdqa %xmm13, %xmm0
    pshufb 192(%r9), %xmm13
    pshufb 256(%r9), %xmm0
    pmullw 320(%r9), %xmm0
    paddw %xmm0, %xmm13
    movdqa %xmm13, %xmm0
    pshufd $0x44, %xmm13, %xmm13
    pshufd $0xEE, %xmm0, %xmm0
    pmullw 384(%r9), %xmm0
    paddw %xmm0, %xmm13
    movdqa %xmm14, %xmm0
    pshufb 0(%r9), %xmm14
    pshufb 64(%r9), %xmm0
    pmullw 128(%r9), %xmm0
    paddw %xmm0, %xmm14
    movdqa %xmm14, %xmm0
    pshufb 192(%r9), %xmm14
    pshufb 256(%r9), %xmm0
    pmullw 320(%r9), %xmm0
    paddw %xmm0, %xmm14
    movdqa %xmm14, %xmm0
    pshufd $0x44, %xmm14, %xmm14
    pshufd $0xEE, %xmm0, %xmm0
    pmullw 384(%r9), %xmm0
    paddw %xmm0, %xmm14
    movdqa %xmm15, %xmm0
    pshufb 0(%r9), %xmm15
    pshufb 64(%r9), %xmm0
    pmullw 128(%r9), %xmm0
    paddw %xmm0, %xmm15
    movdqa %xmm15, %xmm0
    pshufb 192(%r9), %xmm15
    pshufb 256(%r9), %xmm0
    pmullw 320(%r9), %xmm0
    paddw %xmm0, %xmm15
    movdqa %xmm15, %xmm0
    pshufd $0x44, %xmm15, %xmm15
    pshufd $0xEE, %xmm0, %xmm0
    pmullw 384(%r9), %xmm0
    paddw %xmm0, %xmm15
    movdqa %xmm8, %xmm0
    paddw %xmm9, %xmm8
    psubw %xmm9, %xmm0
    movdqa %xmm0, %xmm9
    movdqa %xmm10, %xmm0
    paddw %xmm11, %xmm10
    psubw %xmm11, %xmm0
    movdqa %xmm0, %xmm11
    movdqa %xmm12, %xmm0
    paddw %xmm13, %xmm12
    psubw %xmm13, %xmm0
    movdqa %xmm0, %xmm13
    movdqa %xmm14, %xmm0
    paddw %xmm15, %xmm14
    psubw %xmm15, %xmm0
    movdqa %xmm0, %xmm15
    movdqa %xmm8, %xmm0
    paddw %xmm10, %xmm8
    psubw %xmm10, %xmm0
    movdqa %xmm0, %xmm10
    movdqa %xmm9, %xmm0
    paddw %xmm11, %xmm9
    psubw %xmm11, %xmm0
    movdqa %xmm0, %xmm11
    movdqa %xmm12, %xmm0
    paddw %xmm14, %xmm12
    psubw %xmm14, %xmm0
    movdqa %xmm0, %xmm14
    movdqa %xmm13, %xmm0
    paddw %xmm15, %xmm13
    psubw %xmm15, %xmm0
    movdqa %xmm0, %xmm15
    movdqa %xmm8, %xmm0
    paddw %xmm12, %xmm8
    psubw %xmm12, %xmm0
    movdqa %xmm0, %xmm12
    movdqa %xmm9, %xmm0
    paddw %xmm13, %xmm9
    psubw %xmm13, %xmm0
    movdqa %xmm0, %xmm13
    movdqa %xmm10, %xmm0
    paddw %xmm14, %xmm10
    psubw %xmm14, %xmm0
    movdqa %xmm0, %xmm14
    movdqa %xmm11, %xmm0
    paddw %xmm15, %xmm11
    psubw %xmm15, %xmm0
    movdqa %xmm0, %xmm15

    movq %r10, %xmm0
    pinsrq $1, %r11, %xmm0
    movq %r8, %rax
    shlq $4, %rax
    movq %rdx, %r10
    subq %rax, %r10
    movq 0(%r10), %rax
    movq 8(%r10), %r11
    andl $1, %r11d
    shll $7, %r11d
    orl $1, %r11d
    movl %eax, %r10d
    andl $6, %r10d
    orl %r10d, %r11d
    movl %eax, %r10d
    shrl $1, %r10d
    andl $8, %r10d
    orl %r10d, %r11d
    movl %eax, %r10d
    shrl $4, %r10d
    andl $16, %r10d
    orl %r10d, %r11d
    movl %eax, %r10d
    shrl $11, %r10d
    andl $32, %r10d
    orl %r10d, %r11d
    movq %rax, %r10
    shrq $26, %r10
    andl $64, %r10d
    orl %r10d, %r11d
    andl $1, %eax
    xorl %r10d, %r10d
    subl %eax, %r10d
    andl $0xFF, %r10d
    xorl %r10d, %r11d
    shll $16, %r11d
    orl %r11d, %eax
    shlq $8, %rcx
    orq %r8, %rcx
    shlq $32, %rcx
    orq %rcx, %rax

    movq %xmm1, %r10
    pextrq $1, %xmm1, %r11
    movq %xmm2, %rcx
    pextrq $1, %xmm2, %r8

    movdqa %xmm0, %xmm1
    paddw %xmm8, %xmm0
    psubw %xmm8, %xmm1

    pmovsxwd %xmm0, %xmm8
    movd %eax, %xmm2
    pmovzxwd %xmm2, %xmm2
    pshufd $0x00, %xmm2, %xmm2
    psubd %xmm2, %xmm8
    paddd %xmm8, %xmm2
    psrld $31, %xmm8
    pabsd %xmm2, %xmm2
    pslld $8, %xmm2
    por %xmm2, %xmm8
    por 576(%r9), %xmm8
    movd %eax, %xmm2
    pmovzxwd %xmm2, %xmm2
    pshufd $0x55, %xmm2, %xmm2
    pxor %xmm2, %xmm8

    psrldq $8, %xmm0
    pmovsxwd %xmm0, %xmm0
    movd %eax, %xmm2
    pmovzxwd %xmm2, %xmm2
    pshufd $0x00, %xmm2, %xmm2
    psubd %xmm2, %xmm0
    paddd %xmm0, %xmm2
    psrld $31, %xmm0
    pabsd %xmm2, %xmm2
    pslld $8, %xmm2
    por %xmm2, %xmm0
    por 592(%r9), %xmm0
    movd %eax, %xmm2
    pmovzxwd %xmm2, %xmm2
    pshufd $0x55, %xmm2, %xmm2
    pxor %xmm2, %xmm0

    movdqa %xmm0, %xmm2
    pminud %xmm8, %xmm2
    pmaxud %xmm0, %xmm8
    pshufd $0x4E, %xmm2, %xmm0
    pmaxud %xmm0, %xmm2
    punpcklqdq %xmm8, %xmm2
    pshufd $0xEE, %xmm8, %xmm0
    pmaxud %xmm0, %xmm8
    pminud %xmm2, %xmm0
    pshufd $0x4E, %xmm0, %xmm0
    pmaxud %xmm0, %xmm2
    punpcklqdq %xmm2, %xmm8

    pmovsxwd %xmm1, %xmm0
    movd %eax, %xmm2
    pmovzxwd %xmm2, %xmm2
    pshufd $0x00, %xmm2, %xmm2
    psubd %xmm2, %xmm0
    paddd %xmm0, %xmm2
    psrld $31, %xmm0
    pabsd %xmm2, %xmm2
    pslld $8, %xmm2
    por %xmm2, %xmm0
    por 832(%r9), %xmm0
    movd %eax, %xmm2
    pmovzxwd %xmm2, %xmm2
    pshufd $0x55, %xmm2, %xmm2
    pxor %xmm2, %xmm0

    psrldq $8, %xmm1
    pmovsxwd %xmm1, %xmm1
    movd %eax, %xmm2
    pmovzxwd %xmm2, %xmm2
    pshufd $0x00, %xmm2, %xmm2
    psubd %xmm2, %xmm1
    paddd %xmm1, %xmm2
    psrld $31, %xmm1
    pabsd %xmm2, %xmm2
    pslld $8, %xmm2
    por %xmm2, %xmm1
    por 848(%r9), %xmm1
    movd %eax, %xmm2
    pmovzxwd %xmm2, %xmm2
    pshufd $0x55, %xmm2, %xmm2
    pxor %xmm2, %xmm1

    movdqa %xmm1, %xmm2
    pminud %xmm0, %xmm2
    pmaxud %xmm1, %xmm0
    pshufd $0x4E, %xmm2, %xmm1
    pmaxud %xmm1, %xmm2
    punpcklqdq %xmm0, %xmm2
    pshufd $0xEE, %xmm0, %xmm1
    pmaxud %xmm1, %xmm0
    pminud %xmm2, %xmm1
    pshufd $0x4E, %xmm1, %xmm1
    pmaxud %xmm1, %xmm2
    punpcklqdq %xmm2, %xmm0

    movdqa %xmm8, %xmm1
    pmaxud %xmm0, %xmm8
    pminud %xmm0, %xmm1
    pshufd $0x4E, %xmm8, %xmm0
    pmaxud %xmm1, %xmm0
    pxor %xmm2, %xmm2
    punpcklqdq %xmm2, %xmm8

    movq %rcx, %xmm2
    pinsrq $1, %r8, %xmm2
    movq %xmm0, %rcx
    movq %r10, %xmm1
    pinsrq $1, %r11, %xmm1
    movdqa %xmm1, %xmm0
    paddw %xmm9, %xmm1
    psubw %xmm9, %xmm0
    movq %rcx, %xmm9

    movq %xmm0, %r10
    pextrq $1, %xmm0, %r11
    pextrq $1, %xmm1, %rcx

    pmovsxwd %xmm1, %xmm0
    movd %eax, %xmm1
    pmovzxwd %xmm1, %xmm1
    pshufd $0x00, %xmm1, %xmm1
    psubd %xmm1, %xmm0
    paddd %xmm0, %xmm1
    psrld $31, %xmm0
    pabsd %xmm1, %xmm1
    pslld $8, %xmm1
    por %xmm0, %xmm1
    por 608(%r9), %xmm1
    movd %eax, %xmm0
    pmovzxwd %xmm0, %xmm0
    pshufd $0x55, %xmm0, %xmm0
    pxor %xmm0, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9

    movq %rcx, %xmm0
    pmovsxwd %xmm0, %xmm0
    movd %eax, %xmm1
    pmovzxwd %xmm1, %xmm1
    pshufd $0x00, %xmm1, %xmm1
    psubd %xmm1, %xmm0
    paddd %xmm0, %xmm1
    psrld $31, %xmm0
    pabsd %xmm1, %xmm1
    pslld $8, %xmm1
    por %xmm0, %xmm1
    por 624(%r9), %xmm1
    movd %eax, %xmm0
    pmovzxwd %xmm0, %xmm0
    pshufd $0x55, %xmm0, %xmm0
    pxor %xmm0, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9

    movq %r10, %xmm0
    pmovsxwd %xmm0, %xmm0
    movd %eax, %xmm1
    pmovzxwd %xmm1, %xmm1
    pshufd $0x00, %xmm1, %xmm1
    psubd %xmm1, %xmm0
    paddd %xmm0, %xmm1
    psrld $31, %xmm0
    pabsd %xmm1, %xmm1
    pslld $8, %xmm1
    por %xmm0, %xmm1
    por 864(%r9), %xmm1
    movd %eax, %xmm0
    pmovzxwd %xmm0, %xmm0
    pshufd $0x55, %xmm0, %xmm0
    pxor %xmm0, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9

    movq %r11, %xmm0
    pmovsxwd %xmm0, %xmm0
    movd %eax, %xmm1
    pmovzxwd %xmm1, %xmm1
    pshufd $0x00, %xmm1, %xmm1
    psubd %xmm1, %xmm0
    paddd %xmm0, %xmm1
    psrld $31, %xmm0
    pabsd %xmm1, %xmm1
    pslld $8, %xmm1
    por %xmm0, %xmm1
    por 880(%r9), %xmm1
    movd %eax, %xmm0
    pmovzxwd %xmm0, %xmm0
    pshufd $0x55, %xmm0, %xmm0
    pxor %xmm0, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9

    movq %rax, %rcx
    shrq $32, %rcx
    movl %ecx, %r8d
    andl $0xFF, %r8d
    shrq $8, %rcx

    movdqa %xmm2, %xmm0
    paddw %xmm10, %xmm2
    psubw %xmm10, %xmm0
    movdqa %xmm0, %xmm10
    pmovsxwd %xmm2, %xmm0
    movd %eax, %xmm1
    pmovzxwd %xmm1, %xmm1
    pshufd $0x00, %xmm1, %xmm1
    psubd %xmm1, %xmm0
    paddd %xmm0, %xmm1
    psrld $31, %xmm0
    pabsd %xmm1, %xmm1
    pslld $8, %xmm1
    por %xmm0, %xmm1
    por 640(%r9), %xmm1
    movd %eax, %xmm0
    pmovzxwd %xmm0, %xmm0
    pshufd $0x55, %xmm0, %xmm0
    pxor %xmm0, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9
    psrldq $8, %xmm2
    pmovsxwd %xmm2, %xmm0
    movd %eax, %xmm1
    pmovzxwd %xmm1, %xmm1
    pshufd $0x00, %xmm1, %xmm1
    psubd %xmm1, %xmm0
    paddd %xmm0, %xmm1
    psrld $31, %xmm0
    pabsd %xmm1, %xmm1
    pslld $8, %xmm1
    por %xmm0, %xmm1
    por 656(%r9), %xmm1
    movd %eax, %xmm0
    pmovzxwd %xmm0, %xmm0
    pshufd $0x55, %xmm0, %xmm0
    pxor %xmm0, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9
    pmovsxwd %xmm10, %xmm0
    movd %eax, %xmm1
    pmovzxwd %xmm1, %xmm1
    pshufd $0x00, %xmm1, %xmm1
    psubd %xmm1, %xmm0
    paddd %xmm0, %xmm1
    psrld $31, %xmm0
    pabsd %xmm1, %xmm1
    pslld $8, %xmm1
    por %xmm0, %xmm1
    por 896(%r9), %xmm1
    movd %eax, %xmm0
    pmovzxwd %xmm0, %xmm0
    pshufd $0x55, %xmm0, %xmm0
    pxor %xmm0, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9
    psrldq $8, %xmm10
    pmovsxwd %xmm10, %xmm0
    movd %eax, %xmm1
    pmovzxwd %xmm1, %xmm1
    pshufd $0x00, %xmm1, %xmm1
    psubd %xmm1, %xmm0
    paddd %xmm0, %xmm1
    psrld $31, %xmm0
    pabsd %xmm1, %xmm1
    pslld $8, %xmm1
    por %xmm0, %xmm1
    por 912(%r9), %xmm1
    movd %eax, %xmm0
    pmovzxwd %xmm0, %xmm0
    pshufd $0x55, %xmm0, %xmm0
    pxor %xmm0, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9

    movd %eax, %xmm10
    pmovzxwd %xmm10, %xmm10
    pshufd $0x55, %xmm10, %xmm2
    pshufd $0x00, %xmm10, %xmm10

    movdqa %xmm3, %xmm0
    paddw %xmm11, %xmm3
    psubw %xmm11, %xmm0
    movdqa %xmm0, %xmm11
    pmovsxwd %xmm3, %xmm0
    pabsd %xmm0, %xmm1
    pslld $8, %xmm1
    psubd %xmm10, %xmm0
    psrld $31, %xmm0
    por %xmm0, %xmm1
    por 672(%r9), %xmm1
    pxor %xmm2, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9
    psrldq $8, %xmm3
    pmovsxwd %xmm3, %xmm0
    pabsd %xmm0, %xmm1
    pslld $8, %xmm1
    psubd %xmm10, %xmm0
    psrld $31, %xmm0
    por %xmm0, %xmm1
    por 688(%r9), %xmm1
    pxor %xmm2, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9
    pmovsxwd %xmm11, %xmm0
    pabsd %xmm0, %xmm1
    pslld $8, %xmm1
    psubd %xmm10, %xmm0
    psrld $31, %xmm0
    por %xmm0, %xmm1
    por 928(%r9), %xmm1
    pxor %xmm2, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9
    psrldq $8, %xmm11
    pmovsxwd %xmm11, %xmm0
    pabsd %xmm0, %xmm1
    pslld $8, %xmm1
    psubd %xmm10, %xmm0
    psrld $31, %xmm0
    por %xmm0, %xmm1
    por 944(%r9), %xmm1
    pxor %xmm2, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9

    movdqa %xmm4, %xmm0
    paddw %xmm12, %xmm4
    psubw %xmm12, %xmm0
    movdqa %xmm0, %xmm12
    pmovsxwd %xmm4, %xmm0
    pabsd %xmm0, %xmm1
    pslld $8, %xmm1
    psubd %xmm10, %xmm0
    psrld $31, %xmm0
    por %xmm0, %xmm1
    por 704(%r9), %xmm1
    pxor %xmm2, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9
    psrldq $8, %xmm4
    pmovsxwd %xmm4, %xmm0
    pabsd %xmm0, %xmm1
    pslld $8, %xmm1
    psubd %xmm10, %xmm0
    psrld $31, %xmm0
    por %xmm0, %xmm1
    por 720(%r9), %xmm1
    pxor %xmm2, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9
    pmovsxwd %xmm12, %xmm0
    pabsd %xmm0, %xmm1
    pslld $8, %xmm1
    psubd %xmm10, %xmm0
    psrld $31, %xmm0
    por %xmm0, %xmm1
    por 960(%r9), %xmm1
    pxor %xmm2, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9
    psrldq $8, %xmm12
    pmovsxwd %xmm12, %xmm0
    pabsd %xmm0, %xmm1
    pslld $8, %xmm1
    psubd %xmm10, %xmm0
    psrld $31, %xmm0
    por %xmm0, %xmm1
    por 976(%r9), %xmm1
    pxor %xmm2, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9

    movdqa %xmm5, %xmm0
    paddw %xmm13, %xmm5
    psubw %xmm13, %xmm0
    movdqa %xmm0, %xmm13
    pmovsxwd %xmm5, %xmm0
    pabsd %xmm0, %xmm1
    pslld $8, %xmm1
    psubd %xmm10, %xmm0
    psrld $31, %xmm0
    por %xmm0, %xmm1
    por 736(%r9), %xmm1
    pxor %xmm2, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9
    psrldq $8, %xmm5
    pmovsxwd %xmm5, %xmm0
    pabsd %xmm0, %xmm1
    pslld $8, %xmm1
    psubd %xmm10, %xmm0
    psrld $31, %xmm0
    por %xmm0, %xmm1
    por 752(%r9), %xmm1
    pxor %xmm2, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9
    pmovsxwd %xmm13, %xmm0
    pabsd %xmm0, %xmm1
    pslld $8, %xmm1
    psubd %xmm10, %xmm0
    psrld $31, %xmm0
    por %xmm0, %xmm1
    por 992(%r9), %xmm1
    pxor %xmm2, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9
    psrldq $8, %xmm13
    pmovsxwd %xmm13, %xmm0
    pabsd %xmm0, %xmm1
    pslld $8, %xmm1
    psubd %xmm10, %xmm0
    psrld $31, %xmm0
    por %xmm0, %xmm1
    por 1008(%r9), %xmm1
    pxor %xmm2, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9

    movdqa %xmm6, %xmm0
    paddw %xmm14, %xmm6
    psubw %xmm14, %xmm0
    movdqa %xmm0, %xmm14
    pmovsxwd %xmm6, %xmm0
    pabsd %xmm0, %xmm1
    pslld $8, %xmm1
    psubd %xmm10, %xmm0
    psrld $31, %xmm0
    por %xmm0, %xmm1
    por 768(%r9), %xmm1
    pxor %xmm2, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9
    psrldq $8, %xmm6
    pmovsxwd %xmm6, %xmm0
    pabsd %xmm0, %xmm1
    pslld $8, %xmm1
    psubd %xmm10, %xmm0
    psrld $31, %xmm0
    por %xmm0, %xmm1
    por 784(%r9), %xmm1
    pxor %xmm2, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9
    pmovsxwd %xmm14, %xmm0
    pabsd %xmm0, %xmm1
    pslld $8, %xmm1
    psubd %xmm10, %xmm0
    psrld $31, %xmm0
    por %xmm0, %xmm1
    por 1024(%r9), %xmm1
    pxor %xmm2, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9
    psrldq $8, %xmm14
    pmovsxwd %xmm14, %xmm0
    pabsd %xmm0, %xmm1
    pslld $8, %xmm1
    psubd %xmm10, %xmm0
    psrld $31, %xmm0
    por %xmm0, %xmm1
    por 1040(%r9), %xmm1
    pxor %xmm2, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9

    movdqa %xmm7, %xmm0
    paddw %xmm15, %xmm7
    psubw %xmm15, %xmm0
    movdqa %xmm0, %xmm15
    pmovsxwd %xmm7, %xmm0
    pabsd %xmm0, %xmm1
    pslld $8, %xmm1
    psubd %xmm10, %xmm0
    psrld $31, %xmm0
    por %xmm0, %xmm1
    por 800(%r9), %xmm1
    pxor %xmm2, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9
    psrldq $8, %xmm7
    pmovsxwd %xmm7, %xmm0
    pabsd %xmm0, %xmm1
    pslld $8, %xmm1
    psubd %xmm10, %xmm0
    psrld $31, %xmm0
    por %xmm0, %xmm1
    por 816(%r9), %xmm1
    pxor %xmm2, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9
    pmovsxwd %xmm15, %xmm0
    pabsd %xmm0, %xmm1
    pslld $8, %xmm1
    psubd %xmm10, %xmm0
    psrld $31, %xmm0
    por %xmm0, %xmm1
    por 1056(%r9), %xmm1
    pxor %xmm2, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9
    psrldq $8, %xmm15
    pmovsxwd %xmm15, %xmm0
    pabsd %xmm0, %xmm1
    pslld $8, %xmm1
    psubd %xmm10, %xmm0
    psrld $31, %xmm0
    por %xmm0, %xmm1
    por 1072(%r9), %xmm1
    pxor %xmm2, %xmm1
    movdqa %xmm1, %xmm0
    pminud %xmm8, %xmm0
    pmaxud %xmm1, %xmm8
    pmaxud %xmm0, %xmm9

    pshufd $0x4E, %xmm8, %xmm0
    pshufd $0x4E, %xmm9, %xmm1
    movdqa %xmm8, %xmm2
    pminud %xmm0, %xmm2
    pmaxud %xmm0, %xmm8
    pmaxud %xmm1, %xmm9
    pmaxud %xmm2, %xmm9
    pshufd $0xB1, %xmm8, %xmm0
    pshufd $0xB1, %xmm9, %xmm1
    movdqa %xmm8, %xmm2
    pminud %xmm0, %xmm2
    pmaxud %xmm0, %xmm8
    pmaxud %xmm1, %xmm9
    pmaxud %xmm2, %xmm9

    testq %rsi, %rsi
    jz .Lfht41_skip_margin
    movdqa %xmm8, %xmm0
    movdqa %xmm9, %xmm1
    psrld $8, %xmm0
    psrld $8, %xmm1
    psubd %xmm1, %xmm0
    movd %xmm0, %r10d
    movw %r10w, 0(%rsi)
    addq $2, %rsi
.Lfht41_skip_margin:
    shrl $16, %eax
    andl $0xFF, %eax
    movl %eax, %r10d
    movd %xmm8, %eax
    xorl %r10d, %eax
    movl %eax, %r10d
    notl %eax
    shrl $1, %eax
    andl $0x7F, %eax
    andl $1, %r10d
    shll $7, %r10d
    orl %r10d, %eax
    movb %al, 0(%rdi)
    incq %rdi
    decq %rcx
    jnz .Lfht41_sym_loop
.Lfht41_done:
    pxor %xmm0, %xmm0
    pxor %xmm1, %xmm1
    pxor %xmm2, %xmm2
    pxor %xmm3, %xmm3
    pxor %xmm4, %xmm4
    pxor %xmm5, %xmm5
    pxor %xmm6, %xmm6
    pxor %xmm7, %xmm7
    pxor %xmm8, %xmm8
    pxor %xmm9, %xmm9
    pxor %xmm10, %xmm10
    pxor %xmm11, %xmm11
    pxor %xmm12, %xmm12
    pxor %xmm13, %xmm13
    pxor %xmm14, %xmm14
    pxor %xmm15, %xmm15
#if defined(_WIN64)
    movdqu 16(%rsp), %xmm6
    movq $0, 16(%rsp)
    movq $0, 24(%rsp)
    movdqu 32(%rsp), %xmm7
    movq $0, 32(%rsp)
    movq $0, 40(%rsp)
    movdqu 48(%rsp), %xmm8
    movq $0, 48(%rsp)
    movq $0, 56(%rsp)
    movdqu 64(%rsp), %xmm9
    movq $0, 64(%rsp)
    movq $0, 72(%rsp)
    movdqu 80(%rsp), %xmm10
    movq $0, 80(%rsp)
    movq $0, 88(%rsp)
    movdqu 96(%rsp), %xmm11
    movq $0, 96(%rsp)
    movq $0, 104(%rsp)
    movdqu 112(%rsp), %xmm12
    movq $0, 112(%rsp)
    movq $0, 120(%rsp)
    movdqu 128(%rsp), %xmm13
    movq $0, 128(%rsp)
    movq $0, 136(%rsp)
    movdqu 144(%rsp), %xmm14
    movq $0, 144(%rsp)
    movq $0, 152(%rsp)
    movdqu 160(%rsp), %xmm15
    movq $0, 160(%rsp)
    movq $0, 168(%rsp)
    movq 0(%rsp), %rdi
    movq $0, 0(%rsp)
    movq 8(%rsp), %rsi
    movq $0, 8(%rsp)
    addq $184, %rsp
    xorq %r10, %r10
    xorq %r11, %r11
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
#else
    xorq %r10, %r10
    xorq %r11, %r11
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdi, %rdi
    xorq %rdx, %rdx
    xorq %rsi, %rsi
#endif
    ret
OHQC_FUNC_END(ohqc_fht128_decode_sse41)

.macro OHQC_KECCAK_AVX512_ROUND s0, s1, s2, s3, s4, s5, s6, s7, s8, s9, s10, s11, s12, s13, s14, s15, s16, s17, s18, s19, s20, s21, s22, s23, s24, rc_off
    vpxorq \s5, \s0, %xmm25
    vpternlogq $0x96, \s15, \s10, %xmm25
    vpxorq \s20, %xmm25, %xmm25
    vpxorq \s6, \s1, %xmm26
    vpternlogq $0x96, \s16, \s11, %xmm26
    vpxorq \s21, %xmm26, %xmm26
    vpxorq \s7, \s2, %xmm27
    vpternlogq $0x96, \s17, \s12, %xmm27
    vpxorq \s22, %xmm27, %xmm27
    vpxorq \s8, \s3, %xmm28
    vpternlogq $0x96, \s18, \s13, %xmm28
    vpxorq \s23, %xmm28, %xmm28
    vpxorq \s9, \s4, %xmm29
    vpternlogq $0x96, \s19, \s14, %xmm29
    vpxorq \s24, %xmm29, %xmm29
    vprolq $1, %xmm26, %xmm30
    vpxorq %xmm29, %xmm30, %xmm30
    vpxorq %xmm30, \s0, \s0
    vpxorq %xmm30, \s5, \s5
    vpxorq %xmm30, \s10, \s10
    vpxorq %xmm30, \s15, \s15
    vpxorq %xmm30, \s20, \s20
    vprolq $1, %xmm27, %xmm30
    vpxorq %xmm25, %xmm30, %xmm30
    vpxorq %xmm30, \s1, \s1
    vpxorq %xmm30, \s6, \s6
    vpxorq %xmm30, \s11, \s11
    vpxorq %xmm30, \s16, \s16
    vpxorq %xmm30, \s21, \s21
    vprolq $1, %xmm28, %xmm30
    vpxorq %xmm26, %xmm30, %xmm30
    vpxorq %xmm30, \s2, \s2
    vpxorq %xmm30, \s7, \s7
    vpxorq %xmm30, \s12, \s12
    vpxorq %xmm30, \s17, \s17
    vpxorq %xmm30, \s22, \s22
    vprolq $1, %xmm29, %xmm30
    vpxorq %xmm27, %xmm30, %xmm30
    vpxorq %xmm30, \s3, \s3
    vpxorq %xmm30, \s8, \s8
    vpxorq %xmm30, \s13, \s13
    vpxorq %xmm30, \s18, \s18
    vpxorq %xmm30, \s23, \s23
    vprolq $1, %xmm25, %xmm30
    vpxorq %xmm28, %xmm30, %xmm30
    vpxorq %xmm30, \s4, \s4
    vpxorq %xmm30, \s9, \s9
    vpxorq %xmm30, \s14, \s14
    vpxorq %xmm30, \s19, \s19
    vpxorq %xmm30, \s24, \s24
    vprolq $1, \s1, \s1
    vprolq $62, \s2, \s2
    vprolq $28, \s3, \s3
    vprolq $27, \s4, \s4
    vprolq $36, \s5, \s5
    vprolq $44, \s6, \s6
    vprolq $6, \s7, \s7
    vprolq $55, \s8, \s8
    vprolq $20, \s9, \s9
    vprolq $3, \s10, \s10
    vprolq $10, \s11, \s11
    vprolq $43, \s12, \s12
    vprolq $25, \s13, \s13
    vprolq $39, \s14, \s14
    vprolq $41, \s15, \s15
    vprolq $45, \s16, \s16
    vprolq $15, \s17, \s17
    vprolq $21, \s18, \s18
    vprolq $8, \s19, \s19
    vprolq $18, \s20, \s20
    vprolq $2, \s21, \s21
    vprolq $61, \s22, \s22
    vprolq $56, \s23, \s23
    vprolq $14, \s24, \s24
    vmovdqa64 \s0, %xmm25
    vmovdqa64 \s6, %xmm26
    vpternlogq $0xD2, \s12, \s6, \s0
    vpternlogq $0xD2, \s18, \s12, \s6
    vpternlogq $0xD2, \s24, \s18, \s12
    vpternlogq $0xD2, %xmm25, \s24, \s18
    vpternlogq $0xD2, %xmm26, %xmm25, \s24
    vmovdqa64 \s3, %xmm25
    vmovdqa64 \s9, %xmm26
    vpternlogq $0xD2, \s10, \s9, \s3
    vpternlogq $0xD2, \s16, \s10, \s9
    vpternlogq $0xD2, \s22, \s16, \s10
    vpternlogq $0xD2, %xmm25, \s22, \s16
    vpternlogq $0xD2, %xmm26, %xmm25, \s22
    vmovdqa64 \s1, %xmm25
    vmovdqa64 \s7, %xmm26
    vpternlogq $0xD2, \s13, \s7, \s1
    vpternlogq $0xD2, \s19, \s13, \s7
    vpternlogq $0xD2, \s20, \s19, \s13
    vpternlogq $0xD2, %xmm25, \s20, \s19
    vpternlogq $0xD2, %xmm26, %xmm25, \s20
    vmovdqa64 \s4, %xmm25
    vmovdqa64 \s5, %xmm26
    vpternlogq $0xD2, \s11, \s5, \s4
    vpternlogq $0xD2, \s17, \s11, \s5
    vpternlogq $0xD2, \s23, \s17, \s11
    vpternlogq $0xD2, %xmm25, \s23, \s17
    vpternlogq $0xD2, %xmm26, %xmm25, \s23
    vmovdqa64 \s2, %xmm25
    vmovdqa64 \s8, %xmm26
    vpternlogq $0xD2, \s14, \s8, \s2
    vpternlogq $0xD2, \s15, \s14, \s8
    vpternlogq $0xD2, \s21, \s15, \s14
    vpternlogq $0xD2, %xmm25, \s21, \s15
    vpternlogq $0xD2, %xmm26, %xmm25, \s21
    vmovq \rc_off(%rdx), %xmm30
    vpxorq %xmm30, \s0, \s0
.endm

OHQC_FUNC_START(ohqc_keccak_f1600_avx512)
#if !defined(_WIN64)
    movq %rdi, %rcx
    movq %rsi, %rdx
#else
    subq $168, %rsp
    vmovdqu %xmm6, 0(%rsp)
    vmovdqu %xmm7, 16(%rsp)
    vmovdqu %xmm8, 32(%rsp)
    vmovdqu %xmm9, 48(%rsp)
    vmovdqu %xmm10, 64(%rsp)
    vmovdqu %xmm11, 80(%rsp)
    vmovdqu %xmm12, 96(%rsp)
    vmovdqu %xmm13, 112(%rsp)
    vmovdqu %xmm14, 128(%rsp)
    vmovdqu %xmm15, 144(%rsp)
#endif
    vmovq 0(%rcx), %xmm0
    vmovq 8(%rcx), %xmm1
    vmovq 16(%rcx), %xmm2
    vmovq 24(%rcx), %xmm3
    vmovq 32(%rcx), %xmm4
    vmovq 40(%rcx), %xmm5
    vmovq 48(%rcx), %xmm6
    vmovq 56(%rcx), %xmm7
    vmovq 64(%rcx), %xmm8
    vmovq 72(%rcx), %xmm9
    vmovq 80(%rcx), %xmm10
    vmovq 88(%rcx), %xmm11
    vmovq 96(%rcx), %xmm12
    vmovq 104(%rcx), %xmm13
    vmovq 112(%rcx), %xmm14
    vmovq 120(%rcx), %xmm15
    vmovq 128(%rcx), %xmm16
    vmovq 136(%rcx), %xmm17
    vmovq 144(%rcx), %xmm18
    vmovq 152(%rcx), %xmm19
    vmovq 160(%rcx), %xmm20
    vmovq 168(%rcx), %xmm21
    vmovq 176(%rcx), %xmm22
    vmovq 184(%rcx), %xmm23
    vmovq 192(%rcx), %xmm24
    OHQC_KECCAK_AVX512_ROUND %xmm0, %xmm1, %xmm2, %xmm3, %xmm4, %xmm5, %xmm6, %xmm7, %xmm8, %xmm9, %xmm10, %xmm11, %xmm12, %xmm13, %xmm14, %xmm15, %xmm16, %xmm17, %xmm18, %xmm19, %xmm20, %xmm21, %xmm22, %xmm23, %xmm24, 0
    OHQC_KECCAK_AVX512_ROUND %xmm0, %xmm6, %xmm12, %xmm18, %xmm24, %xmm3, %xmm9, %xmm10, %xmm16, %xmm22, %xmm1, %xmm7, %xmm13, %xmm19, %xmm20, %xmm4, %xmm5, %xmm11, %xmm17, %xmm23, %xmm2, %xmm8, %xmm14, %xmm15, %xmm21, 8
    OHQC_KECCAK_AVX512_ROUND %xmm0, %xmm9, %xmm13, %xmm17, %xmm21, %xmm18, %xmm22, %xmm1, %xmm5, %xmm14, %xmm6, %xmm10, %xmm19, %xmm23, %xmm2, %xmm24, %xmm3, %xmm7, %xmm11, %xmm15, %xmm12, %xmm16, %xmm20, %xmm4, %xmm8, 16
    OHQC_KECCAK_AVX512_ROUND %xmm0, %xmm22, %xmm19, %xmm11, %xmm8, %xmm17, %xmm14, %xmm6, %xmm3, %xmm20, %xmm9, %xmm1, %xmm23, %xmm15, %xmm12, %xmm21, %xmm18, %xmm10, %xmm7, %xmm4, %xmm13, %xmm5, %xmm2, %xmm24, %xmm16, 24
    OHQC_KECCAK_AVX512_ROUND %xmm0, %xmm14, %xmm23, %xmm7, %xmm16, %xmm11, %xmm20, %xmm9, %xmm18, %xmm2, %xmm22, %xmm6, %xmm15, %xmm4, %xmm13, %xmm8, %xmm17, %xmm1, %xmm10, %xmm24, %xmm19, %xmm3, %xmm12, %xmm21, %xmm5, 32
    OHQC_KECCAK_AVX512_ROUND %xmm0, %xmm20, %xmm15, %xmm10, %xmm5, %xmm7, %xmm2, %xmm22, %xmm17, %xmm12, %xmm14, %xmm9, %xmm4, %xmm24, %xmm19, %xmm16, %xmm11, %xmm6, %xmm1, %xmm21, %xmm23, %xmm18, %xmm13, %xmm8, %xmm3, 40
    OHQC_KECCAK_AVX512_ROUND %xmm0, %xmm2, %xmm4, %xmm1, %xmm3, %xmm10, %xmm12, %xmm14, %xmm11, %xmm13, %xmm20, %xmm22, %xmm24, %xmm21, %xmm23, %xmm5, %xmm7, %xmm9, %xmm6, %xmm8, %xmm15, %xmm17, %xmm19, %xmm16, %xmm18, 48
    OHQC_KECCAK_AVX512_ROUND %xmm0, %xmm12, %xmm24, %xmm6, %xmm18, %xmm1, %xmm13, %xmm20, %xmm7, %xmm19, %xmm2, %xmm14, %xmm21, %xmm8, %xmm15, %xmm3, %xmm10, %xmm22, %xmm9, %xmm16, %xmm4, %xmm11, %xmm23, %xmm5, %xmm17, 56
    OHQC_KECCAK_AVX512_ROUND %xmm0, %xmm13, %xmm21, %xmm9, %xmm17, %xmm6, %xmm19, %xmm2, %xmm10, %xmm23, %xmm12, %xmm20, %xmm8, %xmm16, %xmm4, %xmm18, %xmm1, %xmm14, %xmm22, %xmm5, %xmm24, %xmm7, %xmm15, %xmm3, %xmm11, 64
    OHQC_KECCAK_AVX512_ROUND %xmm0, %xmm19, %xmm8, %xmm22, %xmm11, %xmm9, %xmm23, %xmm12, %xmm1, %xmm15, %xmm13, %xmm2, %xmm16, %xmm5, %xmm24, %xmm17, %xmm6, %xmm20, %xmm14, %xmm3, %xmm21, %xmm10, %xmm4, %xmm18, %xmm7, 72
    OHQC_KECCAK_AVX512_ROUND %xmm0, %xmm23, %xmm16, %xmm14, %xmm7, %xmm22, %xmm15, %xmm13, %xmm6, %xmm4, %xmm19, %xmm12, %xmm5, %xmm3, %xmm21, %xmm11, %xmm9, %xmm2, %xmm20, %xmm18, %xmm8, %xmm1, %xmm24, %xmm17, %xmm10, 80
    OHQC_KECCAK_AVX512_ROUND %xmm0, %xmm15, %xmm5, %xmm20, %xmm10, %xmm14, %xmm4, %xmm19, %xmm9, %xmm24, %xmm23, %xmm13, %xmm3, %xmm18, %xmm8, %xmm7, %xmm22, %xmm12, %xmm2, %xmm17, %xmm16, %xmm6, %xmm21, %xmm11, %xmm1, 88
    OHQC_KECCAK_AVX512_ROUND %xmm0, %xmm4, %xmm3, %xmm2, %xmm1, %xmm20, %xmm24, %xmm23, %xmm22, %xmm21, %xmm15, %xmm19, %xmm18, %xmm17, %xmm16, %xmm10, %xmm14, %xmm13, %xmm12, %xmm11, %xmm5, %xmm9, %xmm8, %xmm7, %xmm6, 96
    OHQC_KECCAK_AVX512_ROUND %xmm0, %xmm24, %xmm18, %xmm12, %xmm6, %xmm2, %xmm21, %xmm15, %xmm14, %xmm8, %xmm4, %xmm23, %xmm17, %xmm11, %xmm5, %xmm1, %xmm20, %xmm19, %xmm13, %xmm7, %xmm3, %xmm22, %xmm16, %xmm10, %xmm9, 104
    OHQC_KECCAK_AVX512_ROUND %xmm0, %xmm21, %xmm17, %xmm13, %xmm9, %xmm12, %xmm8, %xmm4, %xmm20, %xmm16, %xmm24, %xmm15, %xmm11, %xmm7, %xmm3, %xmm6, %xmm2, %xmm23, %xmm19, %xmm10, %xmm18, %xmm14, %xmm5, %xmm1, %xmm22, 112
    OHQC_KECCAK_AVX512_ROUND %xmm0, %xmm8, %xmm11, %xmm19, %xmm22, %xmm13, %xmm16, %xmm24, %xmm2, %xmm5, %xmm21, %xmm4, %xmm7, %xmm10, %xmm18, %xmm9, %xmm12, %xmm15, %xmm23, %xmm1, %xmm17, %xmm20, %xmm3, %xmm6, %xmm14, 120
    OHQC_KECCAK_AVX512_ROUND %xmm0, %xmm16, %xmm7, %xmm23, %xmm14, %xmm19, %xmm5, %xmm21, %xmm12, %xmm3, %xmm8, %xmm24, %xmm10, %xmm1, %xmm17, %xmm22, %xmm13, %xmm4, %xmm15, %xmm6, %xmm11, %xmm2, %xmm18, %xmm9, %xmm20, 128
    OHQC_KECCAK_AVX512_ROUND %xmm0, %xmm5, %xmm10, %xmm15, %xmm20, %xmm23, %xmm3, %xmm8, %xmm13, %xmm18, %xmm16, %xmm21, %xmm1, %xmm6, %xmm11, %xmm14, %xmm19, %xmm24, %xmm4, %xmm9, %xmm7, %xmm12, %xmm17, %xmm22, %xmm2, 136
    OHQC_KECCAK_AVX512_ROUND %xmm0, %xmm3, %xmm1, %xmm4, %xmm2, %xmm15, %xmm18, %xmm16, %xmm19, %xmm17, %xmm5, %xmm8, %xmm6, %xmm9, %xmm7, %xmm20, %xmm23, %xmm21, %xmm24, %xmm22, %xmm10, %xmm13, %xmm11, %xmm14, %xmm12, 144
    OHQC_KECCAK_AVX512_ROUND %xmm0, %xmm18, %xmm6, %xmm24, %xmm12, %xmm4, %xmm17, %xmm5, %xmm23, %xmm11, %xmm3, %xmm16, %xmm9, %xmm22, %xmm10, %xmm2, %xmm15, %xmm8, %xmm21, %xmm14, %xmm1, %xmm19, %xmm7, %xmm20, %xmm13, 152
    OHQC_KECCAK_AVX512_ROUND %xmm0, %xmm17, %xmm9, %xmm21, %xmm13, %xmm24, %xmm11, %xmm3, %xmm15, %xmm7, %xmm18, %xmm5, %xmm22, %xmm14, %xmm1, %xmm12, %xmm4, %xmm16, %xmm8, %xmm20, %xmm6, %xmm23, %xmm10, %xmm2, %xmm19, 160
    OHQC_KECCAK_AVX512_ROUND %xmm0, %xmm11, %xmm22, %xmm8, %xmm19, %xmm21, %xmm7, %xmm18, %xmm4, %xmm10, %xmm17, %xmm3, %xmm14, %xmm20, %xmm6, %xmm13, %xmm24, %xmm5, %xmm16, %xmm2, %xmm9, %xmm15, %xmm1, %xmm12, %xmm23, 168
    OHQC_KECCAK_AVX512_ROUND %xmm0, %xmm7, %xmm14, %xmm16, %xmm23, %xmm8, %xmm10, %xmm17, %xmm24, %xmm1, %xmm11, %xmm18, %xmm20, %xmm2, %xmm9, %xmm19, %xmm21, %xmm3, %xmm5, %xmm12, %xmm22, %xmm4, %xmm6, %xmm13, %xmm15, 176
    OHQC_KECCAK_AVX512_ROUND %xmm0, %xmm10, %xmm20, %xmm5, %xmm15, %xmm16, %xmm1, %xmm11, %xmm21, %xmm6, %xmm7, %xmm17, %xmm2, %xmm12, %xmm22, %xmm23, %xmm8, %xmm18, %xmm3, %xmm13, %xmm14, %xmm24, %xmm9, %xmm19, %xmm4, 184
    vmovq %xmm0, 0(%rcx)
    vmovq %xmm1, 8(%rcx)
    vmovq %xmm2, 16(%rcx)
    vmovq %xmm3, 24(%rcx)
    vmovq %xmm4, 32(%rcx)
    vmovq %xmm5, 40(%rcx)
    vmovq %xmm6, 48(%rcx)
    vmovq %xmm7, 56(%rcx)
    vmovq %xmm8, 64(%rcx)
    vmovq %xmm9, 72(%rcx)
    vmovq %xmm10, 80(%rcx)
    vmovq %xmm11, 88(%rcx)
    vmovq %xmm12, 96(%rcx)
    vmovq %xmm13, 104(%rcx)
    vmovq %xmm14, 112(%rcx)
    vmovq %xmm15, 120(%rcx)
    vmovq %xmm16, 128(%rcx)
    vmovq %xmm17, 136(%rcx)
    vmovq %xmm18, 144(%rcx)
    vmovq %xmm19, 152(%rcx)
    vmovq %xmm20, 160(%rcx)
    vmovq %xmm21, 168(%rcx)
    vmovq %xmm22, 176(%rcx)
    vmovq %xmm23, 184(%rcx)
    vmovq %xmm24, 192(%rcx)
    vpxord %xmm0, %xmm0, %xmm0
    vpxord %xmm1, %xmm1, %xmm1
    vpxord %xmm2, %xmm2, %xmm2
    vpxord %xmm3, %xmm3, %xmm3
    vpxord %xmm4, %xmm4, %xmm4
    vpxord %xmm5, %xmm5, %xmm5
    vpxord %xmm6, %xmm6, %xmm6
    vpxord %xmm7, %xmm7, %xmm7
    vpxord %xmm8, %xmm8, %xmm8
    vpxord %xmm9, %xmm9, %xmm9
    vpxord %xmm10, %xmm10, %xmm10
    vpxord %xmm11, %xmm11, %xmm11
    vpxord %xmm12, %xmm12, %xmm12
    vpxord %xmm13, %xmm13, %xmm13
    vpxord %xmm14, %xmm14, %xmm14
    vpxord %xmm15, %xmm15, %xmm15
    vpxord %xmm16, %xmm16, %xmm16
    vpxord %xmm17, %xmm17, %xmm17
    vpxord %xmm18, %xmm18, %xmm18
    vpxord %xmm19, %xmm19, %xmm19
    vpxord %xmm20, %xmm20, %xmm20
    vpxord %xmm21, %xmm21, %xmm21
    vpxord %xmm22, %xmm22, %xmm22
    vpxord %xmm23, %xmm23, %xmm23
    vpxord %xmm24, %xmm24, %xmm24
    vpxord %xmm25, %xmm25, %xmm25
    vpxord %xmm26, %xmm26, %xmm26
    vpxord %xmm27, %xmm27, %xmm27
    vpxord %xmm28, %xmm28, %xmm28
    vpxord %xmm29, %xmm29, %xmm29
    vpxord %xmm30, %xmm30, %xmm30
#if defined(_WIN64)
    vmovdqu 0(%rsp), %xmm6
    movq $0, 0(%rsp)
    movq $0, 8(%rsp)
    vmovdqu 16(%rsp), %xmm7
    movq $0, 16(%rsp)
    movq $0, 24(%rsp)
    vmovdqu 32(%rsp), %xmm8
    movq $0, 32(%rsp)
    movq $0, 40(%rsp)
    vmovdqu 48(%rsp), %xmm9
    movq $0, 48(%rsp)
    movq $0, 56(%rsp)
    vmovdqu 64(%rsp), %xmm10
    movq $0, 64(%rsp)
    movq $0, 72(%rsp)
    vmovdqu 80(%rsp), %xmm11
    movq $0, 80(%rsp)
    movq $0, 88(%rsp)
    vmovdqu 96(%rsp), %xmm12
    movq $0, 96(%rsp)
    movq $0, 104(%rsp)
    vmovdqu 112(%rsp), %xmm13
    movq $0, 112(%rsp)
    movq $0, 120(%rsp)
    vmovdqu 128(%rsp), %xmm14
    movq $0, 128(%rsp)
    movq $0, 136(%rsp)
    vmovdqu 144(%rsp), %xmm15
    movq $0, 144(%rsp)
    movq $0, 152(%rsp)
    addq $168, %rsp
#else
    xorq %rdi, %rdi
    xorq %rsi, %rsi
#endif
    xorq %rcx, %rcx
    xorq %rdx, %rdx
    vzeroupper
    ret
OHQC_FUNC_END(ohqc_keccak_f1600_avx512)

OHQC_FUNC_START(ohqc_keccak_f1600_avx2)
#if defined(_WIN64)
    subq $24, %rsp
    movq %rdi, 0(%rsp)
    movq %rsi, 8(%rsp)
    movq %rcx, %rdi
    movq %rdx, %rsi
#endif
    movq $24, %r8
.Lohqc_keccak_f1600_avx2_loop:
    movq 0(%rdi), %r9
    xorq 40(%rdi), %r9
    xorq 80(%rdi), %r9
    xorq 120(%rdi), %r9
    xorq 160(%rdi), %r9
    movq 8(%rdi), %r10
    xorq 48(%rdi), %r10
    xorq 88(%rdi), %r10
    xorq 128(%rdi), %r10
    xorq 168(%rdi), %r10
    movq 16(%rdi), %r11
    xorq 56(%rdi), %r11
    xorq 96(%rdi), %r11
    xorq 136(%rdi), %r11
    xorq 176(%rdi), %r11
    movq 24(%rdi), %rax
    xorq 64(%rdi), %rax
    xorq 104(%rdi), %rax
    xorq 144(%rdi), %rax
    xorq 184(%rdi), %rax
    movq 32(%rdi), %rcx
    xorq 72(%rdi), %rcx
    xorq 112(%rdi), %rcx
    xorq 152(%rdi), %rcx
    xorq 192(%rdi), %rcx
    movq %r10, %rdx
    rolq $1, %rdx
    xorq %rcx, %rdx
    xorq %rdx, 0(%rdi)
    xorq %rdx, 40(%rdi)
    xorq %rdx, 80(%rdi)
    xorq %rdx, 120(%rdi)
    xorq %rdx, 160(%rdi)
    movq %r11, %rdx
    rolq $1, %rdx
    xorq %r9, %rdx
    xorq %rdx, 8(%rdi)
    xorq %rdx, 48(%rdi)
    xorq %rdx, 88(%rdi)
    xorq %rdx, 128(%rdi)
    xorq %rdx, 168(%rdi)
    movq %rax, %rdx
    rolq $1, %rdx
    xorq %r10, %rdx
    xorq %rdx, 16(%rdi)
    xorq %rdx, 56(%rdi)
    xorq %rdx, 96(%rdi)
    xorq %rdx, 136(%rdi)
    xorq %rdx, 176(%rdi)
    movq %rcx, %rdx
    rolq $1, %rdx
    xorq %r11, %rdx
    xorq %rdx, 24(%rdi)
    xorq %rdx, 64(%rdi)
    xorq %rdx, 104(%rdi)
    xorq %rdx, 144(%rdi)
    xorq %rdx, 184(%rdi)
    movq %r9, %rdx
    rolq $1, %rdx
    xorq %rax, %rdx
    xorq %rdx, 32(%rdi)
    xorq %rdx, 72(%rdi)
    xorq %rdx, 112(%rdi)
    xorq %rdx, 152(%rdi)
    xorq %rdx, 192(%rdi)
    movq 8(%rdi), %r9
    rolq $1, %r9
    movq 48(%rdi), %r10
    rolq $44, %r10
    movq %r10, 8(%rdi)
    movq 72(%rdi), %r10
    rolq $20, %r10
    movq %r10, 48(%rdi)
    movq 176(%rdi), %r10
    rolq $61, %r10
    movq %r10, 72(%rdi)
    movq 112(%rdi), %r10
    rolq $39, %r10
    movq %r10, 176(%rdi)
    movq 160(%rdi), %r10
    rolq $18, %r10
    movq %r10, 112(%rdi)
    movq 16(%rdi), %r10
    rolq $62, %r10
    movq %r10, 160(%rdi)
    movq 96(%rdi), %r10
    rolq $43, %r10
    movq %r10, 16(%rdi)
    movq 104(%rdi), %r10
    rolq $25, %r10
    movq %r10, 96(%rdi)
    movq 152(%rdi), %r10
    rolq $8, %r10
    movq %r10, 104(%rdi)
    movq 184(%rdi), %r10
    rolq $56, %r10
    movq %r10, 152(%rdi)
    movq 120(%rdi), %r10
    rolq $41, %r10
    movq %r10, 184(%rdi)
    movq 32(%rdi), %r10
    rolq $27, %r10
    movq %r10, 120(%rdi)
    movq 192(%rdi), %r10
    rolq $14, %r10
    movq %r10, 32(%rdi)
    movq 168(%rdi), %r10
    rolq $2, %r10
    movq %r10, 192(%rdi)
    movq 64(%rdi), %r10
    rolq $55, %r10
    movq %r10, 168(%rdi)
    movq 128(%rdi), %r10
    rolq $45, %r10
    movq %r10, 64(%rdi)
    movq 40(%rdi), %r10
    rolq $36, %r10
    movq %r10, 128(%rdi)
    movq 24(%rdi), %r10
    rolq $28, %r10
    movq %r10, 40(%rdi)
    movq 144(%rdi), %r10
    rolq $21, %r10
    movq %r10, 24(%rdi)
    movq 136(%rdi), %r10
    rolq $15, %r10
    movq %r10, 144(%rdi)
    movq 88(%rdi), %r10
    rolq $10, %r10
    movq %r10, 136(%rdi)
    movq 56(%rdi), %r10
    rolq $6, %r10
    movq %r10, 88(%rdi)
    movq 80(%rdi), %r10
    rolq $3, %r10
    movq %r10, 56(%rdi)
    movq %r9, 80(%rdi)
    movq 0(%rdi), %r9
    movq 8(%rdi), %r10
    movq 16(%rdi), %r11
    movq 24(%rdi), %rax
    movq 32(%rdi), %rcx
    andnq %r11, %r10, %rdx
    xorq %r9, %rdx
    movq %rdx, 0(%rdi)
    andnq %rax, %r11, %rdx
    xorq %r10, %rdx
    movq %rdx, 8(%rdi)
    andnq %rcx, %rax, %rdx
    xorq %r11, %rdx
    movq %rdx, 16(%rdi)
    andnq %r9, %rcx, %rdx
    xorq %rax, %rdx
    movq %rdx, 24(%rdi)
    andnq %r10, %r9, %rdx
    xorq %rcx, %rdx
    movq %rdx, 32(%rdi)
    movq 40(%rdi), %r9
    movq 48(%rdi), %r10
    movq 56(%rdi), %r11
    movq 64(%rdi), %rax
    movq 72(%rdi), %rcx
    andnq %r11, %r10, %rdx
    xorq %r9, %rdx
    movq %rdx, 40(%rdi)
    andnq %rax, %r11, %rdx
    xorq %r10, %rdx
    movq %rdx, 48(%rdi)
    andnq %rcx, %rax, %rdx
    xorq %r11, %rdx
    movq %rdx, 56(%rdi)
    andnq %r9, %rcx, %rdx
    xorq %rax, %rdx
    movq %rdx, 64(%rdi)
    andnq %r10, %r9, %rdx
    xorq %rcx, %rdx
    movq %rdx, 72(%rdi)
    movq 80(%rdi), %r9
    movq 88(%rdi), %r10
    movq 96(%rdi), %r11
    movq 104(%rdi), %rax
    movq 112(%rdi), %rcx
    andnq %r11, %r10, %rdx
    xorq %r9, %rdx
    movq %rdx, 80(%rdi)
    andnq %rax, %r11, %rdx
    xorq %r10, %rdx
    movq %rdx, 88(%rdi)
    andnq %rcx, %rax, %rdx
    xorq %r11, %rdx
    movq %rdx, 96(%rdi)
    andnq %r9, %rcx, %rdx
    xorq %rax, %rdx
    movq %rdx, 104(%rdi)
    andnq %r10, %r9, %rdx
    xorq %rcx, %rdx
    movq %rdx, 112(%rdi)
    movq 120(%rdi), %r9
    movq 128(%rdi), %r10
    movq 136(%rdi), %r11
    movq 144(%rdi), %rax
    movq 152(%rdi), %rcx
    andnq %r11, %r10, %rdx
    xorq %r9, %rdx
    movq %rdx, 120(%rdi)
    andnq %rax, %r11, %rdx
    xorq %r10, %rdx
    movq %rdx, 128(%rdi)
    andnq %rcx, %rax, %rdx
    xorq %r11, %rdx
    movq %rdx, 136(%rdi)
    andnq %r9, %rcx, %rdx
    xorq %rax, %rdx
    movq %rdx, 144(%rdi)
    andnq %r10, %r9, %rdx
    xorq %rcx, %rdx
    movq %rdx, 152(%rdi)
    movq 160(%rdi), %r9
    movq 168(%rdi), %r10
    movq 176(%rdi), %r11
    movq 184(%rdi), %rax
    movq 192(%rdi), %rcx
    andnq %r11, %r10, %rdx
    xorq %r9, %rdx
    movq %rdx, 160(%rdi)
    andnq %rax, %r11, %rdx
    xorq %r10, %rdx
    movq %rdx, 168(%rdi)
    andnq %rcx, %rax, %rdx
    xorq %r11, %rdx
    movq %rdx, 176(%rdi)
    andnq %r9, %rcx, %rdx
    xorq %rax, %rdx
    movq %rdx, 184(%rdi)
    andnq %r10, %r9, %rdx
    xorq %rcx, %rdx
    movq %rdx, 192(%rdi)
    movq 0(%rsi), %rax
    xorq %rax, 0(%rdi)
    addq $8, %rsi
    decq %r8
    jnz .Lohqc_keccak_f1600_avx2_loop
#if defined(_WIN64)
    movq 0(%rsp), %rdi
    movq $0, 0(%rsp)
    movq 8(%rsp), %rsi
    movq $0, 8(%rsp)
    addq $24, %rsp
    xorq %r10, %r10
    xorq %r11, %r11
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
#else
    xorq %r10, %r10
    xorq %r11, %r11
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdi, %rdi
    xorq %rdx, %rdx
    xorq %rsi, %rsi
#endif
    ret
OHQC_FUNC_END(ohqc_keccak_f1600_avx2)

OHQC_FUNC_START(ohqc_keccak_f1600_gpr_amd64)
#if defined(_WIN64)
    subq $24, %rsp
    movq %rdi, 0(%rsp)
    movq %rsi, 8(%rsp)
    movq %rcx, %rdi
    movq %rdx, %rsi
#endif
    movq $24, %r8
.Lohqc_keccak_f1600_gpr_amd64_loop:
    movq 0(%rdi), %r9
    xorq 40(%rdi), %r9
    xorq 80(%rdi), %r9
    xorq 120(%rdi), %r9
    xorq 160(%rdi), %r9
    movq 8(%rdi), %r10
    xorq 48(%rdi), %r10
    xorq 88(%rdi), %r10
    xorq 128(%rdi), %r10
    xorq 168(%rdi), %r10
    movq 16(%rdi), %r11
    xorq 56(%rdi), %r11
    xorq 96(%rdi), %r11
    xorq 136(%rdi), %r11
    xorq 176(%rdi), %r11
    movq 24(%rdi), %rax
    xorq 64(%rdi), %rax
    xorq 104(%rdi), %rax
    xorq 144(%rdi), %rax
    xorq 184(%rdi), %rax
    movq 32(%rdi), %rcx
    xorq 72(%rdi), %rcx
    xorq 112(%rdi), %rcx
    xorq 152(%rdi), %rcx
    xorq 192(%rdi), %rcx
    movq %r10, %rdx
    rolq $1, %rdx
    xorq %rcx, %rdx
    xorq %rdx, 0(%rdi)
    xorq %rdx, 40(%rdi)
    xorq %rdx, 80(%rdi)
    xorq %rdx, 120(%rdi)
    xorq %rdx, 160(%rdi)
    movq %r11, %rdx
    rolq $1, %rdx
    xorq %r9, %rdx
    xorq %rdx, 8(%rdi)
    xorq %rdx, 48(%rdi)
    xorq %rdx, 88(%rdi)
    xorq %rdx, 128(%rdi)
    xorq %rdx, 168(%rdi)
    movq %rax, %rdx
    rolq $1, %rdx
    xorq %r10, %rdx
    xorq %rdx, 16(%rdi)
    xorq %rdx, 56(%rdi)
    xorq %rdx, 96(%rdi)
    xorq %rdx, 136(%rdi)
    xorq %rdx, 176(%rdi)
    movq %rcx, %rdx
    rolq $1, %rdx
    xorq %r11, %rdx
    xorq %rdx, 24(%rdi)
    xorq %rdx, 64(%rdi)
    xorq %rdx, 104(%rdi)
    xorq %rdx, 144(%rdi)
    xorq %rdx, 184(%rdi)
    movq %r9, %rdx
    rolq $1, %rdx
    xorq %rax, %rdx
    xorq %rdx, 32(%rdi)
    xorq %rdx, 72(%rdi)
    xorq %rdx, 112(%rdi)
    xorq %rdx, 152(%rdi)
    xorq %rdx, 192(%rdi)
    movq 8(%rdi), %r9
    rolq $1, %r9
    movq 48(%rdi), %r10
    rolq $44, %r10
    movq %r10, 8(%rdi)
    movq 72(%rdi), %r10
    rolq $20, %r10
    movq %r10, 48(%rdi)
    movq 176(%rdi), %r10
    rolq $61, %r10
    movq %r10, 72(%rdi)
    movq 112(%rdi), %r10
    rolq $39, %r10
    movq %r10, 176(%rdi)
    movq 160(%rdi), %r10
    rolq $18, %r10
    movq %r10, 112(%rdi)
    movq 16(%rdi), %r10
    rolq $62, %r10
    movq %r10, 160(%rdi)
    movq 96(%rdi), %r10
    rolq $43, %r10
    movq %r10, 16(%rdi)
    movq 104(%rdi), %r10
    rolq $25, %r10
    movq %r10, 96(%rdi)
    movq 152(%rdi), %r10
    rolq $8, %r10
    movq %r10, 104(%rdi)
    movq 184(%rdi), %r10
    rolq $56, %r10
    movq %r10, 152(%rdi)
    movq 120(%rdi), %r10
    rolq $41, %r10
    movq %r10, 184(%rdi)
    movq 32(%rdi), %r10
    rolq $27, %r10
    movq %r10, 120(%rdi)
    movq 192(%rdi), %r10
    rolq $14, %r10
    movq %r10, 32(%rdi)
    movq 168(%rdi), %r10
    rolq $2, %r10
    movq %r10, 192(%rdi)
    movq 64(%rdi), %r10
    rolq $55, %r10
    movq %r10, 168(%rdi)
    movq 128(%rdi), %r10
    rolq $45, %r10
    movq %r10, 64(%rdi)
    movq 40(%rdi), %r10
    rolq $36, %r10
    movq %r10, 128(%rdi)
    movq 24(%rdi), %r10
    rolq $28, %r10
    movq %r10, 40(%rdi)
    movq 144(%rdi), %r10
    rolq $21, %r10
    movq %r10, 24(%rdi)
    movq 136(%rdi), %r10
    rolq $15, %r10
    movq %r10, 144(%rdi)
    movq 88(%rdi), %r10
    rolq $10, %r10
    movq %r10, 136(%rdi)
    movq 56(%rdi), %r10
    rolq $6, %r10
    movq %r10, 88(%rdi)
    movq 80(%rdi), %r10
    rolq $3, %r10
    movq %r10, 56(%rdi)
    movq %r9, 80(%rdi)
    movq 0(%rdi), %r9
    movq 8(%rdi), %r10
    movq 16(%rdi), %r11
    movq 24(%rdi), %rax
    movq 32(%rdi), %rcx
    movq %r10, %rdx
    notq %rdx
    andq %r11, %rdx
    xorq %r9, %rdx
    movq %rdx, 0(%rdi)
    movq %r11, %rdx
    notq %rdx
    andq %rax, %rdx
    xorq %r10, %rdx
    movq %rdx, 8(%rdi)
    movq %rax, %rdx
    notq %rdx
    andq %rcx, %rdx
    xorq %r11, %rdx
    movq %rdx, 16(%rdi)
    movq %rcx, %rdx
    notq %rdx
    andq %r9, %rdx
    xorq %rax, %rdx
    movq %rdx, 24(%rdi)
    movq %r9, %rdx
    notq %rdx
    andq %r10, %rdx
    xorq %rcx, %rdx
    movq %rdx, 32(%rdi)
    movq 40(%rdi), %r9
    movq 48(%rdi), %r10
    movq 56(%rdi), %r11
    movq 64(%rdi), %rax
    movq 72(%rdi), %rcx
    movq %r10, %rdx
    notq %rdx
    andq %r11, %rdx
    xorq %r9, %rdx
    movq %rdx, 40(%rdi)
    movq %r11, %rdx
    notq %rdx
    andq %rax, %rdx
    xorq %r10, %rdx
    movq %rdx, 48(%rdi)
    movq %rax, %rdx
    notq %rdx
    andq %rcx, %rdx
    xorq %r11, %rdx
    movq %rdx, 56(%rdi)
    movq %rcx, %rdx
    notq %rdx
    andq %r9, %rdx
    xorq %rax, %rdx
    movq %rdx, 64(%rdi)
    movq %r9, %rdx
    notq %rdx
    andq %r10, %rdx
    xorq %rcx, %rdx
    movq %rdx, 72(%rdi)
    movq 80(%rdi), %r9
    movq 88(%rdi), %r10
    movq 96(%rdi), %r11
    movq 104(%rdi), %rax
    movq 112(%rdi), %rcx
    movq %r10, %rdx
    notq %rdx
    andq %r11, %rdx
    xorq %r9, %rdx
    movq %rdx, 80(%rdi)
    movq %r11, %rdx
    notq %rdx
    andq %rax, %rdx
    xorq %r10, %rdx
    movq %rdx, 88(%rdi)
    movq %rax, %rdx
    notq %rdx
    andq %rcx, %rdx
    xorq %r11, %rdx
    movq %rdx, 96(%rdi)
    movq %rcx, %rdx
    notq %rdx
    andq %r9, %rdx
    xorq %rax, %rdx
    movq %rdx, 104(%rdi)
    movq %r9, %rdx
    notq %rdx
    andq %r10, %rdx
    xorq %rcx, %rdx
    movq %rdx, 112(%rdi)
    movq 120(%rdi), %r9
    movq 128(%rdi), %r10
    movq 136(%rdi), %r11
    movq 144(%rdi), %rax
    movq 152(%rdi), %rcx
    movq %r10, %rdx
    notq %rdx
    andq %r11, %rdx
    xorq %r9, %rdx
    movq %rdx, 120(%rdi)
    movq %r11, %rdx
    notq %rdx
    andq %rax, %rdx
    xorq %r10, %rdx
    movq %rdx, 128(%rdi)
    movq %rax, %rdx
    notq %rdx
    andq %rcx, %rdx
    xorq %r11, %rdx
    movq %rdx, 136(%rdi)
    movq %rcx, %rdx
    notq %rdx
    andq %r9, %rdx
    xorq %rax, %rdx
    movq %rdx, 144(%rdi)
    movq %r9, %rdx
    notq %rdx
    andq %r10, %rdx
    xorq %rcx, %rdx
    movq %rdx, 152(%rdi)
    movq 160(%rdi), %r9
    movq 168(%rdi), %r10
    movq 176(%rdi), %r11
    movq 184(%rdi), %rax
    movq 192(%rdi), %rcx
    movq %r10, %rdx
    notq %rdx
    andq %r11, %rdx
    xorq %r9, %rdx
    movq %rdx, 160(%rdi)
    movq %r11, %rdx
    notq %rdx
    andq %rax, %rdx
    xorq %r10, %rdx
    movq %rdx, 168(%rdi)
    movq %rax, %rdx
    notq %rdx
    andq %rcx, %rdx
    xorq %r11, %rdx
    movq %rdx, 176(%rdi)
    movq %rcx, %rdx
    notq %rdx
    andq %r9, %rdx
    xorq %rax, %rdx
    movq %rdx, 184(%rdi)
    movq %r9, %rdx
    notq %rdx
    andq %r10, %rdx
    xorq %rcx, %rdx
    movq %rdx, 192(%rdi)
    movq 0(%rsi), %rax
    xorq %rax, 0(%rdi)
    addq $8, %rsi
    decq %r8
    jnz .Lohqc_keccak_f1600_gpr_amd64_loop
#if defined(_WIN64)
    movq 0(%rsp), %rdi
    movq $0, 0(%rsp)
    movq 8(%rsp), %rsi
    movq $0, 8(%rsp)
    addq $24, %rsp
    xorq %r10, %r10
    xorq %r11, %r11
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdx, %rdx
#else
    xorq %r10, %r10
    xorq %r11, %r11
    xorq %r8, %r8
    xorq %r9, %r9
    xorq %rax, %rax
    xorq %rcx, %rcx
    xorq %rdi, %rdi
    xorq %rdx, %rdx
    xorq %rsi, %rsi
#endif
    ret
OHQC_FUNC_END(ohqc_keccak_f1600_gpr_amd64)

#endif /* __x86_64__ || _M_X64 */

#if defined(__ELF__)
#if defined(__x86_64__)
.pushsection .note.gnu.property, "a"
.p2align 3
.long 4
.long 16
.long 5
.asciz "GNU"
.long 0xc0000002
.long 4
.long 3
.long 0
.popsection
#endif
.section .note.GNU-stack,"",%progbits
#endif
