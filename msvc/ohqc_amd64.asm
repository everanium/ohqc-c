; Copyright (c) 2026 Andrey Kuvshinov
; SPDX-License-Identifier: Apache-2.0 OR MIT

_RDATA SEGMENT READONLY ALIGN(64) 'CONST'
rs_gfni_consts dq 1AFF5533110F0503h, 5F3513F8A196722Eh
    dq 0F7A49573D84838E1h, 0E5AA66221E0A0602h
    dq 6A26EB5937E45C34h, 5331E6AB9070D9BEh
    dq 4FCC443C140C04F5h, 4CCDB26ED3B868D1h
    dq 0706050403020100h, 0F0E0D0C0B0A0908h
    dq 1716151413121110h, 1F1E1D1C1B1A1918h
    dq 2726252423222120h, 2F2E2D2C2B2A2928h
    dq 3736353433323130h, 3F3E3D3C3B3A3938h
    dq 08090A0B0C0D0E0Fh, 0001020304050607h
    dq 08090A0B0C0D0E0Fh, 0001020304050607h
    dq 08090A0B0C0D0E0Fh, 0001020304050607h
    dq 08090A0B0C0D0E0Fh, 0001020304050607h
    dq 1C246CB4C752F601h, 394BDD7C8497A2FDh
    dq 8F8A8594A7F20D17h, 12365AEE297B8D8Ch
    dq 0A8E33E42C651F30Eh, 45CF4ADE798B8691h
    dq 1B2D7799B0CB46CAh, 0FC1F2163A5F40709h
    dq 0EA256FB1C843C554h, 9BB6C158E82365AFh
    dq 829DBCDF7A8E8980h, 9FBAD564ACEF2A7Eh
    dq 5BED2C749CBFDA75h, 0C35EE23D47C940C0h
    dq 5DE73256FA153F41h, 0FB163A4ED26DB7C2h
rm17_consts dq 0F0F0F0F0F0F0F0Fh, 0F0F0F0F0F0F0F0Fh
    dq 0F0F0F0F0F0F0F0Fh, 0F0F0F0F0F0F0F0Fh
    dq 0706050403020100h, 0F0E0D0C0B0A0908h
    dq 963C5AF066CCAA00h, 963C5AF066CCAA00h
    dq 0FF0000FF00FFFF00h, 00FFFF00FF0000FFh
    dq 0302020102010100h, 0403030203020201h
_RDATA ENDS

.code

PUBLIC ohqc_clmul_batch8x8_avx512
ALIGN 16
ohqc_clmul_batch8x8_avx512 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    mov r10, rcx
    mov rax, r8
    mov r8, rdx
    mov r11, r9
    mov r9, rax
    vpxord zmm30, zmm30, zmm30
    test r11, r11
    jz clmul8_done
clmul8_loop:
    vmovdqu64 zmm0, ZMMWORD PTR [r8]
    vmovdqu64 zmm1, ZMMWORD PTR [r9]
    vpclmulqdq zmm2, zmm0, zmm1, 0
    vpclmulqdq zmm3, zmm0, zmm1, 17
    vpsrldq zmm4, zmm0, 8
    vpxorq zmm4, zmm4, zmm0
    vpsrldq zmm5, zmm1, 8
    vpxorq zmm5, zmm5, zmm1
    vpclmulqdq zmm4, zmm4, zmm5, 0
    vpternlogq zmm4, zmm3, zmm2, 150
    vpslldq zmm5, zmm4, 8
    vpxorq zmm2, zmm2, zmm5
    vpsrldq zmm5, zmm4, 8
    vpxorq zmm3, zmm3, zmm5
    vshufi64x2 zmm16, zmm2, zmm3, 68
    vshufi64x2 zmm16, zmm16, zmm16, 216
    vshufi64x2 zmm17, zmm2, zmm3, 238
    vshufi64x2 zmm17, zmm17, zmm17, 216
    vshufi64x2 zmm18, zmm0, zmm0, 177
    vpxorq zmm18, zmm18, zmm0
    vshufi64x2 zmm19, zmm0, zmm0, 78
    vpxorq zmm19, zmm19, zmm0
    vshufi64x2 zmm18, zmm18, zmm19, 72
    vshufi64x2 zmm19, zmm1, zmm1, 177
    vpxorq zmm19, zmm19, zmm1
    vshufi64x2 zmm20, zmm1, zmm1, 78
    vpxorq zmm20, zmm20, zmm1
    vshufi64x2 zmm19, zmm19, zmm20, 72
    vextracti32x4 xmm0, zmm18, 1
    vpxorq xmm0, xmm0, xmm18
    vextracti32x4 xmm1, zmm19, 1
    vpxorq xmm1, xmm1, xmm19
    vpclmulqdq zmm20, zmm18, zmm19, 0
    vpclmulqdq zmm21, zmm18, zmm19, 17
    vpsrldq zmm4, zmm18, 8
    vpxorq zmm4, zmm4, zmm18
    vpsrldq zmm5, zmm19, 8
    vpxorq zmm5, zmm5, zmm19
    vpclmulqdq zmm4, zmm4, zmm5, 0
    vpternlogq zmm4, zmm21, zmm20, 150
    vpslldq zmm5, zmm4, 8
    vpxorq zmm20, zmm20, zmm5
    vpsrldq zmm5, zmm4, 8
    vpxorq zmm21, zmm21, zmm5
    vpclmulqdq xmm2, xmm0, xmm1, 0
    vpclmulqdq xmm3, xmm0, xmm1, 17
    vpsrldq xmm4, xmm0, 8
    vpxor xmm4, xmm4, xmm0
    vpsrldq xmm5, xmm1, 8
    vpxor xmm5, xmm5, xmm1
    vpclmulqdq xmm4, xmm4, xmm5, 0
    vpternlogq xmm4, xmm3, xmm2, 150
    vpslldq xmm5, xmm4, 8
    vpxor xmm2, xmm2, xmm5
    vpsrldq xmm5, xmm4, 8
    vpxor xmm3, xmm3, xmm5
    vshufi64x2 zmm22, zmm20, zmm21, 238
    vshufi64x2 zmm22, zmm22, zmm22, 216
    vextracti64x4 ymm23, zmm16, 1
    vinserti32x4 ymm24, ymm20, xmm21, 1
    vpternlogq ymm24, ymm23, ymm16, 150
    valignq zmm25, zmm24, zmm30, 6
    vpxorq zmm16, zmm16, zmm25
    vextracti64x4 ymm23, zmm17, 1
    vextracti32x4 xmm24, zmm20, 1
    vextracti32x4 xmm25, zmm21, 1
    vinserti32x4 ymm24, ymm24, xmm25, 1
    vpternlogq ymm24, ymm23, ymm17, 150
    valignq zmm25, zmm24, zmm30, 6
    vpxorq zmm17, zmm17, zmm25
    vextracti64x4 ymm23, zmm22, 1
    vinserti32x4 ymm24, ymm2, xmm3, 1
    vpternlogq ymm24, ymm23, ymm22, 150
    valignq zmm25, zmm24, zmm30, 6
    vpxorq zmm22, zmm22, zmm25
    vpternlogq zmm22, zmm17, zmm16, 150
    valignq zmm23, zmm22, zmm30, 4
    valignq zmm24, zmm30, zmm22, 4
    vpxorq zmm16, zmm16, zmm23
    vpxorq zmm17, zmm17, zmm24
    vmovdqu64 ZMMWORD PTR [r10], zmm16
    vmovdqu64 ZMMWORD PTR [r10 + 64], zmm17
    add r8, 64
    add r9, 64
    add r10, 128
    dec r11
    jnz clmul8_loop
clmul8_done:
    vpxord zmm0, zmm0, zmm0
    vpxord zmm1, zmm1, zmm1
    vpxord zmm2, zmm2, zmm2
    vpxord zmm3, zmm3, zmm3
    vpxord zmm4, zmm4, zmm4
    vpxord zmm5, zmm5, zmm5
    vpxord zmm16, zmm16, zmm16
    vpxord zmm17, zmm17, zmm17
    vpxord zmm18, zmm18, zmm18
    vpxord zmm19, zmm19, zmm19
    vpxord zmm20, zmm20, zmm20
    vpxord zmm21, zmm21, zmm21
    vpxord zmm22, zmm22, zmm22
    vpxord zmm23, zmm23, zmm23
    vpxord zmm24, zmm24, zmm24
    vpxord zmm25, zmm25, zmm25
    vpxord zmm30, zmm30, zmm30
    xor rax, rax
    xor rcx, rcx
    xor rdx, rdx
    xor r8, r8
    xor r9, r9
    xor r10, r10
    xor r11, r11
    vzeroupper
    ret
ohqc_clmul_batch8x8_avx512 ENDP

PUBLIC ohqc_clmul_batch4x4_avx2
ALIGN 16
ohqc_clmul_batch4x4_avx2 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 56
    mov QWORD PTR [rsp + 0], rdi
    mov QWORD PTR [rsp + 8], rsi
    vmovdqu XMMWORD PTR [rsp + 16], xmm6
    vmovdqu XMMWORD PTR [rsp + 32], xmm7
    mov rdi, rcx
    mov rsi, rdx
    mov rdx, r8
    mov rcx, r9
    test rcx, rcx
    jz clmul4_done
clmul4_loop:
    vmovdqu xmm0, XMMWORD PTR [rsi]
    vmovdqu xmm1, XMMWORD PTR [rsi + 16]
    vmovdqu xmm2, XMMWORD PTR [rdx]
    vmovdqu xmm3, XMMWORD PTR [rdx + 16]
    vpclmulqdq xmm4, xmm0, xmm2, 0
    vpclmulqdq xmm5, xmm0, xmm2, 17
    vpsrldq xmm6, xmm0, 8
    vpxor xmm6, xmm6, xmm0
    vpsrldq xmm7, xmm2, 8
    vpxor xmm7, xmm7, xmm2
    vpclmulqdq xmm6, xmm6, xmm7, 0
    vpxor xmm6, xmm6, xmm4
    vpxor xmm6, xmm6, xmm5
    vpslldq xmm7, xmm6, 8
    vpxor xmm4, xmm4, xmm7
    vpsrldq xmm6, xmm6, 8
    vpxor xmm5, xmm5, xmm6
    vinserti128 ymm4, ymm4, xmm5, 1
    vpxor xmm0, xmm0, xmm1
    vpxor xmm2, xmm2, xmm3
    vpclmulqdq xmm5, xmm1, xmm3, 0
    vpclmulqdq xmm6, xmm1, xmm3, 17
    vpsrldq xmm7, xmm1, 8
    vpxor xmm1, xmm7, xmm1
    vpsrldq xmm7, xmm3, 8
    vpxor xmm3, xmm7, xmm3
    vpclmulqdq xmm1, xmm1, xmm3, 0
    vpxor xmm1, xmm1, xmm5
    vpxor xmm1, xmm1, xmm6
    vpslldq xmm7, xmm1, 8
    vpxor xmm5, xmm5, xmm7
    vpsrldq xmm1, xmm1, 8
    vpxor xmm6, xmm6, xmm1
    vinserti128 ymm5, ymm5, xmm6, 1
    vpclmulqdq xmm1, xmm0, xmm2, 0
    vpclmulqdq xmm3, xmm0, xmm2, 17
    vpsrldq xmm6, xmm0, 8
    vpxor xmm0, xmm6, xmm0
    vpsrldq xmm7, xmm2, 8
    vpxor xmm2, xmm7, xmm2
    vpclmulqdq xmm0, xmm0, xmm2, 0
    vpxor xmm0, xmm0, xmm1
    vpxor xmm0, xmm0, xmm3
    vpslldq xmm7, xmm0, 8
    vpxor xmm1, xmm1, xmm7
    vpsrldq xmm0, xmm0, 8
    vpxor xmm3, xmm3, xmm0
    vinserti128 ymm0, ymm1, xmm3, 1
    vpxor ymm0, ymm0, ymm4
    vpxor ymm0, ymm0, ymm5
    vperm2i128 ymm1, ymm0, ymm0, 8
    vperm2i128 ymm2, ymm0, ymm0, 129
    vpxor ymm4, ymm4, ymm1
    vpxor ymm5, ymm5, ymm2
    vmovdqu YMMWORD PTR [rdi], ymm4
    vmovdqu YMMWORD PTR [rdi + 32], ymm5
    add rsi, 32
    add rdx, 32
    add rdi, 64
    dec rcx
    jnz clmul4_loop
clmul4_done:
    vpxor ymm0, ymm0, ymm0
    vpxor ymm1, ymm1, ymm1
    vpxor ymm2, ymm2, ymm2
    vpxor ymm3, ymm3, ymm3
    vpxor ymm4, ymm4, ymm4
    vpxor ymm5, ymm5, ymm5
    vpxor ymm6, ymm6, ymm6
    vpxor ymm7, ymm7, ymm7
    vmovdqu xmm6, XMMWORD PTR [rsp + 16]
    mov QWORD PTR [rsp + 16], 0
    mov QWORD PTR [rsp + 24], 0
    vmovdqu xmm7, XMMWORD PTR [rsp + 32]
    mov QWORD PTR [rsp + 32], 0
    mov QWORD PTR [rsp + 40], 0
    mov rdi, QWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov rsi, QWORD PTR [rsp + 8]
    mov QWORD PTR [rsp + 8], 0
    add rsp, 56
    xor r8, r8
    xor r9, r9
    xor rcx, rcx
    xor rdx, rdx
    vzeroupper
    ret
ohqc_clmul_batch4x4_avx2 ENDP

PUBLIC ohqc_clmul_batch4x4_vpclmul_avx2
ALIGN 16
ohqc_clmul_batch4x4_vpclmul_avx2 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 56
    mov QWORD PTR [rsp + 0], rdi
    mov QWORD PTR [rsp + 8], rsi
    vmovdqu XMMWORD PTR [rsp + 16], xmm6
    vmovdqu XMMWORD PTR [rsp + 32], xmm7
    mov rdi, rcx
    mov rsi, rdx
    mov rdx, r8
    mov rcx, r9
    test rcx, rcx
    jz clmul4vp_done
clmul4vp_loop:
    vmovdqu ymm0, YMMWORD PTR [rsi]
    vmovdqu ymm1, YMMWORD PTR [rdx]
    vpclmulqdq ymm2, ymm0, ymm1, 0
    vpclmulqdq ymm3, ymm0, ymm1, 17
    vpclmulqdq ymm4, ymm0, ymm1, 1
    vpclmulqdq ymm5, ymm0, ymm1, 16
    vpxor ymm4, ymm4, ymm5
    vpslldq ymm5, ymm4, 8
    vpxor ymm2, ymm2, ymm5
    vpsrldq ymm4, ymm4, 8
    vpxor ymm3, ymm3, ymm4
    vperm2i128 ymm6, ymm2, ymm3, 32
    vperm2i128 ymm7, ymm2, ymm3, 49
    vperm2i128 ymm1, ymm1, ymm1, 1
    vpclmulqdq ymm2, ymm0, ymm1, 0
    vpclmulqdq ymm3, ymm0, ymm1, 17
    vpclmulqdq ymm4, ymm0, ymm1, 1
    vpclmulqdq ymm5, ymm0, ymm1, 16
    vpxor ymm4, ymm4, ymm5
    vpslldq ymm5, ymm4, 8
    vpxor ymm2, ymm2, ymm5
    vpsrldq ymm4, ymm4, 8
    vpxor ymm3, ymm3, ymm4
    vperm2i128 ymm4, ymm2, ymm2, 1
    vpxor ymm2, ymm2, ymm4
    vperm2i128 ymm5, ymm3, ymm3, 1
    vpxor ymm3, ymm3, ymm5
    vperm2i128 ymm4, ymm2, ymm2, 8
    vpxor ymm6, ymm6, ymm4
    vperm2i128 ymm5, ymm3, ymm3, 128
    vpxor ymm7, ymm7, ymm5
    vmovdqu YMMWORD PTR [rdi], ymm6
    vmovdqu YMMWORD PTR [rdi + 32], ymm7
    add rsi, 32
    add rdx, 32
    add rdi, 64
    dec rcx
    jnz clmul4vp_loop
clmul4vp_done:
    vpxor ymm0, ymm0, ymm0
    vpxor ymm1, ymm1, ymm1
    vpxor ymm2, ymm2, ymm2
    vpxor ymm3, ymm3, ymm3
    vpxor ymm4, ymm4, ymm4
    vpxor ymm5, ymm5, ymm5
    vpxor ymm6, ymm6, ymm6
    vpxor ymm7, ymm7, ymm7
    vmovdqu xmm6, XMMWORD PTR [rsp + 16]
    mov QWORD PTR [rsp + 16], 0
    mov QWORD PTR [rsp + 24], 0
    vmovdqu xmm7, XMMWORD PTR [rsp + 32]
    mov QWORD PTR [rsp + 32], 0
    mov QWORD PTR [rsp + 40], 0
    mov rdi, QWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov rsi, QWORD PTR [rsp + 8]
    mov QWORD PTR [rsp + 8], 0
    add rsp, 56
    xor r8, r8
    xor r9, r9
    xor rcx, rcx
    xor rdx, rdx
    vzeroupper
    ret
ohqc_clmul_batch4x4_vpclmul_avx2 ENDP

PUBLIC ohqc_clmul_batch2x2_pclmul
ALIGN 16
ohqc_clmul_batch2x2_pclmul PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    mov r10, rcx
    mov rax, r8
    mov r8, rdx
    mov r11, r9
    mov r9, rax
    test r11, r11
    jz clmul2_done
clmul2_loop:
    movdqu xmm0, XMMWORD PTR [r8]
    movdqu xmm1, XMMWORD PTR [r9]
    movdqa xmm2, xmm0
    pclmulqdq xmm2, xmm1, 0
    movdqa xmm3, xmm0
    pclmulqdq xmm3, xmm1, 17
    movdqa xmm4, xmm0
    psrldq xmm4, 8
    pxor xmm4, xmm0
    movdqa xmm5, xmm1
    psrldq xmm5, 8
    pxor xmm5, xmm1
    pclmulqdq xmm4, xmm5, 0
    pxor xmm4, xmm2
    pxor xmm4, xmm3
    movdqa xmm5, xmm4
    pslldq xmm5, 8
    pxor xmm2, xmm5
    psrldq xmm4, 8
    pxor xmm3, xmm4
    movdqu XMMWORD PTR [r10], xmm2
    movdqu XMMWORD PTR [r10 + 16], xmm3
    add r8, 16
    add r9, 16
    add r10, 32
    dec r11
    jnz clmul2_loop
clmul2_done:
    pxor xmm0, xmm0
    pxor xmm1, xmm1
    pxor xmm2, xmm2
    pxor xmm3, xmm3
    pxor xmm4, xmm4
    pxor xmm5, xmm5
    xor rax, rax
    xor rcx, rcx
    xor rdx, rdx
    xor r8, r8
    xor r9, r9
    xor r10, r10
    xor r11, r11
    ret
ohqc_clmul_batch2x2_pclmul ENDP

PUBLIC ohqc_origami_permute512_avx512
ALIGN 16
ohqc_origami_permute512_avx512 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    mov r8, rcx
    mov r9, rdx
    vmovdqu64 zmm0, ZMMWORD PTR [r8]
    vmovdqa64 zmm16, ZMMWORD PTR [r9]
    vmovdqa64 zmm17, ZMMWORD PTR [r9 + 64]
    vmovdqa64 zmm18, ZMMWORD PTR [r9 + 128]
    vmovdqa64 zmm19, ZMMWORD PTR [r9 + 192]
    vmovdqa64 zmm20, ZMMWORD PTR [r9 + 256]
    vmovdqa64 zmm21, ZMMWORD PTR [r9 + 320]
    mov eax, 170
    kmovw k2, eax
    mov eax, 204
    kmovw k3, eax
    mov eax, 240
    kmovw k4, eax
    add r9, 384
    mov r10, 16
origami_avx512_loop:
    vpxorq zmm0, zmm0, ZMMWORD PTR [r9]
    vpmullq zmm1, zmm0, zmm0
    vporq zmm1, zmm1, ZMMWORD PTR [r9 + 64]
    vpaddq zmm0, zmm0, zmm1
    vgf2p8affineqb zmm0, zmm0, zmm16, 0
    vpshufb zmm0, zmm0, zmm17
    vprolvq zmm0, zmm0, zmm18
    vmovdqa64 zmm2, ZMMWORD PTR [r9 + 128]
    vmovdqa64 zmm3, ZMMWORD PTR [r9 + 192]
    vpcmpuq k1, zmm0, zmm2, 1
    vpsubq zmm1, zmm3, zmm0
    vpblendmq zmm0{k1}, zmm0, zmm1
    vpshufd zmm1, zmm0, 78
    vpaddq zmm2, zmm0, zmm1
    vmovdqa64 zmm3, ZMMWORD PTR [r9 + 256]
    vpcmpuq k1, zmm2, zmm3, 1
    vpblendmq zmm0{k1}, zmm0, zmm1
    vpshufd zmm1, zmm0, 78
    vpaddq zmm2, zmm0, zmm1
    vpblendmq zmm0{k2}, zmm2, zmm0
    vpshufd zmm1, zmm0, 68
    vprolvq zmm2, zmm0, zmm19
    vpxorq zmm2, zmm2, zmm1
    vpblendmq zmm0{k2}, zmm0, zmm2
    vpermq zmm1, zmm0, 78
    vpaddq zmm2, zmm0, zmm1
    vpblendmq zmm0{k3}, zmm2, zmm0
    vpermq zmm1, zmm0, 68
    vprolvq zmm2, zmm0, zmm20
    vpxorq zmm2, zmm2, zmm1
    vpblendmq zmm0{k3}, zmm0, zmm2
    vshufi64x2 zmm1, zmm0, zmm0, 78
    vpaddq zmm2, zmm0, zmm1
    vpblendmq zmm0{k4}, zmm2, zmm0
    vshufi64x2 zmm1, zmm0, zmm0, 68
    vprolvq zmm2, zmm0, zmm21
    vpxorq zmm2, zmm2, zmm1
    vpblendmq zmm0{k4}, zmm0, zmm2
    add r9, 320
    dec r10
    jnz origami_avx512_loop
    vmovdqu64 ZMMWORD PTR [r8], zmm0
    kxorw k1, k1, k1
    kxorw k2, k2, k2
    kxorw k3, k3, k3
    kxorw k4, k4, k4
    vpxord zmm0, zmm0, zmm0
    vpxord zmm1, zmm1, zmm1
    vpxord zmm2, zmm2, zmm2
    vpxord zmm3, zmm3, zmm3
    vpxord zmm16, zmm16, zmm16
    vpxord zmm17, zmm17, zmm17
    vpxord zmm18, zmm18, zmm18
    vpxord zmm19, zmm19, zmm19
    vpxord zmm20, zmm20, zmm20
    vpxord zmm21, zmm21, zmm21
    xor rcx, rcx
    xor rdx, rdx
    xor rax, rax
    xor r8, r8
    xor r9, r9
    xor r10, r10
    vzeroupper
    ret
ohqc_origami_permute512_avx512 ENDP

PUBLIC ohqc_origami_permute512_avx2
ALIGN 16
ohqc_origami_permute512_avx2 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 88
    mov QWORD PTR [rsp + 0], rdi
    mov QWORD PTR [rsp + 8], rsi
    vmovdqu XMMWORD PTR [rsp + 16], xmm6
    vmovdqu XMMWORD PTR [rsp + 32], xmm7
    vmovdqu XMMWORD PTR [rsp + 48], xmm8
    vmovdqu XMMWORD PTR [rsp + 64], xmm9
    mov rdi, rcx
    mov rsi, rdx
    vmovdqu ymm0, YMMWORD PTR [rdi]
    vmovdqu ymm1, YMMWORD PTR [rdi + 32]
    vmovdqa ymm6, YMMWORD PTR [rsi]
    vmovdqa ymm7, YMMWORD PTR [rsi + 32]
    vmovdqa ymm8, YMMWORD PTR [rsi + 64]
    vmovdqa ymm9, YMMWORD PTR [rsi + 96]
    lea r8, [rsi + 576]
    mov r9, 16
origami_avx2_loop:
    vpxor ymm0, ymm0, YMMWORD PTR [r8]
    vpmuludq ymm2, ymm0, ymm0
    vpsrlq ymm3, ymm0, 32
    vpmuludq ymm3, ymm0, ymm3
    vpsllq ymm3, ymm3, 33
    vpaddq ymm2, ymm2, ymm3
    vpor ymm2, ymm2, YMMWORD PTR [r8 + 64]
    vpaddq ymm0, ymm0, ymm2
    vpxor ymm1, ymm1, YMMWORD PTR [r8 + 32]
    vpmuludq ymm4, ymm1, ymm1
    vpsrlq ymm5, ymm1, 32
    vpmuludq ymm5, ymm1, ymm5
    vpsllq ymm5, ymm5, 33
    vpaddq ymm4, ymm4, ymm5
    vpor ymm4, ymm4, YMMWORD PTR [r8 + 96]
    vpaddq ymm1, ymm1, ymm4
    vpand ymm2, ymm0, ymm6
    vpsrlw ymm3, ymm0, 4
    vpand ymm3, ymm3, ymm6
    vpshufb ymm2, ymm7, ymm2
    vpsllw ymm2, ymm2, 4
    vpshufb ymm3, ymm7, ymm3
    vpor ymm0, ymm2, ymm3
    vpshufb ymm0, ymm0, ymm8
    vpsllvq ymm2, ymm0, YMMWORD PTR [rsi + 128]
    vpsrlvq ymm3, ymm0, YMMWORD PTR [rsi + 160]
    vpor ymm0, ymm2, ymm3
    vpand ymm4, ymm1, ymm6
    vpsrlw ymm5, ymm1, 4
    vpand ymm5, ymm5, ymm6
    vpshufb ymm4, ymm7, ymm4
    vpsllw ymm4, ymm4, 4
    vpshufb ymm5, ymm7, ymm5
    vpor ymm1, ymm4, ymm5
    vpshufb ymm1, ymm1, ymm8
    vpsllvq ymm4, ymm1, YMMWORD PTR [rsi + 192]
    vpsrlvq ymm5, ymm1, YMMWORD PTR [rsi + 224]
    vpor ymm1, ymm4, ymm5
    vpxor ymm2, ymm0, ymm9
    vpxor ymm3, ymm9, YMMWORD PTR [r8 + 128]
    vpcmpgtq ymm2, ymm3, ymm2
    vmovdqa ymm3, YMMWORD PTR [r8 + 192]
    vpsubq ymm3, ymm3, ymm0
    vpxor ymm3, ymm3, ymm0
    vpand ymm3, ymm3, ymm2
    vpxor ymm0, ymm0, ymm3
    vpxor ymm4, ymm1, ymm9
    vpxor ymm5, ymm9, YMMWORD PTR [r8 + 160]
    vpcmpgtq ymm4, ymm5, ymm4
    vmovdqa ymm5, YMMWORD PTR [r8 + 224]
    vpsubq ymm5, ymm5, ymm1
    vpxor ymm5, ymm5, ymm1
    vpand ymm5, ymm5, ymm4
    vpxor ymm1, ymm1, ymm5
    vpshufd ymm2, ymm0, 78
    vpaddq ymm3, ymm0, ymm2
    vpxor ymm3, ymm3, ymm9
    vpxor ymm4, ymm9, YMMWORD PTR [r8 + 256]
    vpcmpgtq ymm3, ymm4, ymm3
    vpxor ymm2, ymm2, ymm0
    vpand ymm2, ymm2, ymm3
    vpxor ymm0, ymm0, ymm2
    vpshufd ymm4, ymm1, 78
    vpaddq ymm5, ymm1, ymm4
    vpxor ymm5, ymm5, ymm9
    vpxor ymm3, ymm9, YMMWORD PTR [r8 + 256]
    vpcmpgtq ymm5, ymm3, ymm5
    vpxor ymm4, ymm4, ymm1
    vpand ymm4, ymm4, ymm5
    vpxor ymm1, ymm1, ymm4
    vpshufd ymm2, ymm0, 78
    vpaddq ymm2, ymm0, ymm2
    vpblendd ymm0, ymm2, ymm0, 204
    vpshufd ymm2, ymm0, 68
    vpsllvq ymm3, ymm0, YMMWORD PTR [rsi + 256]
    vpsrlvq ymm4, ymm0, YMMWORD PTR [rsi + 288]
    vpor ymm3, ymm3, ymm4
    vpxor ymm3, ymm3, ymm2
    vpblendd ymm0, ymm0, ymm3, 204
    vpshufd ymm2, ymm1, 78
    vpaddq ymm2, ymm1, ymm2
    vpblendd ymm1, ymm2, ymm1, 204
    vpshufd ymm2, ymm1, 68
    vpsllvq ymm3, ymm1, YMMWORD PTR [rsi + 320]
    vpsrlvq ymm4, ymm1, YMMWORD PTR [rsi + 352]
    vpor ymm3, ymm3, ymm4
    vpxor ymm3, ymm3, ymm2
    vpblendd ymm1, ymm1, ymm3, 204
    vpermq ymm2, ymm0, 78
    vpaddq ymm2, ymm0, ymm2
    vpblendd ymm0, ymm2, ymm0, 240
    vpermq ymm2, ymm0, 68
    vpsllvq ymm3, ymm0, YMMWORD PTR [rsi + 384]
    vpsrlvq ymm4, ymm0, YMMWORD PTR [rsi + 416]
    vpor ymm3, ymm3, ymm4
    vpxor ymm3, ymm3, ymm2
    vpblendd ymm0, ymm0, ymm3, 240
    vpermq ymm2, ymm1, 78
    vpaddq ymm2, ymm1, ymm2
    vpblendd ymm1, ymm2, ymm1, 240
    vpermq ymm2, ymm1, 68
    vpsllvq ymm3, ymm1, YMMWORD PTR [rsi + 448]
    vpsrlvq ymm4, ymm1, YMMWORD PTR [rsi + 480]
    vpor ymm3, ymm3, ymm4
    vpxor ymm3, ymm3, ymm2
    vpblendd ymm1, ymm1, ymm3, 240
    vpaddq ymm0, ymm0, ymm1
    vpsllvq ymm2, ymm1, YMMWORD PTR [rsi + 512]
    vpsrlvq ymm3, ymm1, YMMWORD PTR [rsi + 544]
    vpor ymm1, ymm2, ymm3
    vpxor ymm1, ymm1, ymm0
    add r8, 320
    dec r9
    jnz origami_avx2_loop
    vmovdqu YMMWORD PTR [rdi], ymm0
    vmovdqu YMMWORD PTR [rdi + 32], ymm1
    vpxor ymm0, ymm0, ymm0
    vpxor ymm1, ymm1, ymm1
    vpxor ymm2, ymm2, ymm2
    vpxor ymm3, ymm3, ymm3
    vpxor ymm4, ymm4, ymm4
    vpxor ymm5, ymm5, ymm5
    vpxor ymm6, ymm6, ymm6
    vpxor ymm7, ymm7, ymm7
    vpxor ymm8, ymm8, ymm8
    vpxor ymm9, ymm9, ymm9
    vmovdqu xmm6, XMMWORD PTR [rsp + 16]
    mov QWORD PTR [rsp + 16], 0
    mov QWORD PTR [rsp + 24], 0
    vmovdqu xmm7, XMMWORD PTR [rsp + 32]
    mov QWORD PTR [rsp + 32], 0
    mov QWORD PTR [rsp + 40], 0
    vmovdqu xmm8, XMMWORD PTR [rsp + 48]
    mov QWORD PTR [rsp + 48], 0
    mov QWORD PTR [rsp + 56], 0
    vmovdqu xmm9, XMMWORD PTR [rsp + 64]
    mov QWORD PTR [rsp + 64], 0
    mov QWORD PTR [rsp + 72], 0
    mov rdi, QWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov rsi, QWORD PTR [rsp + 8]
    mov QWORD PTR [rsp + 8], 0
    add rsp, 88
    xor r8, r8
    xor r9, r9
    xor rcx, rcx
    xor rdx, rdx
    vzeroupper
    ret
ohqc_origami_permute512_avx2 ENDP

PUBLIC ohqc_origami_permute512_pclmul
ALIGN 16
ohqc_origami_permute512_pclmul PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 56
    mov QWORD PTR [rsp + 0], rdi
    mov QWORD PTR [rsp + 8], rsi
    movdqu XMMWORD PTR [rsp + 16], xmm6
    movdqu XMMWORD PTR [rsp + 32], xmm7
    mov rdi, rcx
    mov rsi, rdx
    movdqa xmm5, XMMWORD PTR [rsi]
    movdqa xmm6, XMMWORD PTR [rsi + 32]
    movdqa xmm7, XMMWORD PTR [rsi + 64]
    lea r8, [rsi + 576]
    mov r9, 16
origami_pclmul_loop:
    mov rax, QWORD PTR [rdi]
    xor rax, QWORD PTR [r8]
    mov rdx, rax
    imul rdx, rdx
    or rdx, QWORD PTR [r8 + 64]
    add rax, rdx
    mov QWORD PTR [rdi], rax
    mov rax, QWORD PTR [rdi + 8]
    xor rax, QWORD PTR [r8 + 8]
    mov rdx, rax
    imul rdx, rdx
    or rdx, QWORD PTR [r8 + 72]
    add rax, rdx
    mov QWORD PTR [rdi + 8], rax
    mov rax, QWORD PTR [rdi + 16]
    xor rax, QWORD PTR [r8 + 16]
    mov rdx, rax
    imul rdx, rdx
    or rdx, QWORD PTR [r8 + 80]
    add rax, rdx
    mov QWORD PTR [rdi + 16], rax
    mov rax, QWORD PTR [rdi + 24]
    xor rax, QWORD PTR [r8 + 24]
    mov rdx, rax
    imul rdx, rdx
    or rdx, QWORD PTR [r8 + 88]
    add rax, rdx
    mov QWORD PTR [rdi + 24], rax
    mov rax, QWORD PTR [rdi + 32]
    xor rax, QWORD PTR [r8 + 32]
    mov rdx, rax
    imul rdx, rdx
    or rdx, QWORD PTR [r8 + 96]
    add rax, rdx
    mov QWORD PTR [rdi + 32], rax
    mov rax, QWORD PTR [rdi + 40]
    xor rax, QWORD PTR [r8 + 40]
    mov rdx, rax
    imul rdx, rdx
    or rdx, QWORD PTR [r8 + 104]
    add rax, rdx
    mov QWORD PTR [rdi + 40], rax
    mov rax, QWORD PTR [rdi + 48]
    xor rax, QWORD PTR [r8 + 48]
    mov rdx, rax
    imul rdx, rdx
    or rdx, QWORD PTR [r8 + 112]
    add rax, rdx
    mov QWORD PTR [rdi + 48], rax
    mov rax, QWORD PTR [rdi + 56]
    xor rax, QWORD PTR [r8 + 56]
    mov rdx, rax
    imul rdx, rdx
    or rdx, QWORD PTR [r8 + 120]
    add rax, rdx
    mov QWORD PTR [rdi + 56], rax
    movdqu xmm0, XMMWORD PTR [rdi]
    movdqa xmm1, xmm0
    pand xmm1, xmm5
    movdqa xmm2, xmm0
    psrlw xmm2, 4
    pand xmm2, xmm5
    movdqa xmm3, xmm6
    pshufb xmm3, xmm1
    psllw xmm3, 4
    movdqa xmm4, xmm6
    pshufb xmm4, xmm2
    por xmm3, xmm4
    pshufb xmm3, xmm7
    movdqu XMMWORD PTR [rdi], xmm3
    movdqu xmm0, XMMWORD PTR [rdi + 16]
    movdqa xmm1, xmm0
    pand xmm1, xmm5
    movdqa xmm2, xmm0
    psrlw xmm2, 4
    pand xmm2, xmm5
    movdqa xmm3, xmm6
    pshufb xmm3, xmm1
    psllw xmm3, 4
    movdqa xmm4, xmm6
    pshufb xmm4, xmm2
    por xmm3, xmm4
    pshufb xmm3, xmm7
    movdqu XMMWORD PTR [rdi + 16], xmm3
    movdqu xmm0, XMMWORD PTR [rdi + 32]
    movdqa xmm1, xmm0
    pand xmm1, xmm5
    movdqa xmm2, xmm0
    psrlw xmm2, 4
    pand xmm2, xmm5
    movdqa xmm3, xmm6
    pshufb xmm3, xmm1
    psllw xmm3, 4
    movdqa xmm4, xmm6
    pshufb xmm4, xmm2
    por xmm3, xmm4
    pshufb xmm3, xmm7
    movdqu XMMWORD PTR [rdi + 32], xmm3
    movdqu xmm0, XMMWORD PTR [rdi + 48]
    movdqa xmm1, xmm0
    pand xmm1, xmm5
    movdqa xmm2, xmm0
    psrlw xmm2, 4
    pand xmm2, xmm5
    movdqa xmm3, xmm6
    pshufb xmm3, xmm1
    psllw xmm3, 4
    movdqa xmm4, xmm6
    pshufb xmm4, xmm2
    por xmm3, xmm4
    pshufb xmm3, xmm7
    movdqu XMMWORD PTR [rdi + 48], xmm3
    mov rax, QWORD PTR [rdi]
    mov rcx, QWORD PTR [r8 + 192]
    sub rcx, rax
    cmp rax, QWORD PTR [r8 + 128]
    sbb rdx, rdx
    xor rcx, rax
    and rcx, rdx
    xor rax, rcx
    mov QWORD PTR [rdi], rax
    mov rax, QWORD PTR [rdi + 8]
    rol rax, 11
    mov rcx, QWORD PTR [r8 + 200]
    sub rcx, rax
    cmp rax, QWORD PTR [r8 + 136]
    sbb rdx, rdx
    xor rcx, rax
    and rcx, rdx
    xor rax, rcx
    mov QWORD PTR [rdi + 8], rax
    mov rax, QWORD PTR [rdi + 16]
    rol rax, 23
    mov rcx, QWORD PTR [r8 + 208]
    sub rcx, rax
    cmp rax, QWORD PTR [r8 + 144]
    sbb rdx, rdx
    xor rcx, rax
    and rcx, rdx
    xor rax, rcx
    mov QWORD PTR [rdi + 16], rax
    mov rax, QWORD PTR [rdi + 24]
    rol rax, 37
    mov rcx, QWORD PTR [r8 + 216]
    sub rcx, rax
    cmp rax, QWORD PTR [r8 + 152]
    sbb rdx, rdx
    xor rcx, rax
    and rcx, rdx
    xor rax, rcx
    mov QWORD PTR [rdi + 24], rax
    mov rax, QWORD PTR [rdi + 32]
    rol rax, 7
    mov rcx, QWORD PTR [r8 + 224]
    sub rcx, rax
    cmp rax, QWORD PTR [r8 + 160]
    sbb rdx, rdx
    xor rcx, rax
    and rcx, rdx
    xor rax, rcx
    mov QWORD PTR [rdi + 32], rax
    mov rax, QWORD PTR [rdi + 40]
    rol rax, 19
    mov rcx, QWORD PTR [r8 + 232]
    sub rcx, rax
    cmp rax, QWORD PTR [r8 + 168]
    sbb rdx, rdx
    xor rcx, rax
    and rcx, rdx
    xor rax, rcx
    mov QWORD PTR [rdi + 40], rax
    mov rax, QWORD PTR [rdi + 48]
    rol rax, 31
    mov rcx, QWORD PTR [r8 + 240]
    sub rcx, rax
    cmp rax, QWORD PTR [r8 + 176]
    sbb rdx, rdx
    xor rcx, rax
    and rcx, rdx
    xor rax, rcx
    mov QWORD PTR [rdi + 48], rax
    mov rax, QWORD PTR [rdi + 56]
    rol rax, 43
    mov rcx, QWORD PTR [r8 + 248]
    sub rcx, rax
    cmp rax, QWORD PTR [r8 + 184]
    sbb rdx, rdx
    xor rcx, rax
    and rcx, rdx
    xor rax, rcx
    mov QWORD PTR [rdi + 56], rax
    mov r10, QWORD PTR [r8 + 256]
    mov rax, QWORD PTR [rdi]
    mov rcx, QWORD PTR [rdi + 8]
    lea rdx, [rax + rcx]
    cmp rdx, r10
    sbb r11, r11
    mov rdx, rax
    xor rdx, rcx
    and rdx, r11
    xor rax, rdx
    xor rcx, rdx
    add rax, rcx
    rol rcx, 13
    xor rcx, rax
    mov QWORD PTR [rdi], rax
    mov QWORD PTR [rdi + 8], rcx
    mov rax, QWORD PTR [rdi + 16]
    mov rcx, QWORD PTR [rdi + 24]
    lea rdx, [rax + rcx]
    cmp rdx, r10
    sbb r11, r11
    mov rdx, rax
    xor rdx, rcx
    and rdx, r11
    xor rax, rdx
    xor rcx, rdx
    add rax, rcx
    rol rcx, 29
    xor rcx, rax
    mov QWORD PTR [rdi + 16], rax
    mov QWORD PTR [rdi + 24], rcx
    mov rax, QWORD PTR [rdi + 32]
    mov rcx, QWORD PTR [rdi + 40]
    lea rdx, [rax + rcx]
    cmp rdx, r10
    sbb r11, r11
    mov rdx, rax
    xor rdx, rcx
    and rdx, r11
    xor rax, rdx
    xor rcx, rdx
    add rax, rcx
    rol rcx, 41
    xor rcx, rax
    mov QWORD PTR [rdi + 32], rax
    mov QWORD PTR [rdi + 40], rcx
    mov rax, QWORD PTR [rdi + 48]
    mov rcx, QWORD PTR [rdi + 56]
    lea rdx, [rax + rcx]
    cmp rdx, r10
    sbb r11, r11
    mov rdx, rax
    xor rdx, rcx
    and rdx, r11
    xor rax, rdx
    xor rcx, rdx
    add rax, rcx
    rol rcx, 53
    xor rcx, rax
    mov QWORD PTR [rdi + 48], rax
    mov QWORD PTR [rdi + 56], rcx
    mov rax, QWORD PTR [rdi]
    mov rcx, QWORD PTR [rdi + 16]
    add rax, rcx
    rol rcx, 17
    xor rcx, rax
    mov QWORD PTR [rdi], rax
    mov QWORD PTR [rdi + 16], rcx
    mov rax, QWORD PTR [rdi + 8]
    mov rcx, QWORD PTR [rdi + 24]
    add rax, rcx
    rol rcx, 31
    xor rcx, rax
    mov QWORD PTR [rdi + 8], rax
    mov QWORD PTR [rdi + 24], rcx
    mov rax, QWORD PTR [rdi + 32]
    mov rcx, QWORD PTR [rdi + 48]
    add rax, rcx
    rol rcx, 47
    xor rcx, rax
    mov QWORD PTR [rdi + 32], rax
    mov QWORD PTR [rdi + 48], rcx
    mov rax, QWORD PTR [rdi + 40]
    mov rcx, QWORD PTR [rdi + 56]
    add rax, rcx
    rol rcx, 59
    xor rcx, rax
    mov QWORD PTR [rdi + 40], rax
    mov QWORD PTR [rdi + 56], rcx
    mov rax, QWORD PTR [rdi]
    mov rcx, QWORD PTR [rdi + 32]
    add rax, rcx
    rol rcx, 19
    xor rcx, rax
    mov QWORD PTR [rdi], rax
    mov QWORD PTR [rdi + 32], rcx
    mov rax, QWORD PTR [rdi + 8]
    mov rcx, QWORD PTR [rdi + 40]
    add rax, rcx
    rol rcx, 37
    xor rcx, rax
    mov QWORD PTR [rdi + 8], rax
    mov QWORD PTR [rdi + 40], rcx
    mov rax, QWORD PTR [rdi + 16]
    mov rcx, QWORD PTR [rdi + 48]
    add rax, rcx
    rol rcx, 43
    xor rcx, rax
    mov QWORD PTR [rdi + 16], rax
    mov QWORD PTR [rdi + 48], rcx
    mov rax, QWORD PTR [rdi + 24]
    mov rcx, QWORD PTR [rdi + 56]
    add rax, rcx
    rol rcx, 61
    xor rcx, rax
    mov QWORD PTR [rdi + 24], rax
    mov QWORD PTR [rdi + 56], rcx
    add r8, 320
    dec r9
    jnz origami_pclmul_loop
    pxor xmm0, xmm0
    pxor xmm1, xmm1
    pxor xmm2, xmm2
    pxor xmm3, xmm3
    pxor xmm4, xmm4
    pxor xmm5, xmm5
    pxor xmm6, xmm6
    pxor xmm7, xmm7
    movdqu xmm6, XMMWORD PTR [rsp + 16]
    mov QWORD PTR [rsp + 16], 0
    mov QWORD PTR [rsp + 24], 0
    movdqu xmm7, XMMWORD PTR [rsp + 32]
    mov QWORD PTR [rsp + 32], 0
    mov QWORD PTR [rsp + 40], 0
    mov rdi, QWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov rsi, QWORD PTR [rsp + 8]
    mov QWORD PTR [rsp + 8], 0
    add rsp, 56
    xor r10, r10
    xor r11, r11
    xor r8, r8
    xor r9, r9
    xor rax, rax
    xor rcx, rcx
    xor rdx, rdx
    ret
ohqc_origami_permute512_pclmul ENDP

PUBLIC ohqc_origami_absorb_avx512
ALIGN 16
ohqc_origami_absorb_avx512 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    mov r10, r8
    mov r11, r9
    mov r8, rcx
    mov r9, rdx
    vmovdqu64 zmm0, ZMMWORD PTR [r8]
    vmovdqa64 zmm16, ZMMWORD PTR [r11]
    vmovdqa64 zmm17, ZMMWORD PTR [r11 + 64]
    vmovdqa64 zmm18, ZMMWORD PTR [r11 + 128]
    vmovdqa64 zmm19, ZMMWORD PTR [r11 + 192]
    vmovdqa64 zmm20, ZMMWORD PTR [r11 + 256]
    vmovdqa64 zmm21, ZMMWORD PTR [r11 + 320]
    mov eax, 170
    kmovw k2, eax
    mov eax, 204
    kmovw k3, eax
    mov eax, 240
    kmovw k4, eax
    test r10, r10
    jz absorb_avx512_done
absorb_avx512_blk:
    vmovdqu ymm1, YMMWORD PTR [r9]
    vpxorq zmm0, zmm0, zmm1
    add r9, 32
    lea rdx, [r11 + 384]
    mov rcx, 16
absorb_avx512_rnd:
    vpxorq zmm0, zmm0, ZMMWORD PTR [rdx]
    vpmullq zmm1, zmm0, zmm0
    vporq zmm1, zmm1, ZMMWORD PTR [rdx + 64]
    vpaddq zmm0, zmm0, zmm1
    vgf2p8affineqb zmm0, zmm0, zmm16, 0
    vpshufb zmm0, zmm0, zmm17
    vprolvq zmm0, zmm0, zmm18
    vmovdqa64 zmm2, ZMMWORD PTR [rdx + 128]
    vmovdqa64 zmm3, ZMMWORD PTR [rdx + 192]
    vpcmpuq k1, zmm0, zmm2, 1
    vpsubq zmm1, zmm3, zmm0
    vpblendmq zmm0{k1}, zmm0, zmm1
    vpshufd zmm1, zmm0, 78
    vpaddq zmm2, zmm0, zmm1
    vmovdqa64 zmm3, ZMMWORD PTR [rdx + 256]
    vpcmpuq k1, zmm2, zmm3, 1
    vpblendmq zmm0{k1}, zmm0, zmm1
    vpshufd zmm1, zmm0, 78
    vpaddq zmm2, zmm0, zmm1
    vpblendmq zmm0{k2}, zmm2, zmm0
    vpshufd zmm1, zmm0, 68
    vprolvq zmm2, zmm0, zmm19
    vpxorq zmm2, zmm2, zmm1
    vpblendmq zmm0{k2}, zmm0, zmm2
    vpermq zmm1, zmm0, 78
    vpaddq zmm2, zmm0, zmm1
    vpblendmq zmm0{k3}, zmm2, zmm0
    vpermq zmm1, zmm0, 68
    vprolvq zmm2, zmm0, zmm20
    vpxorq zmm2, zmm2, zmm1
    vpblendmq zmm0{k3}, zmm0, zmm2
    vshufi64x2 zmm1, zmm0, zmm0, 78
    vpaddq zmm2, zmm0, zmm1
    vpblendmq zmm0{k4}, zmm2, zmm0
    vshufi64x2 zmm1, zmm0, zmm0, 68
    vprolvq zmm2, zmm0, zmm21
    vpxorq zmm2, zmm2, zmm1
    vpblendmq zmm0{k4}, zmm0, zmm2
    add rdx, 320
    dec rcx
    jnz absorb_avx512_rnd
    dec r10
    jnz absorb_avx512_blk
    vmovdqu64 ZMMWORD PTR [r8], zmm0
absorb_avx512_done:
    kxorw k1, k1, k1
    kxorw k2, k2, k2
    kxorw k3, k3, k3
    kxorw k4, k4, k4
    vpxord zmm0, zmm0, zmm0
    vpxord zmm1, zmm1, zmm1
    vpxord zmm2, zmm2, zmm2
    vpxord zmm3, zmm3, zmm3
    vpxord zmm16, zmm16, zmm16
    vpxord zmm17, zmm17, zmm17
    vpxord zmm18, zmm18, zmm18
    vpxord zmm19, zmm19, zmm19
    vpxord zmm20, zmm20, zmm20
    vpxord zmm21, zmm21, zmm21
    xor rax, rax
    xor rcx, rcx
    xor rdx, rdx
    xor r8, r8
    xor r9, r9
    xor r10, r10
    xor r11, r11
    vzeroupper
    ret
ohqc_origami_absorb_avx512 ENDP

PUBLIC ohqc_origami_absorb_avx2
ALIGN 16
ohqc_origami_absorb_avx2 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 88
    mov QWORD PTR [rsp + 0], rdi
    mov QWORD PTR [rsp + 8], rsi
    vmovdqu XMMWORD PTR [rsp + 16], xmm6
    vmovdqu XMMWORD PTR [rsp + 32], xmm7
    vmovdqu XMMWORD PTR [rsp + 48], xmm8
    vmovdqu XMMWORD PTR [rsp + 64], xmm9
    mov rdi, rcx
    mov rsi, rdx
    mov rdx, r8
    mov rcx, r9
    vmovdqu ymm0, YMMWORD PTR [rdi]
    vmovdqu ymm1, YMMWORD PTR [rdi + 32]
    vmovdqa ymm6, YMMWORD PTR [rcx]
    vmovdqa ymm7, YMMWORD PTR [rcx + 32]
    vmovdqa ymm8, YMMWORD PTR [rcx + 64]
    vmovdqa ymm9, YMMWORD PTR [rcx + 96]
    test rdx, rdx
    jz absorb_avx2_done
absorb_avx2_blk:
    vmovdqu ymm2, YMMWORD PTR [rsi]
    vpxor ymm0, ymm0, ymm2
    add rsi, 32
    lea r8, [rcx + 576]
    mov r9, 16
absorb_avx2_rnd:
    vpxor ymm0, ymm0, YMMWORD PTR [r8]
    vpmuludq ymm2, ymm0, ymm0
    vpsrlq ymm3, ymm0, 32
    vpmuludq ymm3, ymm0, ymm3
    vpsllq ymm3, ymm3, 33
    vpaddq ymm2, ymm2, ymm3
    vpor ymm2, ymm2, YMMWORD PTR [r8 + 64]
    vpaddq ymm0, ymm0, ymm2
    vpxor ymm1, ymm1, YMMWORD PTR [r8 + 32]
    vpmuludq ymm4, ymm1, ymm1
    vpsrlq ymm5, ymm1, 32
    vpmuludq ymm5, ymm1, ymm5
    vpsllq ymm5, ymm5, 33
    vpaddq ymm4, ymm4, ymm5
    vpor ymm4, ymm4, YMMWORD PTR [r8 + 96]
    vpaddq ymm1, ymm1, ymm4
    vpand ymm2, ymm0, ymm6
    vpsrlw ymm3, ymm0, 4
    vpand ymm3, ymm3, ymm6
    vpshufb ymm2, ymm7, ymm2
    vpsllw ymm2, ymm2, 4
    vpshufb ymm3, ymm7, ymm3
    vpor ymm0, ymm2, ymm3
    vpshufb ymm0, ymm0, ymm8
    vpsllvq ymm2, ymm0, YMMWORD PTR [rcx + 128]
    vpsrlvq ymm3, ymm0, YMMWORD PTR [rcx + 160]
    vpor ymm0, ymm2, ymm3
    vpand ymm4, ymm1, ymm6
    vpsrlw ymm5, ymm1, 4
    vpand ymm5, ymm5, ymm6
    vpshufb ymm4, ymm7, ymm4
    vpsllw ymm4, ymm4, 4
    vpshufb ymm5, ymm7, ymm5
    vpor ymm1, ymm4, ymm5
    vpshufb ymm1, ymm1, ymm8
    vpsllvq ymm4, ymm1, YMMWORD PTR [rcx + 192]
    vpsrlvq ymm5, ymm1, YMMWORD PTR [rcx + 224]
    vpor ymm1, ymm4, ymm5
    vpxor ymm2, ymm0, ymm9
    vpxor ymm3, ymm9, YMMWORD PTR [r8 + 128]
    vpcmpgtq ymm2, ymm3, ymm2
    vmovdqa ymm3, YMMWORD PTR [r8 + 192]
    vpsubq ymm3, ymm3, ymm0
    vpxor ymm3, ymm3, ymm0
    vpand ymm3, ymm3, ymm2
    vpxor ymm0, ymm0, ymm3
    vpxor ymm4, ymm1, ymm9
    vpxor ymm5, ymm9, YMMWORD PTR [r8 + 160]
    vpcmpgtq ymm4, ymm5, ymm4
    vmovdqa ymm5, YMMWORD PTR [r8 + 224]
    vpsubq ymm5, ymm5, ymm1
    vpxor ymm5, ymm5, ymm1
    vpand ymm5, ymm5, ymm4
    vpxor ymm1, ymm1, ymm5
    vpshufd ymm2, ymm0, 78
    vpaddq ymm3, ymm0, ymm2
    vpxor ymm3, ymm3, ymm9
    vpxor ymm4, ymm9, YMMWORD PTR [r8 + 256]
    vpcmpgtq ymm3, ymm4, ymm3
    vpxor ymm2, ymm2, ymm0
    vpand ymm2, ymm2, ymm3
    vpxor ymm0, ymm0, ymm2
    vpshufd ymm4, ymm1, 78
    vpaddq ymm5, ymm1, ymm4
    vpxor ymm5, ymm5, ymm9
    vpxor ymm3, ymm9, YMMWORD PTR [r8 + 256]
    vpcmpgtq ymm5, ymm3, ymm5
    vpxor ymm4, ymm4, ymm1
    vpand ymm4, ymm4, ymm5
    vpxor ymm1, ymm1, ymm4
    vpshufd ymm2, ymm0, 78
    vpaddq ymm2, ymm0, ymm2
    vpblendd ymm0, ymm2, ymm0, 204
    vpshufd ymm2, ymm0, 68
    vpsllvq ymm3, ymm0, YMMWORD PTR [rcx + 256]
    vpsrlvq ymm4, ymm0, YMMWORD PTR [rcx + 288]
    vpor ymm3, ymm3, ymm4
    vpxor ymm3, ymm3, ymm2
    vpblendd ymm0, ymm0, ymm3, 204
    vpshufd ymm2, ymm1, 78
    vpaddq ymm2, ymm1, ymm2
    vpblendd ymm1, ymm2, ymm1, 204
    vpshufd ymm2, ymm1, 68
    vpsllvq ymm3, ymm1, YMMWORD PTR [rcx + 320]
    vpsrlvq ymm4, ymm1, YMMWORD PTR [rcx + 352]
    vpor ymm3, ymm3, ymm4
    vpxor ymm3, ymm3, ymm2
    vpblendd ymm1, ymm1, ymm3, 204
    vpermq ymm2, ymm0, 78
    vpaddq ymm2, ymm0, ymm2
    vpblendd ymm0, ymm2, ymm0, 240
    vpermq ymm2, ymm0, 68
    vpsllvq ymm3, ymm0, YMMWORD PTR [rcx + 384]
    vpsrlvq ymm4, ymm0, YMMWORD PTR [rcx + 416]
    vpor ymm3, ymm3, ymm4
    vpxor ymm3, ymm3, ymm2
    vpblendd ymm0, ymm0, ymm3, 240
    vpermq ymm2, ymm1, 78
    vpaddq ymm2, ymm1, ymm2
    vpblendd ymm1, ymm2, ymm1, 240
    vpermq ymm2, ymm1, 68
    vpsllvq ymm3, ymm1, YMMWORD PTR [rcx + 448]
    vpsrlvq ymm4, ymm1, YMMWORD PTR [rcx + 480]
    vpor ymm3, ymm3, ymm4
    vpxor ymm3, ymm3, ymm2
    vpblendd ymm1, ymm1, ymm3, 240
    vpaddq ymm0, ymm0, ymm1
    vpsllvq ymm2, ymm1, YMMWORD PTR [rcx + 512]
    vpsrlvq ymm3, ymm1, YMMWORD PTR [rcx + 544]
    vpor ymm1, ymm2, ymm3
    vpxor ymm1, ymm1, ymm0
    add r8, 320
    dec r9
    jnz absorb_avx2_rnd
    dec rdx
    jnz absorb_avx2_blk
    vmovdqu YMMWORD PTR [rdi], ymm0
    vmovdqu YMMWORD PTR [rdi + 32], ymm1
absorb_avx2_done:
    vpxor ymm0, ymm0, ymm0
    vpxor ymm1, ymm1, ymm1
    vpxor ymm2, ymm2, ymm2
    vpxor ymm3, ymm3, ymm3
    vpxor ymm4, ymm4, ymm4
    vpxor ymm5, ymm5, ymm5
    vpxor ymm6, ymm6, ymm6
    vpxor ymm7, ymm7, ymm7
    vpxor ymm8, ymm8, ymm8
    vpxor ymm9, ymm9, ymm9
    vmovdqu xmm6, XMMWORD PTR [rsp + 16]
    mov QWORD PTR [rsp + 16], 0
    mov QWORD PTR [rsp + 24], 0
    vmovdqu xmm7, XMMWORD PTR [rsp + 32]
    mov QWORD PTR [rsp + 32], 0
    mov QWORD PTR [rsp + 40], 0
    vmovdqu xmm8, XMMWORD PTR [rsp + 48]
    mov QWORD PTR [rsp + 48], 0
    mov QWORD PTR [rsp + 56], 0
    vmovdqu xmm9, XMMWORD PTR [rsp + 64]
    mov QWORD PTR [rsp + 64], 0
    mov QWORD PTR [rsp + 72], 0
    mov rdi, QWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov rsi, QWORD PTR [rsp + 8]
    mov QWORD PTR [rsp + 8], 0
    add rsp, 88
    xor r8, r8
    xor r9, r9
    xor rcx, rcx
    xor rdx, rdx
    vzeroupper
    ret
ohqc_origami_absorb_avx2 ENDP

PUBLIC ohqc_origami_absorb_pclmul
ALIGN 16
ohqc_origami_absorb_pclmul PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 56
    mov QWORD PTR [rsp + 0], rdi
    mov QWORD PTR [rsp + 8], rsi
    movdqu XMMWORD PTR [rsp + 16], xmm6
    movdqu XMMWORD PTR [rsp + 32], xmm7
    mov rdi, rcx
    mov rsi, rdx
    mov r10, r8
    mov rcx, r9
    movdqa xmm5, XMMWORD PTR [rcx]
    movdqa xmm6, XMMWORD PTR [rcx + 32]
    movdqa xmm7, XMMWORD PTR [rcx + 64]
    lea r8, [rcx + 576]
    test r10, r10
    jz absorb_pclmul_done
absorb_pclmul_blk:
    movdqu xmm0, XMMWORD PTR [rsi]
    movdqu xmm1, XMMWORD PTR [rsi + 16]
    movdqu xmm2, XMMWORD PTR [rdi]
    movdqu xmm3, XMMWORD PTR [rdi + 16]
    pxor xmm2, xmm0
    pxor xmm3, xmm1
    movdqu XMMWORD PTR [rdi], xmm2
    movdqu XMMWORD PTR [rdi + 16], xmm3
    add rsi, 32
    mov r9, 16
absorb_pclmul_rnd:
    mov rax, QWORD PTR [rdi]
    xor rax, QWORD PTR [r8]
    mov rdx, rax
    imul rdx, rdx
    or rdx, QWORD PTR [r8 + 64]
    add rax, rdx
    mov QWORD PTR [rdi], rax
    mov rax, QWORD PTR [rdi + 8]
    xor rax, QWORD PTR [r8 + 8]
    mov rdx, rax
    imul rdx, rdx
    or rdx, QWORD PTR [r8 + 72]
    add rax, rdx
    mov QWORD PTR [rdi + 8], rax
    mov rax, QWORD PTR [rdi + 16]
    xor rax, QWORD PTR [r8 + 16]
    mov rdx, rax
    imul rdx, rdx
    or rdx, QWORD PTR [r8 + 80]
    add rax, rdx
    mov QWORD PTR [rdi + 16], rax
    mov rax, QWORD PTR [rdi + 24]
    xor rax, QWORD PTR [r8 + 24]
    mov rdx, rax
    imul rdx, rdx
    or rdx, QWORD PTR [r8 + 88]
    add rax, rdx
    mov QWORD PTR [rdi + 24], rax
    mov rax, QWORD PTR [rdi + 32]
    xor rax, QWORD PTR [r8 + 32]
    mov rdx, rax
    imul rdx, rdx
    or rdx, QWORD PTR [r8 + 96]
    add rax, rdx
    mov QWORD PTR [rdi + 32], rax
    mov rax, QWORD PTR [rdi + 40]
    xor rax, QWORD PTR [r8 + 40]
    mov rdx, rax
    imul rdx, rdx
    or rdx, QWORD PTR [r8 + 104]
    add rax, rdx
    mov QWORD PTR [rdi + 40], rax
    mov rax, QWORD PTR [rdi + 48]
    xor rax, QWORD PTR [r8 + 48]
    mov rdx, rax
    imul rdx, rdx
    or rdx, QWORD PTR [r8 + 112]
    add rax, rdx
    mov QWORD PTR [rdi + 48], rax
    mov rax, QWORD PTR [rdi + 56]
    xor rax, QWORD PTR [r8 + 56]
    mov rdx, rax
    imul rdx, rdx
    or rdx, QWORD PTR [r8 + 120]
    add rax, rdx
    mov QWORD PTR [rdi + 56], rax
    movdqu xmm0, XMMWORD PTR [rdi]
    movdqa xmm1, xmm0
    pand xmm1, xmm5
    movdqa xmm2, xmm0
    psrlw xmm2, 4
    pand xmm2, xmm5
    movdqa xmm3, xmm6
    pshufb xmm3, xmm1
    psllw xmm3, 4
    movdqa xmm4, xmm6
    pshufb xmm4, xmm2
    por xmm3, xmm4
    pshufb xmm3, xmm7
    movdqu XMMWORD PTR [rdi], xmm3
    movdqu xmm0, XMMWORD PTR [rdi + 16]
    movdqa xmm1, xmm0
    pand xmm1, xmm5
    movdqa xmm2, xmm0
    psrlw xmm2, 4
    pand xmm2, xmm5
    movdqa xmm3, xmm6
    pshufb xmm3, xmm1
    psllw xmm3, 4
    movdqa xmm4, xmm6
    pshufb xmm4, xmm2
    por xmm3, xmm4
    pshufb xmm3, xmm7
    movdqu XMMWORD PTR [rdi + 16], xmm3
    movdqu xmm0, XMMWORD PTR [rdi + 32]
    movdqa xmm1, xmm0
    pand xmm1, xmm5
    movdqa xmm2, xmm0
    psrlw xmm2, 4
    pand xmm2, xmm5
    movdqa xmm3, xmm6
    pshufb xmm3, xmm1
    psllw xmm3, 4
    movdqa xmm4, xmm6
    pshufb xmm4, xmm2
    por xmm3, xmm4
    pshufb xmm3, xmm7
    movdqu XMMWORD PTR [rdi + 32], xmm3
    movdqu xmm0, XMMWORD PTR [rdi + 48]
    movdqa xmm1, xmm0
    pand xmm1, xmm5
    movdqa xmm2, xmm0
    psrlw xmm2, 4
    pand xmm2, xmm5
    movdqa xmm3, xmm6
    pshufb xmm3, xmm1
    psllw xmm3, 4
    movdqa xmm4, xmm6
    pshufb xmm4, xmm2
    por xmm3, xmm4
    pshufb xmm3, xmm7
    movdqu XMMWORD PTR [rdi + 48], xmm3
    mov rax, QWORD PTR [rdi]
    mov rcx, QWORD PTR [r8 + 192]
    sub rcx, rax
    cmp rax, QWORD PTR [r8 + 128]
    sbb rdx, rdx
    xor rcx, rax
    and rcx, rdx
    xor rax, rcx
    mov QWORD PTR [rdi], rax
    mov rax, QWORD PTR [rdi + 8]
    rol rax, 11
    mov rcx, QWORD PTR [r8 + 200]
    sub rcx, rax
    cmp rax, QWORD PTR [r8 + 136]
    sbb rdx, rdx
    xor rcx, rax
    and rcx, rdx
    xor rax, rcx
    mov QWORD PTR [rdi + 8], rax
    mov rax, QWORD PTR [rdi + 16]
    rol rax, 23
    mov rcx, QWORD PTR [r8 + 208]
    sub rcx, rax
    cmp rax, QWORD PTR [r8 + 144]
    sbb rdx, rdx
    xor rcx, rax
    and rcx, rdx
    xor rax, rcx
    mov QWORD PTR [rdi + 16], rax
    mov rax, QWORD PTR [rdi + 24]
    rol rax, 37
    mov rcx, QWORD PTR [r8 + 216]
    sub rcx, rax
    cmp rax, QWORD PTR [r8 + 152]
    sbb rdx, rdx
    xor rcx, rax
    and rcx, rdx
    xor rax, rcx
    mov QWORD PTR [rdi + 24], rax
    mov rax, QWORD PTR [rdi + 32]
    rol rax, 7
    mov rcx, QWORD PTR [r8 + 224]
    sub rcx, rax
    cmp rax, QWORD PTR [r8 + 160]
    sbb rdx, rdx
    xor rcx, rax
    and rcx, rdx
    xor rax, rcx
    mov QWORD PTR [rdi + 32], rax
    mov rax, QWORD PTR [rdi + 40]
    rol rax, 19
    mov rcx, QWORD PTR [r8 + 232]
    sub rcx, rax
    cmp rax, QWORD PTR [r8 + 168]
    sbb rdx, rdx
    xor rcx, rax
    and rcx, rdx
    xor rax, rcx
    mov QWORD PTR [rdi + 40], rax
    mov rax, QWORD PTR [rdi + 48]
    rol rax, 31
    mov rcx, QWORD PTR [r8 + 240]
    sub rcx, rax
    cmp rax, QWORD PTR [r8 + 176]
    sbb rdx, rdx
    xor rcx, rax
    and rcx, rdx
    xor rax, rcx
    mov QWORD PTR [rdi + 48], rax
    mov rax, QWORD PTR [rdi + 56]
    rol rax, 43
    mov rcx, QWORD PTR [r8 + 248]
    sub rcx, rax
    cmp rax, QWORD PTR [r8 + 184]
    sbb rdx, rdx
    xor rcx, rax
    and rcx, rdx
    xor rax, rcx
    mov QWORD PTR [rdi + 56], rax
    mov rax, QWORD PTR [rdi]
    mov rcx, QWORD PTR [rdi + 8]
    lea rdx, [rax + rcx]
    cmp rdx, QWORD PTR [r8 + 256]
    sbb r11, r11
    mov rdx, rax
    xor rdx, rcx
    and rdx, r11
    xor rax, rdx
    xor rcx, rdx
    add rax, rcx
    rol rcx, 13
    xor rcx, rax
    mov QWORD PTR [rdi], rax
    mov QWORD PTR [rdi + 8], rcx
    mov rax, QWORD PTR [rdi + 16]
    mov rcx, QWORD PTR [rdi + 24]
    lea rdx, [rax + rcx]
    cmp rdx, QWORD PTR [r8 + 256]
    sbb r11, r11
    mov rdx, rax
    xor rdx, rcx
    and rdx, r11
    xor rax, rdx
    xor rcx, rdx
    add rax, rcx
    rol rcx, 29
    xor rcx, rax
    mov QWORD PTR [rdi + 16], rax
    mov QWORD PTR [rdi + 24], rcx
    mov rax, QWORD PTR [rdi + 32]
    mov rcx, QWORD PTR [rdi + 40]
    lea rdx, [rax + rcx]
    cmp rdx, QWORD PTR [r8 + 256]
    sbb r11, r11
    mov rdx, rax
    xor rdx, rcx
    and rdx, r11
    xor rax, rdx
    xor rcx, rdx
    add rax, rcx
    rol rcx, 41
    xor rcx, rax
    mov QWORD PTR [rdi + 32], rax
    mov QWORD PTR [rdi + 40], rcx
    mov rax, QWORD PTR [rdi + 48]
    mov rcx, QWORD PTR [rdi + 56]
    lea rdx, [rax + rcx]
    cmp rdx, QWORD PTR [r8 + 256]
    sbb r11, r11
    mov rdx, rax
    xor rdx, rcx
    and rdx, r11
    xor rax, rdx
    xor rcx, rdx
    add rax, rcx
    rol rcx, 53
    xor rcx, rax
    mov QWORD PTR [rdi + 48], rax
    mov QWORD PTR [rdi + 56], rcx
    mov rax, QWORD PTR [rdi]
    mov rcx, QWORD PTR [rdi + 16]
    add rax, rcx
    rol rcx, 17
    xor rcx, rax
    mov QWORD PTR [rdi], rax
    mov QWORD PTR [rdi + 16], rcx
    mov rax, QWORD PTR [rdi + 8]
    mov rcx, QWORD PTR [rdi + 24]
    add rax, rcx
    rol rcx, 31
    xor rcx, rax
    mov QWORD PTR [rdi + 8], rax
    mov QWORD PTR [rdi + 24], rcx
    mov rax, QWORD PTR [rdi + 32]
    mov rcx, QWORD PTR [rdi + 48]
    add rax, rcx
    rol rcx, 47
    xor rcx, rax
    mov QWORD PTR [rdi + 32], rax
    mov QWORD PTR [rdi + 48], rcx
    mov rax, QWORD PTR [rdi + 40]
    mov rcx, QWORD PTR [rdi + 56]
    add rax, rcx
    rol rcx, 59
    xor rcx, rax
    mov QWORD PTR [rdi + 40], rax
    mov QWORD PTR [rdi + 56], rcx
    mov rax, QWORD PTR [rdi]
    mov rcx, QWORD PTR [rdi + 32]
    add rax, rcx
    rol rcx, 19
    xor rcx, rax
    mov QWORD PTR [rdi], rax
    mov QWORD PTR [rdi + 32], rcx
    mov rax, QWORD PTR [rdi + 8]
    mov rcx, QWORD PTR [rdi + 40]
    add rax, rcx
    rol rcx, 37
    xor rcx, rax
    mov QWORD PTR [rdi + 8], rax
    mov QWORD PTR [rdi + 40], rcx
    mov rax, QWORD PTR [rdi + 16]
    mov rcx, QWORD PTR [rdi + 48]
    add rax, rcx
    rol rcx, 43
    xor rcx, rax
    mov QWORD PTR [rdi + 16], rax
    mov QWORD PTR [rdi + 48], rcx
    mov rax, QWORD PTR [rdi + 24]
    mov rcx, QWORD PTR [rdi + 56]
    add rax, rcx
    rol rcx, 61
    xor rcx, rax
    mov QWORD PTR [rdi + 24], rax
    mov QWORD PTR [rdi + 56], rcx
    add r8, 320
    dec r9
    jnz absorb_pclmul_rnd
    sub r8, 5120
    dec r10
    jnz absorb_pclmul_blk
absorb_pclmul_done:
    pxor xmm0, xmm0
    pxor xmm1, xmm1
    pxor xmm2, xmm2
    pxor xmm3, xmm3
    pxor xmm4, xmm4
    pxor xmm5, xmm5
    pxor xmm6, xmm6
    pxor xmm7, xmm7
    movdqu xmm6, XMMWORD PTR [rsp + 16]
    mov QWORD PTR [rsp + 16], 0
    mov QWORD PTR [rsp + 24], 0
    movdqu xmm7, XMMWORD PTR [rsp + 32]
    mov QWORD PTR [rsp + 32], 0
    mov QWORD PTR [rsp + 40], 0
    mov rdi, QWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov rsi, QWORD PTR [rsp + 8]
    mov QWORD PTR [rsp + 8], 0
    add rsp, 56
    xor r10, r10
    xor r11, r11
    xor r8, r8
    xor r9, r9
    xor rax, rax
    xor rcx, rcx
    xor rdx, rdx
    ret
ohqc_origami_absorb_pclmul ENDP

PUBLIC ohqc_origami_counter_xor8x_avx512
ALIGN 16
ohqc_origami_counter_xor8x_avx512 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 24
    mov QWORD PTR [rsp + 0], rdi
    mov QWORD PTR [rsp + 8], rsi
    mov rdi, rcx
    mov rsi, rdx
    mov rdx, r8
    mov rcx, r9
    mov r8, QWORD PTR [rsp + 64]
    vmovdqa64 zmm24, ZMMWORD PTR [r8]
    vmovdqa64 zmm25, ZMMWORD PTR [r8 + 64]
    vmovdqu64 zmm26, ZMMWORD PTR [rdx]
    mov eax, 8
    vmovq xmm0, rax
    vpbroadcastq zmm27, xmm0
    vpbroadcastq zmm28, QWORD PTR [rdi]
    vpbroadcastq zmm29, QWORD PTR [rdi + 8]
    vpbroadcastq zmm30, QWORD PTR [rdi + 16]
    vpbroadcastq zmm31, QWORD PTR [rdi + 24]
    test rcx, rcx
    jz ctr8x_avx512_done
ctr8x_avx512_oct:
    vmovdqa64 zmm16, zmm28
    vmovdqa64 zmm17, zmm29
    vmovdqa64 zmm18, zmm30
    vmovdqa64 zmm19, zmm31
    vpbroadcastq zmm20, QWORD PTR [rdi + 32]
    vpbroadcastq zmm21, QWORD PTR [rdi + 40]
    vpbroadcastq zmm22, QWORD PTR [rdi + 48]
    vpbroadcastq zmm23, QWORD PTR [rdi + 56]
    vpxorq zmm20, zmm20, zmm26
    vgf2p8affineqb zmm0, zmm26, zmm24, 0
    vpshufb zmm0, zmm0, zmm25
    vpxorq zmm21, zmm21, zmm0
    vpaddq zmm26, zmm26, zmm27
    lea r9, [r8 + 384]
    mov r10, 16
ctr8x_avx512_rnd:
    vpbroadcastq zmm0, QWORD PTR [r9]
    vpxorq zmm16, zmm16, zmm0
    vpbroadcastq zmm1, QWORD PTR [r9 + 8]
    vpxorq zmm17, zmm17, zmm1
    vpbroadcastq zmm2, QWORD PTR [r9 + 16]
    vpxorq zmm18, zmm18, zmm2
    vpbroadcastq zmm3, QWORD PTR [r9 + 24]
    vpxorq zmm19, zmm19, zmm3
    vpmullq zmm0, zmm16, zmm16
    vpmullq zmm1, zmm17, zmm17
    vpmullq zmm2, zmm18, zmm18
    vpmullq zmm3, zmm19, zmm19
    vpbroadcastq zmm4, QWORD PTR [r9 + 64]
    vporq zmm0, zmm0, zmm4
    vpaddq zmm16, zmm16, zmm0
    vpbroadcastq zmm4, QWORD PTR [r9 + 72]
    vporq zmm1, zmm1, zmm4
    vpaddq zmm17, zmm17, zmm1
    vpbroadcastq zmm4, QWORD PTR [r9 + 80]
    vporq zmm2, zmm2, zmm4
    vpaddq zmm18, zmm18, zmm2
    vpbroadcastq zmm4, QWORD PTR [r9 + 88]
    vporq zmm3, zmm3, zmm4
    vpaddq zmm19, zmm19, zmm3
    vgf2p8affineqb zmm16, zmm16, zmm24, 0
    vgf2p8affineqb zmm17, zmm17, zmm24, 0
    vgf2p8affineqb zmm18, zmm18, zmm24, 0
    vgf2p8affineqb zmm19, zmm19, zmm24, 0
    vpshufb zmm16, zmm16, zmm25
    vpshufb zmm17, zmm17, zmm25
    vprolq zmm17, zmm17, 11
    vpshufb zmm18, zmm18, zmm25
    vprolq zmm18, zmm18, 23
    vpshufb zmm19, zmm19, zmm25
    vprolq zmm19, zmm19, 37
    vpbroadcastq zmm0, QWORD PTR [r9 + 192]
    vpcmpuq k1, zmm16, zmm0, 2
    vpsubq zmm5, zmm0, zmm16
    vpblendmq zmm16{k1}, zmm16, zmm5
    vpbroadcastq zmm1, QWORD PTR [r9 + 200]
    vpcmpuq k2, zmm17, zmm1, 2
    vpsubq zmm5, zmm1, zmm17
    vpblendmq zmm17{k2}, zmm17, zmm5
    vpbroadcastq zmm2, QWORD PTR [r9 + 208]
    vpcmpuq k1, zmm18, zmm2, 2
    vpsubq zmm5, zmm2, zmm18
    vpblendmq zmm18{k1}, zmm18, zmm5
    vpbroadcastq zmm3, QWORD PTR [r9 + 216]
    vpcmpuq k2, zmm19, zmm3, 2
    vpsubq zmm5, zmm3, zmm19
    vpblendmq zmm19{k2}, zmm19, zmm5
    vpbroadcastq zmm0, QWORD PTR [r9 + 32]
    vpxorq zmm20, zmm20, zmm0
    vpbroadcastq zmm1, QWORD PTR [r9 + 40]
    vpxorq zmm21, zmm21, zmm1
    vpbroadcastq zmm2, QWORD PTR [r9 + 48]
    vpxorq zmm22, zmm22, zmm2
    vpbroadcastq zmm3, QWORD PTR [r9 + 56]
    vpxorq zmm23, zmm23, zmm3
    vpmullq zmm0, zmm20, zmm20
    vpmullq zmm1, zmm21, zmm21
    vpmullq zmm2, zmm22, zmm22
    vpmullq zmm3, zmm23, zmm23
    vpbroadcastq zmm4, QWORD PTR [r9 + 96]
    vporq zmm0, zmm0, zmm4
    vpaddq zmm20, zmm20, zmm0
    vpbroadcastq zmm4, QWORD PTR [r9 + 104]
    vporq zmm1, zmm1, zmm4
    vpaddq zmm21, zmm21, zmm1
    vpbroadcastq zmm4, QWORD PTR [r9 + 112]
    vporq zmm2, zmm2, zmm4
    vpaddq zmm22, zmm22, zmm2
    vpbroadcastq zmm4, QWORD PTR [r9 + 120]
    vporq zmm3, zmm3, zmm4
    vpaddq zmm23, zmm23, zmm3
    vgf2p8affineqb zmm20, zmm20, zmm24, 0
    vgf2p8affineqb zmm21, zmm21, zmm24, 0
    vgf2p8affineqb zmm22, zmm22, zmm24, 0
    vgf2p8affineqb zmm23, zmm23, zmm24, 0
    vpshufb zmm20, zmm20, zmm25
    vprolq zmm20, zmm20, 7
    vpshufb zmm21, zmm21, zmm25
    vprolq zmm21, zmm21, 19
    vpshufb zmm22, zmm22, zmm25
    vprolq zmm22, zmm22, 31
    vpshufb zmm23, zmm23, zmm25
    vprolq zmm23, zmm23, 43
    vpbroadcastq zmm0, QWORD PTR [r9 + 224]
    vpcmpuq k1, zmm20, zmm0, 2
    vpsubq zmm5, zmm0, zmm20
    vpblendmq zmm20{k1}, zmm20, zmm5
    vpbroadcastq zmm1, QWORD PTR [r9 + 232]
    vpcmpuq k2, zmm21, zmm1, 2
    vpsubq zmm5, zmm1, zmm21
    vpblendmq zmm21{k2}, zmm21, zmm5
    vpbroadcastq zmm2, QWORD PTR [r9 + 240]
    vpcmpuq k1, zmm22, zmm2, 2
    vpsubq zmm5, zmm2, zmm22
    vpblendmq zmm22{k1}, zmm22, zmm5
    vpbroadcastq zmm3, QWORD PTR [r9 + 248]
    vpcmpuq k2, zmm23, zmm3, 2
    vpsubq zmm5, zmm3, zmm23
    vpblendmq zmm23{k2}, zmm23, zmm5
    vpbroadcastq zmm4, QWORD PTR [r9 + 256]
    vpaddq zmm0, zmm16, zmm17
    vpcmpuq k1, zmm0, zmm4, 1
    vpblendmq zmm17{k1}, zmm17, zmm16
    vmovdqa64 zmm16, zmm0
    vprolq zmm17, zmm17, 13
    vpxorq zmm17, zmm17, zmm16
    vpaddq zmm1, zmm18, zmm19
    vpcmpuq k2, zmm1, zmm4, 1
    vpblendmq zmm19{k2}, zmm19, zmm18
    vmovdqa64 zmm18, zmm1
    vprolq zmm19, zmm19, 29
    vpxorq zmm19, zmm19, zmm18
    vpaddq zmm2, zmm20, zmm21
    vpcmpuq k1, zmm2, zmm4, 1
    vpblendmq zmm21{k1}, zmm21, zmm20
    vmovdqa64 zmm20, zmm2
    vprolq zmm21, zmm21, 41
    vpxorq zmm21, zmm21, zmm20
    vpaddq zmm3, zmm22, zmm23
    vpcmpuq k2, zmm3, zmm4, 1
    vpblendmq zmm23{k2}, zmm23, zmm22
    vmovdqa64 zmm22, zmm3
    vprolq zmm23, zmm23, 53
    vpxorq zmm23, zmm23, zmm22
    vpaddq zmm16, zmm16, zmm18
    vprolq zmm18, zmm18, 17
    vpxorq zmm18, zmm18, zmm16
    vpaddq zmm17, zmm17, zmm19
    vprolq zmm19, zmm19, 31
    vpxorq zmm19, zmm19, zmm17
    vpaddq zmm20, zmm20, zmm22
    vprolq zmm22, zmm22, 47
    vpxorq zmm22, zmm22, zmm20
    vpaddq zmm21, zmm21, zmm23
    vprolq zmm23, zmm23, 59
    vpxorq zmm23, zmm23, zmm21
    vpaddq zmm16, zmm16, zmm20
    vprolq zmm20, zmm20, 19
    vpxorq zmm20, zmm20, zmm16
    vpaddq zmm17, zmm17, zmm21
    vprolq zmm21, zmm21, 37
    vpxorq zmm21, zmm21, zmm17
    vpaddq zmm18, zmm18, zmm22
    vprolq zmm22, zmm22, 43
    vpxorq zmm22, zmm22, zmm18
    vpaddq zmm19, zmm19, zmm23
    vprolq zmm23, zmm23, 61
    vpxorq zmm23, zmm23, zmm19
    add r9, 320
    dec r10
    jnz ctr8x_avx512_rnd
    vpunpcklqdq zmm0, zmm16, zmm17
    vpunpckhqdq zmm1, zmm16, zmm17
    vpunpcklqdq zmm2, zmm18, zmm19
    vpunpckhqdq zmm3, zmm18, zmm19
    vshufi64x2 zmm4, zmm0, zmm2, 68
    vshufi64x2 zmm5, zmm0, zmm2, 238
    vshufi64x2 zmm16, zmm1, zmm3, 68
    vshufi64x2 zmm17, zmm1, zmm3, 238
    vshufi64x2 zmm0, zmm4, zmm16, 136
    vshufi64x2 zmm1, zmm4, zmm16, 221
    vshufi64x2 zmm2, zmm5, zmm17, 136
    vshufi64x2 zmm3, zmm5, zmm17, 221
    vmovdqu64 zmm4, ZMMWORD PTR [rsi]
    vmovdqu64 zmm5, ZMMWORD PTR [rsi + 64]
    vmovdqu64 zmm16, ZMMWORD PTR [rsi + 128]
    vmovdqu64 zmm17, ZMMWORD PTR [rsi + 192]
    vpxorq zmm4, zmm4, zmm0
    vpxorq zmm5, zmm5, zmm1
    vpxorq zmm16, zmm16, zmm2
    vpxorq zmm17, zmm17, zmm3
    vmovdqu64 ZMMWORD PTR [rsi], zmm4
    vmovdqu64 ZMMWORD PTR [rsi + 64], zmm5
    vmovdqu64 ZMMWORD PTR [rsi + 128], zmm16
    vmovdqu64 ZMMWORD PTR [rsi + 192], zmm17
    add rsi, 256
    dec rcx
    jnz ctr8x_avx512_oct
ctr8x_avx512_done:
    kxorw k1, k1, k1
    kxorw k2, k2, k2
    vpxord zmm0, zmm0, zmm0
    vpxord zmm1, zmm1, zmm1
    vpxord zmm2, zmm2, zmm2
    vpxord zmm3, zmm3, zmm3
    vpxord zmm4, zmm4, zmm4
    vpxord zmm5, zmm5, zmm5
    vpxord zmm16, zmm16, zmm16
    vpxord zmm17, zmm17, zmm17
    vpxord zmm18, zmm18, zmm18
    vpxord zmm19, zmm19, zmm19
    vpxord zmm20, zmm20, zmm20
    vpxord zmm21, zmm21, zmm21
    vpxord zmm22, zmm22, zmm22
    vpxord zmm23, zmm23, zmm23
    vpxord zmm24, zmm24, zmm24
    vpxord zmm25, zmm25, zmm25
    vpxord zmm26, zmm26, zmm26
    vpxord zmm27, zmm27, zmm27
    vpxord zmm28, zmm28, zmm28
    vpxord zmm29, zmm29, zmm29
    vpxord zmm30, zmm30, zmm30
    vpxord zmm31, zmm31, zmm31
    mov rdi, QWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov rsi, QWORD PTR [rsp + 8]
    mov QWORD PTR [rsp + 8], 0
    add rsp, 24
    xor rax, rax
    xor rcx, rcx
    xor rdx, rdx
    xor r8, r8
    xor r9, r9
    xor r10, r10
    vzeroupper
    ret
ohqc_origami_counter_xor8x_avx512 ENDP

PUBLIC ohqc_origami_counter_xor4x_avx2
ALIGN 16
ohqc_origami_counter_xor4x_avx2 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 184
    mov QWORD PTR [rsp + 0], rdi
    mov QWORD PTR [rsp + 8], rsi
    vmovdqu XMMWORD PTR [rsp + 16], xmm6
    vmovdqu XMMWORD PTR [rsp + 32], xmm7
    vmovdqu XMMWORD PTR [rsp + 48], xmm8
    vmovdqu XMMWORD PTR [rsp + 64], xmm9
    vmovdqu XMMWORD PTR [rsp + 80], xmm10
    vmovdqu XMMWORD PTR [rsp + 96], xmm11
    vmovdqu XMMWORD PTR [rsp + 112], xmm12
    vmovdqu XMMWORD PTR [rsp + 128], xmm13
    vmovdqu XMMWORD PTR [rsp + 144], xmm14
    vmovdqu XMMWORD PTR [rsp + 160], xmm15
    mov rdi, rcx
    mov rsi, rdx
    mov rdx, r8
    mov rcx, r9
    mov r8, QWORD PTR [rsp + 224]
    vmovdqu ymm11, YMMWORD PTR [rdx]
    vmovdqa ymm12, YMMWORD PTR [r8]
    vmovdqa ymm13, YMMWORD PTR [r8 + 32]
    vmovdqa ymm14, YMMWORD PTR [r8 + 64]
    vmovdqa ymm15, YMMWORD PTR [r8 + 96]
    test rcx, rcx
    jz ctr4x_avx2_done
ctr4x_avx2_quad:
    vpbroadcastq ymm0, QWORD PTR [rdi]
    vpbroadcastq ymm1, QWORD PTR [rdi + 8]
    vpbroadcastq ymm2, QWORD PTR [rdi + 16]
    vpbroadcastq ymm3, QWORD PTR [rdi + 24]
    vpbroadcastq ymm4, QWORD PTR [rdi + 32]
    vpbroadcastq ymm5, QWORD PTR [rdi + 40]
    vpbroadcastq ymm6, QWORD PTR [rdi + 48]
    vpbroadcastq ymm7, QWORD PTR [rdi + 56]
    vpxor ymm4, ymm4, ymm11
    vpand ymm8, ymm11, ymm12
    vpsrlw ymm9, ymm11, 4
    vpand ymm9, ymm9, ymm12
    vpshufb ymm8, ymm13, ymm8
    vpsllw ymm8, ymm8, 4
    vpshufb ymm9, ymm13, ymm9
    vpor ymm8, ymm8, ymm9
    vpshufb ymm8, ymm8, ymm14
    vpxor ymm5, ymm5, ymm8
    vpcmpeqq ymm8, ymm8, ymm8
    vpsllq ymm8, ymm8, 2
    vpsubq ymm11, ymm11, ymm8
    lea r9, [r8 + 576]
    mov r10, 16
ctr4x_avx2_rnd:
    vpbroadcastq ymm8, QWORD PTR [r9]
    vpxor ymm0, ymm0, ymm8
    vpmuludq ymm8, ymm0, ymm0
    vpsrlq ymm9, ymm0, 32
    vpmuludq ymm9, ymm0, ymm9
    vpsllq ymm9, ymm9, 33
    vpaddq ymm8, ymm8, ymm9
    vpbroadcastq ymm9, QWORD PTR [r9 + 64]
    vpor ymm8, ymm8, ymm9
    vpaddq ymm0, ymm0, ymm8
    vpand ymm8, ymm0, ymm12
    vpsrlw ymm9, ymm0, 4
    vpand ymm9, ymm9, ymm12
    vpshufb ymm8, ymm13, ymm8
    vpsllw ymm8, ymm8, 4
    vpshufb ymm9, ymm13, ymm9
    vpor ymm0, ymm8, ymm9
    vpshufb ymm0, ymm0, ymm14
    vpxor ymm8, ymm0, ymm15
    vpbroadcastq ymm9, QWORD PTR [r9 + 128]
    vpxor ymm9, ymm9, ymm15
    vpcmpgtq ymm8, ymm9, ymm8
    vpbroadcastq ymm9, QWORD PTR [r9 + 192]
    vpsubq ymm9, ymm9, ymm0
    vpxor ymm9, ymm9, ymm0
    vpand ymm9, ymm9, ymm8
    vpxor ymm0, ymm0, ymm9
    vpbroadcastq ymm8, QWORD PTR [r9 + 8]
    vpxor ymm1, ymm1, ymm8
    vpmuludq ymm8, ymm1, ymm1
    vpsrlq ymm9, ymm1, 32
    vpmuludq ymm9, ymm1, ymm9
    vpsllq ymm9, ymm9, 33
    vpaddq ymm8, ymm8, ymm9
    vpbroadcastq ymm9, QWORD PTR [r9 + 72]
    vpor ymm8, ymm8, ymm9
    vpaddq ymm1, ymm1, ymm8
    vpand ymm8, ymm1, ymm12
    vpsrlw ymm9, ymm1, 4
    vpand ymm9, ymm9, ymm12
    vpshufb ymm8, ymm13, ymm8
    vpsllw ymm8, ymm8, 4
    vpshufb ymm9, ymm13, ymm9
    vpor ymm1, ymm8, ymm9
    vpshufb ymm1, ymm1, ymm14
    vpsllq ymm8, ymm1, 11
    vpsrlq ymm9, ymm1, 53
    vpor ymm1, ymm8, ymm9
    vpxor ymm8, ymm1, ymm15
    vpbroadcastq ymm9, QWORD PTR [r9 + 136]
    vpxor ymm9, ymm9, ymm15
    vpcmpgtq ymm8, ymm9, ymm8
    vpbroadcastq ymm9, QWORD PTR [r9 + 200]
    vpsubq ymm9, ymm9, ymm1
    vpxor ymm9, ymm9, ymm1
    vpand ymm9, ymm9, ymm8
    vpxor ymm1, ymm1, ymm9
    vpbroadcastq ymm8, QWORD PTR [r9 + 16]
    vpxor ymm2, ymm2, ymm8
    vpmuludq ymm8, ymm2, ymm2
    vpsrlq ymm9, ymm2, 32
    vpmuludq ymm9, ymm2, ymm9
    vpsllq ymm9, ymm9, 33
    vpaddq ymm8, ymm8, ymm9
    vpbroadcastq ymm9, QWORD PTR [r9 + 80]
    vpor ymm8, ymm8, ymm9
    vpaddq ymm2, ymm2, ymm8
    vpand ymm8, ymm2, ymm12
    vpsrlw ymm9, ymm2, 4
    vpand ymm9, ymm9, ymm12
    vpshufb ymm8, ymm13, ymm8
    vpsllw ymm8, ymm8, 4
    vpshufb ymm9, ymm13, ymm9
    vpor ymm2, ymm8, ymm9
    vpshufb ymm2, ymm2, ymm14
    vpsllq ymm8, ymm2, 23
    vpsrlq ymm9, ymm2, 41
    vpor ymm2, ymm8, ymm9
    vpxor ymm8, ymm2, ymm15
    vpbroadcastq ymm9, QWORD PTR [r9 + 144]
    vpxor ymm9, ymm9, ymm15
    vpcmpgtq ymm8, ymm9, ymm8
    vpbroadcastq ymm9, QWORD PTR [r9 + 208]
    vpsubq ymm9, ymm9, ymm2
    vpxor ymm9, ymm9, ymm2
    vpand ymm9, ymm9, ymm8
    vpxor ymm2, ymm2, ymm9
    vpbroadcastq ymm8, QWORD PTR [r9 + 24]
    vpxor ymm3, ymm3, ymm8
    vpmuludq ymm8, ymm3, ymm3
    vpsrlq ymm9, ymm3, 32
    vpmuludq ymm9, ymm3, ymm9
    vpsllq ymm9, ymm9, 33
    vpaddq ymm8, ymm8, ymm9
    vpbroadcastq ymm9, QWORD PTR [r9 + 88]
    vpor ymm8, ymm8, ymm9
    vpaddq ymm3, ymm3, ymm8
    vpand ymm8, ymm3, ymm12
    vpsrlw ymm9, ymm3, 4
    vpand ymm9, ymm9, ymm12
    vpshufb ymm8, ymm13, ymm8
    vpsllw ymm8, ymm8, 4
    vpshufb ymm9, ymm13, ymm9
    vpor ymm3, ymm8, ymm9
    vpshufb ymm3, ymm3, ymm14
    vpsllq ymm8, ymm3, 37
    vpsrlq ymm9, ymm3, 27
    vpor ymm3, ymm8, ymm9
    vpxor ymm8, ymm3, ymm15
    vpbroadcastq ymm9, QWORD PTR [r9 + 152]
    vpxor ymm9, ymm9, ymm15
    vpcmpgtq ymm8, ymm9, ymm8
    vpbroadcastq ymm9, QWORD PTR [r9 + 216]
    vpsubq ymm9, ymm9, ymm3
    vpxor ymm9, ymm9, ymm3
    vpand ymm9, ymm9, ymm8
    vpxor ymm3, ymm3, ymm9
    vpbroadcastq ymm8, QWORD PTR [r9 + 32]
    vpxor ymm4, ymm4, ymm8
    vpmuludq ymm8, ymm4, ymm4
    vpsrlq ymm9, ymm4, 32
    vpmuludq ymm9, ymm4, ymm9
    vpsllq ymm9, ymm9, 33
    vpaddq ymm8, ymm8, ymm9
    vpbroadcastq ymm9, QWORD PTR [r9 + 96]
    vpor ymm8, ymm8, ymm9
    vpaddq ymm4, ymm4, ymm8
    vpand ymm8, ymm4, ymm12
    vpsrlw ymm9, ymm4, 4
    vpand ymm9, ymm9, ymm12
    vpshufb ymm8, ymm13, ymm8
    vpsllw ymm8, ymm8, 4
    vpshufb ymm9, ymm13, ymm9
    vpor ymm4, ymm8, ymm9
    vpshufb ymm4, ymm4, ymm14
    vpsllq ymm8, ymm4, 7
    vpsrlq ymm9, ymm4, 57
    vpor ymm4, ymm8, ymm9
    vpxor ymm8, ymm4, ymm15
    vpbroadcastq ymm9, QWORD PTR [r9 + 160]
    vpxor ymm9, ymm9, ymm15
    vpcmpgtq ymm8, ymm9, ymm8
    vpbroadcastq ymm9, QWORD PTR [r9 + 224]
    vpsubq ymm9, ymm9, ymm4
    vpxor ymm9, ymm9, ymm4
    vpand ymm9, ymm9, ymm8
    vpxor ymm4, ymm4, ymm9
    vpbroadcastq ymm8, QWORD PTR [r9 + 40]
    vpxor ymm5, ymm5, ymm8
    vpmuludq ymm8, ymm5, ymm5
    vpsrlq ymm9, ymm5, 32
    vpmuludq ymm9, ymm5, ymm9
    vpsllq ymm9, ymm9, 33
    vpaddq ymm8, ymm8, ymm9
    vpbroadcastq ymm9, QWORD PTR [r9 + 104]
    vpor ymm8, ymm8, ymm9
    vpaddq ymm5, ymm5, ymm8
    vpand ymm8, ymm5, ymm12
    vpsrlw ymm9, ymm5, 4
    vpand ymm9, ymm9, ymm12
    vpshufb ymm8, ymm13, ymm8
    vpsllw ymm8, ymm8, 4
    vpshufb ymm9, ymm13, ymm9
    vpor ymm5, ymm8, ymm9
    vpshufb ymm5, ymm5, ymm14
    vpsllq ymm8, ymm5, 19
    vpsrlq ymm9, ymm5, 45
    vpor ymm5, ymm8, ymm9
    vpxor ymm8, ymm5, ymm15
    vpbroadcastq ymm9, QWORD PTR [r9 + 168]
    vpxor ymm9, ymm9, ymm15
    vpcmpgtq ymm8, ymm9, ymm8
    vpbroadcastq ymm9, QWORD PTR [r9 + 232]
    vpsubq ymm9, ymm9, ymm5
    vpxor ymm9, ymm9, ymm5
    vpand ymm9, ymm9, ymm8
    vpxor ymm5, ymm5, ymm9
    vpbroadcastq ymm8, QWORD PTR [r9 + 48]
    vpxor ymm6, ymm6, ymm8
    vpmuludq ymm8, ymm6, ymm6
    vpsrlq ymm9, ymm6, 32
    vpmuludq ymm9, ymm6, ymm9
    vpsllq ymm9, ymm9, 33
    vpaddq ymm8, ymm8, ymm9
    vpbroadcastq ymm9, QWORD PTR [r9 + 112]
    vpor ymm8, ymm8, ymm9
    vpaddq ymm6, ymm6, ymm8
    vpand ymm8, ymm6, ymm12
    vpsrlw ymm9, ymm6, 4
    vpand ymm9, ymm9, ymm12
    vpshufb ymm8, ymm13, ymm8
    vpsllw ymm8, ymm8, 4
    vpshufb ymm9, ymm13, ymm9
    vpor ymm6, ymm8, ymm9
    vpshufb ymm6, ymm6, ymm14
    vpsllq ymm8, ymm6, 31
    vpsrlq ymm9, ymm6, 33
    vpor ymm6, ymm8, ymm9
    vpxor ymm8, ymm6, ymm15
    vpbroadcastq ymm9, QWORD PTR [r9 + 176]
    vpxor ymm9, ymm9, ymm15
    vpcmpgtq ymm8, ymm9, ymm8
    vpbroadcastq ymm9, QWORD PTR [r9 + 240]
    vpsubq ymm9, ymm9, ymm6
    vpxor ymm9, ymm9, ymm6
    vpand ymm9, ymm9, ymm8
    vpxor ymm6, ymm6, ymm9
    vpbroadcastq ymm8, QWORD PTR [r9 + 56]
    vpxor ymm7, ymm7, ymm8
    vpmuludq ymm8, ymm7, ymm7
    vpsrlq ymm9, ymm7, 32
    vpmuludq ymm9, ymm7, ymm9
    vpsllq ymm9, ymm9, 33
    vpaddq ymm8, ymm8, ymm9
    vpbroadcastq ymm9, QWORD PTR [r9 + 120]
    vpor ymm8, ymm8, ymm9
    vpaddq ymm7, ymm7, ymm8
    vpand ymm8, ymm7, ymm12
    vpsrlw ymm9, ymm7, 4
    vpand ymm9, ymm9, ymm12
    vpshufb ymm8, ymm13, ymm8
    vpsllw ymm8, ymm8, 4
    vpshufb ymm9, ymm13, ymm9
    vpor ymm7, ymm8, ymm9
    vpshufb ymm7, ymm7, ymm14
    vpsllq ymm8, ymm7, 43
    vpsrlq ymm9, ymm7, 21
    vpor ymm7, ymm8, ymm9
    vpxor ymm8, ymm7, ymm15
    vpbroadcastq ymm9, QWORD PTR [r9 + 184]
    vpxor ymm9, ymm9, ymm15
    vpcmpgtq ymm8, ymm9, ymm8
    vpbroadcastq ymm9, QWORD PTR [r9 + 248]
    vpsubq ymm9, ymm9, ymm7
    vpxor ymm9, ymm9, ymm7
    vpand ymm9, ymm9, ymm8
    vpxor ymm7, ymm7, ymm9
    vpbroadcastq ymm10, QWORD PTR [r9 + 256]
    vpxor ymm10, ymm10, ymm15
    vpaddq ymm8, ymm0, ymm1
    vpxor ymm9, ymm8, ymm15
    vpcmpgtq ymm9, ymm10, ymm9
    vpxor ymm0, ymm0, ymm1
    vpand ymm0, ymm0, ymm9
    vpxor ymm1, ymm1, ymm0
    vmovdqa ymm0, ymm8
    vpsllq ymm8, ymm1, 13
    vpsrlq ymm1, ymm1, 51
    vpor ymm1, ymm1, ymm8
    vpxor ymm1, ymm1, ymm0
    vpaddq ymm8, ymm2, ymm3
    vpxor ymm9, ymm8, ymm15
    vpcmpgtq ymm9, ymm10, ymm9
    vpxor ymm2, ymm2, ymm3
    vpand ymm2, ymm2, ymm9
    vpxor ymm3, ymm3, ymm2
    vmovdqa ymm2, ymm8
    vpsllq ymm8, ymm3, 29
    vpsrlq ymm3, ymm3, 35
    vpor ymm3, ymm3, ymm8
    vpxor ymm3, ymm3, ymm2
    vpaddq ymm8, ymm4, ymm5
    vpxor ymm9, ymm8, ymm15
    vpcmpgtq ymm9, ymm10, ymm9
    vpxor ymm4, ymm4, ymm5
    vpand ymm4, ymm4, ymm9
    vpxor ymm5, ymm5, ymm4
    vmovdqa ymm4, ymm8
    vpsllq ymm8, ymm5, 41
    vpsrlq ymm5, ymm5, 23
    vpor ymm5, ymm5, ymm8
    vpxor ymm5, ymm5, ymm4
    vpaddq ymm8, ymm6, ymm7
    vpxor ymm9, ymm8, ymm15
    vpcmpgtq ymm9, ymm10, ymm9
    vpxor ymm6, ymm6, ymm7
    vpand ymm6, ymm6, ymm9
    vpxor ymm7, ymm7, ymm6
    vmovdqa ymm6, ymm8
    vpsllq ymm8, ymm7, 53
    vpsrlq ymm7, ymm7, 11
    vpor ymm7, ymm7, ymm8
    vpxor ymm7, ymm7, ymm6
    vpaddq ymm0, ymm0, ymm2
    vpsllq ymm8, ymm2, 17
    vpsrlq ymm2, ymm2, 47
    vpor ymm2, ymm2, ymm8
    vpxor ymm2, ymm2, ymm0
    vpaddq ymm1, ymm1, ymm3
    vpsllq ymm8, ymm3, 31
    vpsrlq ymm3, ymm3, 33
    vpor ymm3, ymm3, ymm8
    vpxor ymm3, ymm3, ymm1
    vpaddq ymm4, ymm4, ymm6
    vpsllq ymm8, ymm6, 47
    vpsrlq ymm6, ymm6, 17
    vpor ymm6, ymm6, ymm8
    vpxor ymm6, ymm6, ymm4
    vpaddq ymm5, ymm5, ymm7
    vpsllq ymm8, ymm7, 59
    vpsrlq ymm7, ymm7, 5
    vpor ymm7, ymm7, ymm8
    vpxor ymm7, ymm7, ymm5
    vpaddq ymm0, ymm0, ymm4
    vpsllq ymm8, ymm4, 19
    vpsrlq ymm4, ymm4, 45
    vpor ymm4, ymm4, ymm8
    vpxor ymm4, ymm4, ymm0
    vpaddq ymm1, ymm1, ymm5
    vpsllq ymm8, ymm5, 37
    vpsrlq ymm5, ymm5, 27
    vpor ymm5, ymm5, ymm8
    vpxor ymm5, ymm5, ymm1
    vpaddq ymm2, ymm2, ymm6
    vpsllq ymm8, ymm6, 43
    vpsrlq ymm6, ymm6, 21
    vpor ymm6, ymm6, ymm8
    vpxor ymm6, ymm6, ymm2
    vpaddq ymm3, ymm3, ymm7
    vpsllq ymm8, ymm7, 61
    vpsrlq ymm7, ymm7, 3
    vpor ymm7, ymm7, ymm8
    vpxor ymm7, ymm7, ymm3
    add r9, 320
    dec r10
    jnz ctr4x_avx2_rnd
    vpunpcklqdq ymm8, ymm0, ymm1
    vpunpckhqdq ymm9, ymm0, ymm1
    vpunpcklqdq ymm10, ymm2, ymm3
    vpunpckhqdq ymm0, ymm2, ymm3
    vperm2i128 ymm1, ymm8, ymm10, 32
    vperm2i128 ymm2, ymm9, ymm0, 32
    vperm2i128 ymm3, ymm8, ymm10, 49
    vperm2i128 ymm4, ymm9, ymm0, 49
    vmovdqu ymm5, YMMWORD PTR [rsi]
    vmovdqu ymm6, YMMWORD PTR [rsi + 32]
    vmovdqu ymm7, YMMWORD PTR [rsi + 64]
    vmovdqu ymm8, YMMWORD PTR [rsi + 96]
    vpxor ymm5, ymm5, ymm1
    vpxor ymm6, ymm6, ymm2
    vpxor ymm7, ymm7, ymm3
    vpxor ymm8, ymm8, ymm4
    vmovdqu YMMWORD PTR [rsi], ymm5
    vmovdqu YMMWORD PTR [rsi + 32], ymm6
    vmovdqu YMMWORD PTR [rsi + 64], ymm7
    vmovdqu YMMWORD PTR [rsi + 96], ymm8
    add rsi, 128
    dec rcx
    jnz ctr4x_avx2_quad
ctr4x_avx2_done:
    vpxor ymm0, ymm0, ymm0
    vpxor ymm1, ymm1, ymm1
    vpxor ymm2, ymm2, ymm2
    vpxor ymm3, ymm3, ymm3
    vpxor ymm4, ymm4, ymm4
    vpxor ymm5, ymm5, ymm5
    vpxor ymm6, ymm6, ymm6
    vpxor ymm7, ymm7, ymm7
    vpxor ymm8, ymm8, ymm8
    vpxor ymm9, ymm9, ymm9
    vpxor ymm10, ymm10, ymm10
    vpxor ymm11, ymm11, ymm11
    vpxor ymm12, ymm12, ymm12
    vpxor ymm13, ymm13, ymm13
    vpxor ymm14, ymm14, ymm14
    vpxor ymm15, ymm15, ymm15
    vmovdqu xmm6, XMMWORD PTR [rsp + 16]
    mov QWORD PTR [rsp + 16], 0
    mov QWORD PTR [rsp + 24], 0
    vmovdqu xmm7, XMMWORD PTR [rsp + 32]
    mov QWORD PTR [rsp + 32], 0
    mov QWORD PTR [rsp + 40], 0
    vmovdqu xmm8, XMMWORD PTR [rsp + 48]
    mov QWORD PTR [rsp + 48], 0
    mov QWORD PTR [rsp + 56], 0
    vmovdqu xmm9, XMMWORD PTR [rsp + 64]
    mov QWORD PTR [rsp + 64], 0
    mov QWORD PTR [rsp + 72], 0
    vmovdqu xmm10, XMMWORD PTR [rsp + 80]
    mov QWORD PTR [rsp + 80], 0
    mov QWORD PTR [rsp + 88], 0
    vmovdqu xmm11, XMMWORD PTR [rsp + 96]
    mov QWORD PTR [rsp + 96], 0
    mov QWORD PTR [rsp + 104], 0
    vmovdqu xmm12, XMMWORD PTR [rsp + 112]
    mov QWORD PTR [rsp + 112], 0
    mov QWORD PTR [rsp + 120], 0
    vmovdqu xmm13, XMMWORD PTR [rsp + 128]
    mov QWORD PTR [rsp + 128], 0
    mov QWORD PTR [rsp + 136], 0
    vmovdqu xmm14, XMMWORD PTR [rsp + 144]
    mov QWORD PTR [rsp + 144], 0
    mov QWORD PTR [rsp + 152], 0
    vmovdqu xmm15, XMMWORD PTR [rsp + 160]
    mov QWORD PTR [rsp + 160], 0
    mov QWORD PTR [rsp + 168], 0
    mov rdi, QWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov rsi, QWORD PTR [rsp + 8]
    mov QWORD PTR [rsp + 8], 0
    add rsp, 184
    xor rcx, rcx
    xor rdx, rdx
    xor r8, r8
    xor r9, r9
    xor r10, r10
    vzeroupper
    ret
ohqc_origami_counter_xor4x_avx2 ENDP

PUBLIC ohqc_origami_counter_xor_pclmul
ALIGN 16
ohqc_origami_counter_xor_pclmul PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 88
    mov QWORD PTR [rsp + 0], rdi
    mov QWORD PTR [rsp + 8], rsi
    movdqu XMMWORD PTR [rsp + 16], xmm6
    movdqu XMMWORD PTR [rsp + 32], xmm7
    movdqu XMMWORD PTR [rsp + 48], xmm8
    movdqu XMMWORD PTR [rsp + 64], xmm9
    mov rdi, rcx
    mov rsi, rdx
    mov r10, r8
    movq xmm8, r9
    mov rax, QWORD PTR [rsp + 128]
    mov r9, QWORD PTR [rsp + 136]
    movdqa xmm5, XMMWORD PTR [r9]
    movdqa xmm6, XMMWORD PTR [r9 + 32]
    movdqa xmm7, XMMWORD PTR [r9 + 64]
    lea r8, [r9 + 576]
    test rax, rax
    jz ctr_pclmul_done
    movq xmm9, rax
ctr_pclmul_blk:
    movdqu xmm0, XMMWORD PTR [rsi]
    movdqu xmm1, XMMWORD PTR [rsi + 16]
    movdqu xmm2, XMMWORD PTR [rsi + 32]
    movdqu xmm3, XMMWORD PTR [rsi + 48]
    movdqu XMMWORD PTR [rdi], xmm0
    movdqu XMMWORD PTR [rdi + 16], xmm1
    movdqu XMMWORD PTR [rdi + 32], xmm2
    movdqu XMMWORD PTR [rdi + 48], xmm3
    movq rcx, xmm8
    xor QWORD PTR [rdi + 32], rcx
    movdqa xmm0, xmm8
    movdqa xmm1, xmm0
    pand xmm1, xmm5
    psrlw xmm0, 4
    pand xmm0, xmm5
    movdqa xmm2, xmm6
    pshufb xmm2, xmm1
    psllw xmm2, 4
    movdqa xmm3, xmm6
    pshufb xmm3, xmm0
    por xmm2, xmm3
    pshufb xmm2, xmm7
    movq rax, xmm2
    xor QWORD PTR [rdi + 40], rax
    inc rcx
    movq xmm8, rcx
    mov r9, 16
ctr_pclmul_rnd:
    mov rax, QWORD PTR [rdi]
    xor rax, QWORD PTR [r8]
    mov rdx, rax
    imul rdx, rdx
    or rdx, QWORD PTR [r8 + 64]
    add rax, rdx
    mov QWORD PTR [rdi], rax
    mov rax, QWORD PTR [rdi + 8]
    xor rax, QWORD PTR [r8 + 8]
    mov rdx, rax
    imul rdx, rdx
    or rdx, QWORD PTR [r8 + 72]
    add rax, rdx
    mov QWORD PTR [rdi + 8], rax
    mov rax, QWORD PTR [rdi + 16]
    xor rax, QWORD PTR [r8 + 16]
    mov rdx, rax
    imul rdx, rdx
    or rdx, QWORD PTR [r8 + 80]
    add rax, rdx
    mov QWORD PTR [rdi + 16], rax
    mov rax, QWORD PTR [rdi + 24]
    xor rax, QWORD PTR [r8 + 24]
    mov rdx, rax
    imul rdx, rdx
    or rdx, QWORD PTR [r8 + 88]
    add rax, rdx
    mov QWORD PTR [rdi + 24], rax
    mov rax, QWORD PTR [rdi + 32]
    xor rax, QWORD PTR [r8 + 32]
    mov rdx, rax
    imul rdx, rdx
    or rdx, QWORD PTR [r8 + 96]
    add rax, rdx
    mov QWORD PTR [rdi + 32], rax
    mov rax, QWORD PTR [rdi + 40]
    xor rax, QWORD PTR [r8 + 40]
    mov rdx, rax
    imul rdx, rdx
    or rdx, QWORD PTR [r8 + 104]
    add rax, rdx
    mov QWORD PTR [rdi + 40], rax
    mov rax, QWORD PTR [rdi + 48]
    xor rax, QWORD PTR [r8 + 48]
    mov rdx, rax
    imul rdx, rdx
    or rdx, QWORD PTR [r8 + 112]
    add rax, rdx
    mov QWORD PTR [rdi + 48], rax
    mov rax, QWORD PTR [rdi + 56]
    xor rax, QWORD PTR [r8 + 56]
    mov rdx, rax
    imul rdx, rdx
    or rdx, QWORD PTR [r8 + 120]
    add rax, rdx
    mov QWORD PTR [rdi + 56], rax
    movdqu xmm0, XMMWORD PTR [rdi]
    movdqa xmm1, xmm0
    pand xmm1, xmm5
    movdqa xmm2, xmm0
    psrlw xmm2, 4
    pand xmm2, xmm5
    movdqa xmm3, xmm6
    pshufb xmm3, xmm1
    psllw xmm3, 4
    movdqa xmm4, xmm6
    pshufb xmm4, xmm2
    por xmm3, xmm4
    pshufb xmm3, xmm7
    movdqu XMMWORD PTR [rdi], xmm3
    movdqu xmm0, XMMWORD PTR [rdi + 16]
    movdqa xmm1, xmm0
    pand xmm1, xmm5
    movdqa xmm2, xmm0
    psrlw xmm2, 4
    pand xmm2, xmm5
    movdqa xmm3, xmm6
    pshufb xmm3, xmm1
    psllw xmm3, 4
    movdqa xmm4, xmm6
    pshufb xmm4, xmm2
    por xmm3, xmm4
    pshufb xmm3, xmm7
    movdqu XMMWORD PTR [rdi + 16], xmm3
    movdqu xmm0, XMMWORD PTR [rdi + 32]
    movdqa xmm1, xmm0
    pand xmm1, xmm5
    movdqa xmm2, xmm0
    psrlw xmm2, 4
    pand xmm2, xmm5
    movdqa xmm3, xmm6
    pshufb xmm3, xmm1
    psllw xmm3, 4
    movdqa xmm4, xmm6
    pshufb xmm4, xmm2
    por xmm3, xmm4
    pshufb xmm3, xmm7
    movdqu XMMWORD PTR [rdi + 32], xmm3
    movdqu xmm0, XMMWORD PTR [rdi + 48]
    movdqa xmm1, xmm0
    pand xmm1, xmm5
    movdqa xmm2, xmm0
    psrlw xmm2, 4
    pand xmm2, xmm5
    movdqa xmm3, xmm6
    pshufb xmm3, xmm1
    psllw xmm3, 4
    movdqa xmm4, xmm6
    pshufb xmm4, xmm2
    por xmm3, xmm4
    pshufb xmm3, xmm7
    movdqu XMMWORD PTR [rdi + 48], xmm3
    mov rax, QWORD PTR [rdi]
    mov rcx, QWORD PTR [r8 + 192]
    sub rcx, rax
    cmp rax, QWORD PTR [r8 + 128]
    sbb rdx, rdx
    xor rcx, rax
    and rcx, rdx
    xor rax, rcx
    mov QWORD PTR [rdi], rax
    mov rax, QWORD PTR [rdi + 8]
    rol rax, 11
    mov rcx, QWORD PTR [r8 + 200]
    sub rcx, rax
    cmp rax, QWORD PTR [r8 + 136]
    sbb rdx, rdx
    xor rcx, rax
    and rcx, rdx
    xor rax, rcx
    mov QWORD PTR [rdi + 8], rax
    mov rax, QWORD PTR [rdi + 16]
    rol rax, 23
    mov rcx, QWORD PTR [r8 + 208]
    sub rcx, rax
    cmp rax, QWORD PTR [r8 + 144]
    sbb rdx, rdx
    xor rcx, rax
    and rcx, rdx
    xor rax, rcx
    mov QWORD PTR [rdi + 16], rax
    mov rax, QWORD PTR [rdi + 24]
    rol rax, 37
    mov rcx, QWORD PTR [r8 + 216]
    sub rcx, rax
    cmp rax, QWORD PTR [r8 + 152]
    sbb rdx, rdx
    xor rcx, rax
    and rcx, rdx
    xor rax, rcx
    mov QWORD PTR [rdi + 24], rax
    mov rax, QWORD PTR [rdi + 32]
    rol rax, 7
    mov rcx, QWORD PTR [r8 + 224]
    sub rcx, rax
    cmp rax, QWORD PTR [r8 + 160]
    sbb rdx, rdx
    xor rcx, rax
    and rcx, rdx
    xor rax, rcx
    mov QWORD PTR [rdi + 32], rax
    mov rax, QWORD PTR [rdi + 40]
    rol rax, 19
    mov rcx, QWORD PTR [r8 + 232]
    sub rcx, rax
    cmp rax, QWORD PTR [r8 + 168]
    sbb rdx, rdx
    xor rcx, rax
    and rcx, rdx
    xor rax, rcx
    mov QWORD PTR [rdi + 40], rax
    mov rax, QWORD PTR [rdi + 48]
    rol rax, 31
    mov rcx, QWORD PTR [r8 + 240]
    sub rcx, rax
    cmp rax, QWORD PTR [r8 + 176]
    sbb rdx, rdx
    xor rcx, rax
    and rcx, rdx
    xor rax, rcx
    mov QWORD PTR [rdi + 48], rax
    mov rax, QWORD PTR [rdi + 56]
    rol rax, 43
    mov rcx, QWORD PTR [r8 + 248]
    sub rcx, rax
    cmp rax, QWORD PTR [r8 + 184]
    sbb rdx, rdx
    xor rcx, rax
    and rcx, rdx
    xor rax, rcx
    mov QWORD PTR [rdi + 56], rax
    mov rax, QWORD PTR [rdi]
    mov rcx, QWORD PTR [rdi + 8]
    lea rdx, [rax + rcx]
    cmp rdx, QWORD PTR [r8 + 256]
    sbb r11, r11
    mov rdx, rax
    xor rdx, rcx
    and rdx, r11
    xor rax, rdx
    xor rcx, rdx
    add rax, rcx
    rol rcx, 13
    xor rcx, rax
    mov QWORD PTR [rdi], rax
    mov QWORD PTR [rdi + 8], rcx
    mov rax, QWORD PTR [rdi + 16]
    mov rcx, QWORD PTR [rdi + 24]
    lea rdx, [rax + rcx]
    cmp rdx, QWORD PTR [r8 + 256]
    sbb r11, r11
    mov rdx, rax
    xor rdx, rcx
    and rdx, r11
    xor rax, rdx
    xor rcx, rdx
    add rax, rcx
    rol rcx, 29
    xor rcx, rax
    mov QWORD PTR [rdi + 16], rax
    mov QWORD PTR [rdi + 24], rcx
    mov rax, QWORD PTR [rdi + 32]
    mov rcx, QWORD PTR [rdi + 40]
    lea rdx, [rax + rcx]
    cmp rdx, QWORD PTR [r8 + 256]
    sbb r11, r11
    mov rdx, rax
    xor rdx, rcx
    and rdx, r11
    xor rax, rdx
    xor rcx, rdx
    add rax, rcx
    rol rcx, 41
    xor rcx, rax
    mov QWORD PTR [rdi + 32], rax
    mov QWORD PTR [rdi + 40], rcx
    mov rax, QWORD PTR [rdi + 48]
    mov rcx, QWORD PTR [rdi + 56]
    lea rdx, [rax + rcx]
    cmp rdx, QWORD PTR [r8 + 256]
    sbb r11, r11
    mov rdx, rax
    xor rdx, rcx
    and rdx, r11
    xor rax, rdx
    xor rcx, rdx
    add rax, rcx
    rol rcx, 53
    xor rcx, rax
    mov QWORD PTR [rdi + 48], rax
    mov QWORD PTR [rdi + 56], rcx
    mov rax, QWORD PTR [rdi]
    mov rcx, QWORD PTR [rdi + 16]
    add rax, rcx
    rol rcx, 17
    xor rcx, rax
    mov QWORD PTR [rdi], rax
    mov QWORD PTR [rdi + 16], rcx
    mov rax, QWORD PTR [rdi + 8]
    mov rcx, QWORD PTR [rdi + 24]
    add rax, rcx
    rol rcx, 31
    xor rcx, rax
    mov QWORD PTR [rdi + 8], rax
    mov QWORD PTR [rdi + 24], rcx
    mov rax, QWORD PTR [rdi + 32]
    mov rcx, QWORD PTR [rdi + 48]
    add rax, rcx
    rol rcx, 47
    xor rcx, rax
    mov QWORD PTR [rdi + 32], rax
    mov QWORD PTR [rdi + 48], rcx
    mov rax, QWORD PTR [rdi + 40]
    mov rcx, QWORD PTR [rdi + 56]
    add rax, rcx
    rol rcx, 59
    xor rcx, rax
    mov QWORD PTR [rdi + 40], rax
    mov QWORD PTR [rdi + 56], rcx
    mov rax, QWORD PTR [rdi]
    mov rcx, QWORD PTR [rdi + 32]
    add rax, rcx
    rol rcx, 19
    xor rcx, rax
    mov QWORD PTR [rdi], rax
    mov QWORD PTR [rdi + 32], rcx
    mov rax, QWORD PTR [rdi + 8]
    mov rcx, QWORD PTR [rdi + 40]
    add rax, rcx
    rol rcx, 37
    xor rcx, rax
    mov QWORD PTR [rdi + 8], rax
    mov QWORD PTR [rdi + 40], rcx
    mov rax, QWORD PTR [rdi + 16]
    mov rcx, QWORD PTR [rdi + 48]
    add rax, rcx
    rol rcx, 43
    xor rcx, rax
    mov QWORD PTR [rdi + 16], rax
    mov QWORD PTR [rdi + 48], rcx
    mov rax, QWORD PTR [rdi + 24]
    mov rcx, QWORD PTR [rdi + 56]
    add rax, rcx
    rol rcx, 61
    xor rcx, rax
    mov QWORD PTR [rdi + 24], rax
    mov QWORD PTR [rdi + 56], rcx
    add r8, 320
    dec r9
    jnz ctr_pclmul_rnd
    sub r8, 5120
    movdqu xmm0, XMMWORD PTR [rdi]
    movdqu xmm1, XMMWORD PTR [rdi + 16]
    movdqu xmm2, XMMWORD PTR [r10]
    movdqu xmm3, XMMWORD PTR [r10 + 16]
    pxor xmm2, xmm0
    pxor xmm3, xmm1
    movdqu XMMWORD PTR [r10], xmm2
    movdqu XMMWORD PTR [r10 + 16], xmm3
    add r10, 32
    movq rax, xmm9
    dec rax
    movq xmm9, rax
    jnz ctr_pclmul_blk
    pxor xmm0, xmm0
    movdqu XMMWORD PTR [rdi], xmm0
    movdqu XMMWORD PTR [rdi + 16], xmm0
    movdqu XMMWORD PTR [rdi + 32], xmm0
    movdqu XMMWORD PTR [rdi + 48], xmm0
ctr_pclmul_done:
    pxor xmm0, xmm0
    pxor xmm1, xmm1
    pxor xmm2, xmm2
    pxor xmm3, xmm3
    pxor xmm4, xmm4
    pxor xmm5, xmm5
    pxor xmm6, xmm6
    pxor xmm7, xmm7
    pxor xmm8, xmm8
    pxor xmm9, xmm9
    movdqu xmm6, XMMWORD PTR [rsp + 16]
    mov QWORD PTR [rsp + 16], 0
    mov QWORD PTR [rsp + 24], 0
    movdqu xmm7, XMMWORD PTR [rsp + 32]
    mov QWORD PTR [rsp + 32], 0
    mov QWORD PTR [rsp + 40], 0
    movdqu xmm8, XMMWORD PTR [rsp + 48]
    mov QWORD PTR [rsp + 48], 0
    mov QWORD PTR [rsp + 56], 0
    movdqu xmm9, XMMWORD PTR [rsp + 64]
    mov QWORD PTR [rsp + 64], 0
    mov QWORD PTR [rsp + 72], 0
    mov rdi, QWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov rsi, QWORD PTR [rsp + 8]
    mov QWORD PTR [rsp + 8], 0
    add rsp, 88
    xor r10, r10
    xor r11, r11
    xor r8, r8
    xor r9, r9
    xor rax, rax
    xor rcx, rcx
    xor rdx, rdx
    ret
ohqc_origami_counter_xor_pclmul ENDP

PUBLIC ohqc_scatter_support_avx512
ALIGN 16
ohqc_scatter_support_avx512 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 24
    mov QWORD PTR [rsp + 0], rdi
    mov QWORD PTR [rsp + 8], rsi
    mov rdi, rcx
    mov rsi, rdx
    mov rdx, r8
    mov rcx, r9
    mov r8, QWORD PTR [rsp + 64]
    mov r9, QWORD PTR [rsp + 72]
    vmovdqa64 zmm2, ZMMWORD PTR [r9]
    vmovdqa64 zmm3, ZMMWORD PTR [r9 + 64]
    mov eax, 16
    vmovq xmm0, rax
    vpbroadcastq zmm16, xmm0
    test rsi, rsi
    jz scat512_done
scat512_w_loop:
    vpxord zmm0, zmm0, zmm0
    vpxord zmm1, zmm1, zmm1
    test r8, r8
    jz scat512_store
    mov r9, rdx
    mov r10, rcx
    mov r11, r8
scat512_k_loop:
    mov eax, DWORD PTR [r9]
    vmovq xmm4, rax
    vpbroadcastq zmm4, xmm4
    vpbroadcastq zmm5, QWORD PTR [r10]
    vpcmpeqq k1, zmm4, zmm2
    vpcmpeqq k2, zmm4, zmm3
    vporq zmm0{k1}, zmm0, zmm5
    vporq zmm1{k2}, zmm1, zmm5
    add r9, 4
    add r10, 8
    dec r11
    jnz scat512_k_loop
scat512_store:
    vmovdqu64 ZMMWORD PTR [rdi], zmm0
    vmovdqu64 ZMMWORD PTR [rdi + 64], zmm1
    vpaddq zmm2, zmm2, zmm16
    vpaddq zmm3, zmm3, zmm16
    add rdi, 128
    dec rsi
    jnz scat512_w_loop
scat512_done:
    kxorw k1, k1, k1
    kxorw k2, k2, k2
    vpxord zmm0, zmm0, zmm0
    vpxord zmm1, zmm1, zmm1
    vpxord zmm2, zmm2, zmm2
    vpxord zmm3, zmm3, zmm3
    vpxord zmm4, zmm4, zmm4
    vpxord zmm5, zmm5, zmm5
    vpxord zmm16, zmm16, zmm16
    mov rdi, QWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov rsi, QWORD PTR [rsp + 8]
    mov QWORD PTR [rsp + 8], 0
    add rsp, 24
    xor rax, rax
    xor rcx, rcx
    xor rdx, rdx
    xor r8, r8
    xor r9, r9
    xor r10, r10
    xor r11, r11
    vzeroupper
    ret
ohqc_scatter_support_avx512 ENDP

PUBLIC ohqc_scatter_support_avx2
ALIGN 16
ohqc_scatter_support_avx2 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 72
    mov QWORD PTR [rsp + 0], rdi
    mov QWORD PTR [rsp + 8], rsi
    vmovdqu XMMWORD PTR [rsp + 16], xmm6
    vmovdqu XMMWORD PTR [rsp + 32], xmm7
    vmovdqu XMMWORD PTR [rsp + 48], xmm8
    mov rdi, rcx
    mov rsi, rdx
    mov rdx, r8
    mov rcx, r9
    mov r8, QWORD PTR [rsp + 112]
    mov r9, QWORD PTR [rsp + 120]
    vmovdqa ymm2, YMMWORD PTR [r9]
    vmovdqa ymm3, YMMWORD PTR [r9 + 32]
    mov eax, 8
    vmovq xmm8, rax
    vpbroadcastq ymm8, xmm8
    test rsi, rsi
    jz scat256_done
scat256_w_loop:
    vpxor ymm0, ymm0, ymm0
    vpxor ymm1, ymm1, ymm1
    test r8, r8
    jz scat256_store
    mov r9, rdx
    mov r10, rcx
    mov r11, r8
scat256_k_loop:
    mov eax, DWORD PTR [r9]
    vmovq xmm4, rax
    vpbroadcastq ymm4, xmm4
    vpbroadcastq ymm5, QWORD PTR [r10]
    vpcmpeqq ymm6, ymm4, ymm2
    vpcmpeqq ymm7, ymm4, ymm3
    vpand ymm6, ymm6, ymm5
    vpand ymm7, ymm7, ymm5
    vpor ymm0, ymm0, ymm6
    vpor ymm1, ymm1, ymm7
    add r9, 4
    add r10, 8
    dec r11
    jnz scat256_k_loop
scat256_store:
    vmovdqu YMMWORD PTR [rdi], ymm0
    vmovdqu YMMWORD PTR [rdi + 32], ymm1
    vpaddq ymm2, ymm2, ymm8
    vpaddq ymm3, ymm3, ymm8
    add rdi, 64
    dec rsi
    jnz scat256_w_loop
scat256_done:
    vpxor ymm0, ymm0, ymm0
    vpxor ymm1, ymm1, ymm1
    vpxor ymm2, ymm2, ymm2
    vpxor ymm3, ymm3, ymm3
    vpxor ymm4, ymm4, ymm4
    vpxor ymm5, ymm5, ymm5
    vpxor ymm6, ymm6, ymm6
    vpxor ymm7, ymm7, ymm7
    vpxor ymm8, ymm8, ymm8
    vmovdqu xmm6, XMMWORD PTR [rsp + 16]
    mov QWORD PTR [rsp + 16], 0
    mov QWORD PTR [rsp + 24], 0
    vmovdqu xmm7, XMMWORD PTR [rsp + 32]
    mov QWORD PTR [rsp + 32], 0
    mov QWORD PTR [rsp + 40], 0
    vmovdqu xmm8, XMMWORD PTR [rsp + 48]
    mov QWORD PTR [rsp + 48], 0
    mov QWORD PTR [rsp + 56], 0
    mov rdi, QWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov rsi, QWORD PTR [rsp + 8]
    mov QWORD PTR [rsp + 8], 0
    add rsp, 72
    xor rax, rax
    xor rcx, rcx
    xor rdx, rdx
    xor r8, r8
    xor r9, r9
    xor r10, r10
    xor r11, r11
    vzeroupper
    ret
ohqc_scatter_support_avx2 ENDP

PUBLIC ohqc_scatter_support_sse41
ALIGN 16
ohqc_scatter_support_sse41 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 56
    mov QWORD PTR [rsp + 0], rdi
    mov QWORD PTR [rsp + 8], rsi
    movdqu XMMWORD PTR [rsp + 16], xmm6
    movdqu XMMWORD PTR [rsp + 32], xmm7
    mov rdi, rcx
    mov rsi, rdx
    mov rdx, r8
    mov rcx, r9
    mov r8, QWORD PTR [rsp + 96]
    mov r9, QWORD PTR [rsp + 104]
    movdqa xmm2, XMMWORD PTR [r9]
    movdqa xmm3, XMMWORD PTR [r9 + 16]
    mov eax, 4
    movq xmm7, rax
    pshufd xmm7, xmm7, 68
    test rsi, rsi
    jz scat128_done
scat128_w_loop:
    pxor xmm0, xmm0
    pxor xmm1, xmm1
    test r8, r8
    jz scat128_store
    mov r9, rdx
    mov r10, rcx
    mov r11, r8
scat128_k_loop:
    mov eax, DWORD PTR [r9]
    movq xmm4, rax
    pshufd xmm4, xmm4, 68
    movq xmm5, QWORD PTR [r10]
    pshufd xmm5, xmm5, 68
    movdqa xmm6, xmm4
    pcmpeqq xmm6, xmm2
    pand xmm6, xmm5
    por xmm0, xmm6
    pcmpeqq xmm4, xmm3
    pand xmm4, xmm5
    por xmm1, xmm4
    add r9, 4
    add r10, 8
    dec r11
    jnz scat128_k_loop
scat128_store:
    movdqu XMMWORD PTR [rdi], xmm0
    movdqu XMMWORD PTR [rdi + 16], xmm1
    paddq xmm2, xmm7
    paddq xmm3, xmm7
    add rdi, 32
    dec rsi
    jnz scat128_w_loop
scat128_done:
    pxor xmm0, xmm0
    pxor xmm1, xmm1
    pxor xmm2, xmm2
    pxor xmm3, xmm3
    pxor xmm4, xmm4
    pxor xmm5, xmm5
    pxor xmm6, xmm6
    pxor xmm7, xmm7
    movdqu xmm6, XMMWORD PTR [rsp + 16]
    mov QWORD PTR [rsp + 16], 0
    mov QWORD PTR [rsp + 24], 0
    movdqu xmm7, XMMWORD PTR [rsp + 32]
    mov QWORD PTR [rsp + 32], 0
    mov QWORD PTR [rsp + 40], 0
    mov rdi, QWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov rsi, QWORD PTR [rsp + 8]
    mov QWORD PTR [rsp + 8], 0
    add rsp, 56
    xor rax, rax
    xor rcx, rcx
    xor rdx, rdx
    xor r8, r8
    xor r9, r9
    xor r10, r10
    xor r11, r11
    ret
ohqc_scatter_support_sse41 ENDP

PUBLIC ohqc_gf256_rs_encode_gfni
ALIGN 16
ohqc_gf256_rs_encode_gfni PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    mov r10, rcx
    mov rax, r8
    mov r8, rdx
    mov r11, r9
    mov r9, rax
    vpxord zmm0, zmm0, zmm0
    vpxord zmm16, zmm16, zmm16
    vmovdqu64 zmm1, ZMMWORD PTR [r11]
    test r9, r9
    jz rs_enc_gfni_done
rs_enc_gfni_loop:
    dec r9
    vextracti32x4 xmm2, zmm0, 3
    vpextrb eax, xmm2, 15
    movzx ecx, BYTE PTR [r8 + r9]
    xor eax, ecx
    vpbroadcastb zmm2, eax
    valignq zmm3, zmm0, zmm16, 6
    vpalignr zmm0, zmm0, zmm3, 15
    vgf2p8mulb zmm2, zmm2, zmm1
    vpxorq zmm0, zmm0, zmm2
    test r9, r9
    jnz rs_enc_gfni_loop
rs_enc_gfni_done:
    vmovdqu64 ZMMWORD PTR [r10], zmm0
    vpxord zmm0, zmm0, zmm0
    vpxord zmm1, zmm1, zmm1
    vpxord zmm2, zmm2, zmm2
    vpxord zmm3, zmm3, zmm3
    vpxord zmm16, zmm16, zmm16
    xor rax, rax
    xor rcx, rcx
    xor rdx, rdx
    xor r8, r8
    xor r9, r9
    xor r10, r10
    xor r11, r11
    vzeroupper
    ret
ohqc_gf256_rs_encode_gfni ENDP

PUBLIC ohqc_rs_decode_ct_gfni
ALIGN 16
ohqc_rs_decode_ct_gfni PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 184
    mov QWORD PTR [rsp + 0], rdi
    mov QWORD PTR [rsp + 8], rsi
    vmovdqu XMMWORD PTR [rsp + 16], xmm6
    vmovdqu XMMWORD PTR [rsp + 32], xmm7
    vmovdqu XMMWORD PTR [rsp + 48], xmm8
    vmovdqu XMMWORD PTR [rsp + 64], xmm9
    vmovdqu XMMWORD PTR [rsp + 80], xmm10
    vmovdqu XMMWORD PTR [rsp + 96], xmm11
    vmovdqu XMMWORD PTR [rsp + 112], xmm12
    vmovdqu XMMWORD PTR [rsp + 128], xmm13
    vmovdqu XMMWORD PTR [rsp + 144], xmm14
    vmovdqu XMMWORD PTR [rsp + 160], xmm15
    vmovq xmm28, rcx
    mov rsi, rdx
    vmovq xmm29, r9
    mov r10, QWORD PTR [rsp + 224]
    vpxord zmm8, zmm8, zmm8
    mov rax, 102040810204080h
    vmovq xmm7, rax
    vpbroadcastq zmm7, xmm7
    lea r11, [rs_gfni_consts]
    vmovdqa64 zmm6, ZMMWORD PTR [r11]
    vmovdqa64 zmm24, ZMMWORD PTR [r11 + 64]
    vmovdqa64 zmm25, ZMMWORD PTR [r11 + 128]
    vmovdqa64 zmm26, ZMMWORD PTR [r11 + 192]
    vmovdqa64 zmm27, ZMMWORD PTR [r11 + 256]
    vpxord zmm0, zmm0, zmm0
    vpxord zmm1, zmm1, zmm1
    cmp r8, 64
    jae rs_dec_load_ge64
    vpbroadcastb zmm9, r8d
    vpcmpub k6, zmm24, zmm9, 1
    kxorw k7, k7, k7
    vmovdqu8 zmm0{k6}{z}, ZMMWORD PTR [rsi]
    jmp rs_dec_syndromes
rs_dec_load_ge64:
    mov rax, -1
    kmovq k6, rax
    vmovdqu64 zmm0, ZMMWORD PTR [rsi]
    mov rax, r8
    sub rax, 64
    vpbroadcastb zmm9, eax
    vpcmpub k7, zmm24, zmm9, 1
    vmovdqu8 zmm1{k7}{z}, ZMMWORD PTR [rsi + 64]
rs_dec_syndromes:
    vpxord zmm2, zmm2, zmm2
    mov rcx, r8
rs_dec_syn_loop:
    dec rcx
    movzx eax, BYTE PTR [rsi + rcx]
    vpbroadcastb zmm9, eax
    vgf2p8mulb zmm2, zmm2, zmm6
    vpxorq zmm2, zmm2, zmm9
    test rcx, rcx
    jnz rs_dec_syn_loop
    lea r11, [r10 + r10]
    vpbroadcastb zmm9, r11d
    vpcmpub k2, zmm24, zmm9, 1
    vpcmpub k3, zmm24, zmm9, 2
    vpblendmb zmm2{k2}, zmm8, zmm2
    mov eax, 1
    vmovq xmm3, rax
    vmovq xmm4, rax
    vpxord zmm5, zmm5, zmm5
    vmovdqa64 zmm13, zmm2
    xor rdi, rdi
    mov rsi, 1
    xor r9, r9
rs_dec_bm_loop:
    valignq zmm9, zmm5, zmm8, 6
    vpalignr zmm5, zmm5, zmm9, 15
    vpextrb eax, xmm13, 0
    vmovq xmm9, rax
    vporq zmm5, zmm5, zmm9
    valignq zmm9, zmm8, zmm13, 2
    vpalignr zmm13, zmm9, zmm13, 1
    vpbroadcastb zmm9, edi
    vpcmpub k1, zmm24, zmm9, 2
    vpblendmb zmm10{k1}, zmm8, zmm3
    vgf2p8mulb zmm10, zmm10, zmm5
    vextracti64x4 ymm11, zmm10, 1
    vpxor ymm10, ymm10, ymm11
    vextracti32x4 xmm11, ymm10, 1
    vpxor xmm10, xmm10, xmm11
    vpsrldq xmm11, xmm10, 8
    vpxor xmm10, xmm10, xmm11
    vmovq rax, xmm10
    mov rdx, rax
    shr rdx, 32
    xor eax, edx
    mov edx, eax
    shr edx, 16
    xor eax, edx
    mov edx, eax
    shr edx, 8
    xor eax, edx
    movzx eax, al
    vmovdqa64 zmm12, zmm3
    vmovq xmm10, rsi
    vgf2p8affineinvqb xmm10, xmm10, xmm7, 0
    vmovq xmm11, rax
    vgf2p8mulb xmm11, xmm11, xmm10
    vpbroadcastb zmm11, xmm11
    valignq zmm10, zmm4, zmm8, 6
    vpalignr zmm4, zmm4, zmm10, 15
    vpblendmb zmm4{k3}, zmm8, zmm4
    vgf2p8mulb zmm10, zmm11, zmm4
    vpxorq zmm3, zmm3, zmm10
    vpblendmb zmm3{k3}, zmm8, zmm3
    xor edx, edx
    test rax, rax
    setne dl
    lea rcx, [rdi + rdi]
    cmp rcx, r9
    setbe cl
    movzx ecx, cl
    and rdx, rcx
    neg rdx
    kmovq k1, rdx
    vpblendmb zmm4{k1}, zmm4, zmm12
    lea rcx, [r9 + 1]
    sub rcx, rdi
    test rdx, rdx
    cmovne rdi, rcx
    cmovne rsi, rax
    inc r9
    cmp r9, r11
    jb rs_dec_bm_loop
    vpbroadcastb zmm9, r10d
    vpcmpub k4, zmm24, zmm9, 1
    vpcmpub k5, zmm24, zmm9, 2
    vpblendmb zmm3{k5}, zmm8, zmm3
    vpxord zmm5, zmm5, zmm5
    vmovdqa64 zmm10, zmm2
    vmovdqa64 zmm13, zmm3
    mov rcx, r10
rs_dec_omega_loop:
    vpbroadcastb zmm11, xmm13
    vgf2p8mulb zmm12, zmm11, zmm10
    vpxorq zmm5, zmm5, zmm12
    valignq zmm12, zmm10, zmm8, 6
    vpalignr zmm10, zmm10, zmm12, 15
    valignq zmm12, zmm8, zmm13, 2
    vpalignr zmm13, zmm12, zmm13, 1
    dec rcx
    jnz rs_dec_omega_loop
    vpblendmb zmm5{k4}, zmm8, zmm5
    vshufi64x2 zmm14, zmm3, zmm3, 27
    vpshufb zmm14, zmm14, zmm25
    vshufi64x2 zmm15, zmm5, zmm5, 27
    vpshufb zmm15, zmm15, zmm25
    xor rsi, rsi
    xor r9, r9
    vmovdqa64 zmm16, zmm26
    vgf2p8mulb zmm17, zmm16, zmm16
    vpxord zmm18, zmm18, zmm18
    vpxord zmm19, zmm19, zmm19
    vmovdqa64 zmm20, zmm14
    vmovdqa64 zmm21, zmm15
    mov rcx, 64
rs_dec_chien_eval_c0:
    vpbroadcastb zmm22, xmm20
    vgf2p8mulb zmm18, zmm18, zmm16
    vpxorq zmm18, zmm18, zmm22
    vpbroadcastb zmm23, xmm21
    vgf2p8mulb zmm19, zmm19, zmm16
    vpxorq zmm19, zmm19, zmm23
    valignq zmm22, zmm8, zmm20, 2
    vpalignr zmm20, zmm22, zmm20, 1
    valignq zmm23, zmm8, zmm21, 2
    vpalignr zmm21, zmm23, zmm21, 1
    dec rcx
    jnz rs_dec_chien_eval_c0
    vpxord zmm22, zmm22, zmm22
    vmovdqa64 zmm20, zmm14
    mov rcx, 32
rs_dec_chien_den_c0:
    vpbroadcastb zmm23, xmm20
    vgf2p8mulb zmm22, zmm22, zmm17
    vpxorq zmm22, zmm22, zmm23
    valignq zmm23, zmm8, zmm20, 2
    vpalignr zmm20, zmm23, zmm20, 2
    dec rcx
    jnz rs_dec_chien_den_c0
    vgf2p8affineinvqb zmm23, zmm22, zmm7, 0
    vgf2p8mulb zmm23, zmm19, zmm23
    vpcmpeqb k1, zmm18, zmm8
    kandq k1, k1, k6
    kmovq rax, k1
    popcnt rcx, rax
    add rsi, rcx
    vpcmpeqb k4, zmm22, zmm8
    kmovq rcx, k4
    mov rdx, rax
    and rdx, rcx
    test rdx, rdx
    setne dl
    movzx edx, dl
    or r9, rdx
    not rcx
    and rax, rcx
    kmovq k1, rax
    vpblendmb zmm23{k1}, zmm8, zmm23
    vpxorq zmm0, zmm0, zmm23
    vpblendmb zmm0{k6}, zmm8, zmm0
    cmp r8, 64
    jbe rs_dec_resyn
    vmovdqa64 zmm16, zmm27
    vgf2p8mulb zmm17, zmm16, zmm16
    vpxord zmm18, zmm18, zmm18
    vpxord zmm19, zmm19, zmm19
    vmovdqa64 zmm20, zmm14
    vmovdqa64 zmm21, zmm15
    mov rcx, 64
rs_dec_chien_eval_c1:
    vpbroadcastb zmm22, xmm20
    vgf2p8mulb zmm18, zmm18, zmm16
    vpxorq zmm18, zmm18, zmm22
    vpbroadcastb zmm23, xmm21
    vgf2p8mulb zmm19, zmm19, zmm16
    vpxorq zmm19, zmm19, zmm23
    valignq zmm22, zmm8, zmm20, 2
    vpalignr zmm20, zmm22, zmm20, 1
    valignq zmm23, zmm8, zmm21, 2
    vpalignr zmm21, zmm23, zmm21, 1
    dec rcx
    jnz rs_dec_chien_eval_c1
    vpxord zmm22, zmm22, zmm22
    vmovdqa64 zmm20, zmm14
    mov rcx, 32
rs_dec_chien_den_c1:
    vpbroadcastb zmm23, xmm20
    vgf2p8mulb zmm22, zmm22, zmm17
    vpxorq zmm22, zmm22, zmm23
    valignq zmm23, zmm8, zmm20, 2
    vpalignr zmm20, zmm23, zmm20, 2
    dec rcx
    jnz rs_dec_chien_den_c1
    vgf2p8affineinvqb zmm23, zmm22, zmm7, 0
    vgf2p8mulb zmm23, zmm19, zmm23
    vpcmpeqb k1, zmm18, zmm8
    kandq k1, k1, k7
    kmovq rax, k1
    popcnt rcx, rax
    add rsi, rcx
    vpcmpeqb k4, zmm22, zmm8
    kmovq rcx, k4
    mov rdx, rax
    and rdx, rcx
    test rdx, rdx
    setne dl
    movzx edx, dl
    or r9, rdx
    not rcx
    and rax, rcx
    kmovq k1, rax
    vpblendmb zmm23{k1}, zmm8, zmm23
    vpxorq zmm1, zmm1, zmm23
    vpblendmb zmm1{k7}, zmm8, zmm1
rs_dec_resyn:
    vpxord zmm2, zmm2, zmm2
    vshufi64x2 zmm20, zmm1, zmm1, 27
    vpshufb zmm20, zmm20, zmm25
    mov rcx, 64
rs_dec_resyn_hi:
    vpbroadcastb zmm9, xmm20
    vgf2p8mulb zmm2, zmm2, zmm6
    vpxorq zmm2, zmm2, zmm9
    valignq zmm9, zmm8, zmm20, 2
    vpalignr zmm20, zmm9, zmm20, 1
    dec rcx
    jnz rs_dec_resyn_hi
    vshufi64x2 zmm20, zmm0, zmm0, 27
    vpshufb zmm20, zmm20, zmm25
    mov rcx, 64
rs_dec_resyn_lo:
    vpbroadcastb zmm9, xmm20
    vgf2p8mulb zmm2, zmm2, zmm6
    vpxorq zmm2, zmm2, zmm9
    valignq zmm9, zmm8, zmm20, 2
    vpalignr zmm20, zmm9, zmm20, 1
    dec rcx
    jnz rs_dec_resyn_lo
    vpblendmb zmm2{k2}, zmm8, zmm2
    vpcmpeqb k1, zmm2, zmm8
    kmovq rax, k1
    xor edx, edx
    cmp rax, -1
    sete dl
    vmovq r11, xmm29
    mov rcx, r8
    sub rcx, r11
rs_dec_shift_msg:
    test rcx, rcx
    jle rs_dec_store_msg
    valignq zmm9, zmm1, zmm0, 2
    vpalignr zmm0, zmm9, zmm0, 1
    valignq zmm9, zmm8, zmm1, 2
    vpalignr zmm1, zmm9, zmm1, 1
    dec rcx
    jmp rs_dec_shift_msg
rs_dec_store_msg:
    vmovq rcx, xmm28
    vpbroadcastb zmm9, r11d
    vpcmpub k1, zmm24, zmm9, 1
    vmovdqu8 ZMMWORD PTR [rcx]{k1}, zmm0
    xor eax, eax
    cmp rdi, r10
    setbe al
    xor ecx, ecx
    cmp rsi, rdi
    sete cl
    and eax, ecx
    mov ecx, 1
    sub ecx, r9d
    and eax, ecx
    and eax, edx
    kxorw k1, k1, k1
    kxorw k2, k2, k2
    kxorw k3, k3, k3
    kxorw k4, k4, k4
    kxorw k5, k5, k5
    kxorw k6, k6, k6
    kxorw k7, k7, k7
    vpxord zmm0, zmm0, zmm0
    vpxord zmm1, zmm1, zmm1
    vpxord zmm2, zmm2, zmm2
    vpxord zmm3, zmm3, zmm3
    vpxord zmm4, zmm4, zmm4
    vpxord zmm5, zmm5, zmm5
    vpxord zmm6, zmm6, zmm6
    vpxord zmm7, zmm7, zmm7
    vpxord zmm8, zmm8, zmm8
    vpxord zmm9, zmm9, zmm9
    vpxord zmm10, zmm10, zmm10
    vpxord zmm11, zmm11, zmm11
    vpxord zmm12, zmm12, zmm12
    vpxord zmm13, zmm13, zmm13
    vpxord zmm14, zmm14, zmm14
    vpxord zmm15, zmm15, zmm15
    vpxord zmm16, zmm16, zmm16
    vpxord zmm17, zmm17, zmm17
    vpxord zmm18, zmm18, zmm18
    vpxord zmm19, zmm19, zmm19
    vpxord zmm20, zmm20, zmm20
    vpxord zmm21, zmm21, zmm21
    vpxord zmm22, zmm22, zmm22
    vpxord zmm23, zmm23, zmm23
    vpxord zmm24, zmm24, zmm24
    vpxord zmm25, zmm25, zmm25
    vpxord zmm26, zmm26, zmm26
    vpxord zmm27, zmm27, zmm27
    vpxord zmm28, zmm28, zmm28
    vpxord zmm29, zmm29, zmm29
    vmovdqu xmm6, XMMWORD PTR [rsp + 16]
    mov QWORD PTR [rsp + 16], 0
    mov QWORD PTR [rsp + 24], 0
    vmovdqu xmm7, XMMWORD PTR [rsp + 32]
    mov QWORD PTR [rsp + 32], 0
    mov QWORD PTR [rsp + 40], 0
    vmovdqu xmm8, XMMWORD PTR [rsp + 48]
    mov QWORD PTR [rsp + 48], 0
    mov QWORD PTR [rsp + 56], 0
    vmovdqu xmm9, XMMWORD PTR [rsp + 64]
    mov QWORD PTR [rsp + 64], 0
    mov QWORD PTR [rsp + 72], 0
    vmovdqu xmm10, XMMWORD PTR [rsp + 80]
    mov QWORD PTR [rsp + 80], 0
    mov QWORD PTR [rsp + 88], 0
    vmovdqu xmm11, XMMWORD PTR [rsp + 96]
    mov QWORD PTR [rsp + 96], 0
    mov QWORD PTR [rsp + 104], 0
    vmovdqu xmm12, XMMWORD PTR [rsp + 112]
    mov QWORD PTR [rsp + 112], 0
    mov QWORD PTR [rsp + 120], 0
    vmovdqu xmm13, XMMWORD PTR [rsp + 128]
    mov QWORD PTR [rsp + 128], 0
    mov QWORD PTR [rsp + 136], 0
    vmovdqu xmm14, XMMWORD PTR [rsp + 144]
    mov QWORD PTR [rsp + 144], 0
    mov QWORD PTR [rsp + 152], 0
    vmovdqu xmm15, XMMWORD PTR [rsp + 160]
    mov QWORD PTR [rsp + 160], 0
    mov QWORD PTR [rsp + 168], 0
    mov rdi, QWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov rsi, QWORD PTR [rsp + 8]
    mov QWORD PTR [rsp + 8], 0
    add rsp, 184
    xor rcx, rcx
    xor rdx, rdx
    xor r8, r8
    xor r9, r9
    xor r10, r10
    xor r11, r11
    vzeroupper
    ret
ohqc_rs_decode_ct_gfni ENDP

PUBLIC ohqc_gf256_syn64_gfni
ALIGN 16
ohqc_gf256_syn64_gfni PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    mov r11, r9
    mov r10, r8
    mov r9, rdx
    mov r8, rcx
    lea rcx, [rs_gfni_consts]
    vmovdqa64 zmm2, ZMMWORD PTR [rcx]
    vmovdqa64 zmm3, ZMMWORD PTR [rcx + 64]
    vpxord zmm0, zmm0, zmm0
    vpxord zmm1, zmm1, zmm1
    test r10, r10
    jz syn64_gfni_mask
syn64_gfni_loop:
    dec r10
    movzx eax, BYTE PTR [r9 + r10]
    vpbroadcastb zmm4, eax
    vgf2p8mulb zmm0, zmm0, zmm2
    vpxorq zmm0, zmm0, zmm4
    test r10, r10
    jnz syn64_gfni_loop
syn64_gfni_mask:
    vpbroadcastb zmm4, r11d
    vpcmpub k1, zmm3, zmm4, 1
    vpblendmb zmm0{k1}, zmm1, zmm0
    vmovdqu64 ZMMWORD PTR [r8], zmm0
    kxorw k1, k1, k1
    vpxord zmm0, zmm0, zmm0
    vpxord zmm1, zmm1, zmm1
    vpxord zmm2, zmm2, zmm2
    vpxord zmm3, zmm3, zmm3
    vpxord zmm4, zmm4, zmm4
    xor rax, rax
    xor rcx, rcx
    xor rdx, rdx
    xor r8, r8
    xor r9, r9
    xor r10, r10
    xor r11, r11
    vzeroupper
    ret
ohqc_gf256_syn64_gfni ENDP

PUBLIC ohqc_gmd_rs_trial_ct_gfni
ALIGN 16
ohqc_gmd_rs_trial_ct_gfni PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 184
    mov QWORD PTR [rsp + 0], rdi
    mov QWORD PTR [rsp + 8], rsi
    vmovdqu XMMWORD PTR [rsp + 16], xmm6
    vmovdqu XMMWORD PTR [rsp + 32], xmm7
    vmovdqu XMMWORD PTR [rsp + 48], xmm8
    vmovdqu XMMWORD PTR [rsp + 64], xmm9
    vmovdqu XMMWORD PTR [rsp + 80], xmm10
    vmovdqu XMMWORD PTR [rsp + 96], xmm11
    vmovdqu XMMWORD PTR [rsp + 112], xmm12
    vmovdqu XMMWORD PTR [rsp + 128], xmm13
    vmovdqu XMMWORD PTR [rsp + 144], xmm14
    vmovdqu XMMWORD PTR [rsp + 160], xmm15
    vmovq xmm28, rcx
    mov rsi, rdx
    vmovdqu64 zmm31, ZMMWORD PTR [r8]
    vmovdqu64 zmm30, ZMMWORD PTR [r8 + 64]
    mov r8, r9
    mov rax, QWORD PTR [rsp + 224]
    vmovq xmm29, rax
    mov r10, QWORD PTR [rsp + 232]
    vpxord zmm8, zmm8, zmm8
    mov rax, 102040810204080h
    vmovq xmm7, rax
    vpbroadcastq zmm7, xmm7
    lea r11, [rs_gfni_consts]
    vmovdqa64 zmm6, ZMMWORD PTR [r11]
    vmovdqa64 zmm24, ZMMWORD PTR [r11 + 64]
    vmovdqa64 zmm25, ZMMWORD PTR [r11 + 128]
    vmovdqa64 zmm26, ZMMWORD PTR [r11 + 192]
    vmovdqa64 zmm27, ZMMWORD PTR [r11 + 256]
    vpxord zmm0, zmm0, zmm0
    vpxord zmm1, zmm1, zmm1
    cmp r8, 64
    jae gmd_gfni_load_ge64
    vpbroadcastb zmm9, r8d
    vpcmpub k6, zmm24, zmm9, 1
    kxorw k7, k7, k7
    vmovdqu8 zmm0{k6}{z}, ZMMWORD PTR [rsi]
    jmp gmd_gfni_unpack_ds
gmd_gfni_load_ge64:
    mov rax, -1
    kmovq k6, rax
    vmovdqu64 zmm0, ZMMWORD PTR [rsi]
    mov rax, r8
    sub rax, 64
    vpbroadcastb zmm9, eax
    vpcmpub k7, zmm24, zmm9, 1
    vmovdqu8 zmm1{k7}{z}, ZMMWORD PTR [rsi + 64]
gmd_gfni_unpack_ds:
    mov rcx, r10
    and rcx, 255
    shr r10, 8
    and r10, 255
    lea r11, [r10 + r10]
    mov rdx, r11
    sub rdx, rcx
    mov r10, r11
    shl r10, 16
    mov rax, rdx
    shl rax, 8
    or r10, rax
    or r10, rcx
    vpbroadcastb zmm9, r11d
    vpcmpub k2, zmm24, zmm9, 1
    vpcmpub k5, zmm24, zmm9, 2
    vpbroadcastb zmm9, edx
    vpcmpub k3, zmm24, zmm9, 2
    vpxord zmm2, zmm2, zmm2
    vmovdqa64 zmm10, zmm31
    vmovdqa64 zmm13, zmm30
    lea rax, [rcx + 1]
gmd_gfni_xi_loop:
    vpbroadcastb zmm11, xmm13
    vgf2p8mulb zmm12, zmm11, zmm10
    vpxorq zmm2, zmm2, zmm12
    valignq zmm12, zmm10, zmm8, 6
    vpalignr zmm10, zmm10, zmm12, 15
    valignq zmm12, zmm8, zmm13, 2
    vpalignr zmm13, zmm12, zmm13, 1
    dec rax
    jnz gmd_gfni_xi_loop
    vpblendmb zmm2{k2}, zmm8, zmm2
    vmovdqa64 zmm13, zmm2
    test rcx, rcx
    jz gmd_gfni_bm_init
gmd_gfni_xi_shift:
    valignq zmm9, zmm8, zmm13, 2
    vpalignr zmm13, zmm9, zmm13, 1
    dec rcx
    jnz gmd_gfni_xi_shift
gmd_gfni_bm_init:
    mov eax, 1
    vmovq xmm3, rax
    vmovq xmm4, rax
    vpxord zmm5, zmm5, zmm5
    xor rdi, rdi
    mov rsi, 1
    xor r9, r9
    mov r11, r10
    shr r11, 8
    and r11, 255
    test r11, r11
    jz gmd_gfni_after_bm
gmd_gfni_bm_loop:
    valignq zmm9, zmm5, zmm8, 6
    vpalignr zmm5, zmm5, zmm9, 15
    vpextrb eax, xmm13, 0
    vmovq xmm9, rax
    vporq zmm5, zmm5, zmm9
    valignq zmm9, zmm8, zmm13, 2
    vpalignr zmm13, zmm9, zmm13, 1
    vpbroadcastb zmm9, edi
    vpcmpub k1, zmm24, zmm9, 2
    vpblendmb zmm10{k1}, zmm8, zmm3
    vgf2p8mulb zmm10, zmm10, zmm5
    vextracti64x4 ymm11, zmm10, 1
    vpxor ymm10, ymm10, ymm11
    vextracti32x4 xmm11, ymm10, 1
    vpxor xmm10, xmm10, xmm11
    vpsrldq xmm11, xmm10, 8
    vpxor xmm10, xmm10, xmm11
    vmovq rax, xmm10
    mov rdx, rax
    shr rdx, 32
    xor eax, edx
    mov edx, eax
    shr edx, 16
    xor eax, edx
    mov edx, eax
    shr edx, 8
    xor eax, edx
    movzx eax, al
    vmovdqa64 zmm12, zmm3
    vmovq xmm10, rsi
    vgf2p8affineinvqb xmm10, xmm10, xmm7, 0
    vmovq xmm11, rax
    vgf2p8mulb xmm11, xmm11, xmm10
    vpbroadcastb zmm11, xmm11
    valignq zmm10, zmm4, zmm8, 6
    vpalignr zmm4, zmm4, zmm10, 15
    vpblendmb zmm4{k3}, zmm8, zmm4
    vgf2p8mulb zmm10, zmm11, zmm4
    vpxorq zmm3, zmm3, zmm10
    vpblendmb zmm3{k3}, zmm8, zmm3
    xor edx, edx
    test rax, rax
    setne dl
    lea rcx, [rdi + rdi]
    cmp rcx, r9
    setbe cl
    movzx ecx, cl
    and rdx, rcx
    neg rdx
    kmovq k1, rdx
    vpblendmb zmm4{k1}, zmm4, zmm12
    lea rcx, [r9 + 1]
    sub rcx, rdi
    test rdx, rdx
    cmovne rdi, rcx
    cmovne rsi, rax
    inc r9
    cmp r9, r11
    jb gmd_gfni_bm_loop
gmd_gfni_after_bm:
    vpblendmb zmm3{k3}, zmm8, zmm3
    vpxord zmm4, zmm4, zmm4
    vmovdqa64 zmm10, zmm3
    vmovdqa64 zmm13, zmm30
    mov rcx, r10
    and rcx, 255
    inc rcx
gmd_gfni_psi_loop:
    vpbroadcastb zmm11, xmm13
    vgf2p8mulb zmm12, zmm11, zmm10
    vpxorq zmm4, zmm4, zmm12
    valignq zmm12, zmm10, zmm8, 6
    vpalignr zmm10, zmm10, zmm12, 15
    valignq zmm12, zmm8, zmm13, 2
    vpalignr zmm13, zmm12, zmm13, 1
    dec rcx
    jnz gmd_gfni_psi_loop
    vpblendmb zmm4{k5}, zmm8, zmm4
    vpxord zmm5, zmm5, zmm5
    vmovdqa64 zmm10, zmm31
    vmovdqa64 zmm13, zmm4
    mov rcx, r10
    shr rcx, 16
    and rcx, 255
gmd_gfni_omega_loop:
    vpbroadcastb zmm11, xmm13
    vgf2p8mulb zmm12, zmm11, zmm10
    vpxorq zmm5, zmm5, zmm12
    valignq zmm12, zmm10, zmm8, 6
    vpalignr zmm10, zmm10, zmm12, 15
    valignq zmm12, zmm8, zmm13, 2
    vpalignr zmm13, zmm12, zmm13, 1
    dec rcx
    jnz gmd_gfni_omega_loop
    vpblendmb zmm5{k2}, zmm8, zmm5
    mov rax, r10
    and rax, 255
    add rax, rdi
    vpbroadcastb zmm9, eax
    vpcmpub k4, zmm24, zmm9, 1
    vpblendmb zmm5{k4}, zmm8, zmm5
    vshufi64x2 zmm14, zmm4, zmm4, 27
    vpshufb zmm14, zmm14, zmm25
    vshufi64x2 zmm15, zmm5, zmm5, 27
    vpshufb zmm15, zmm15, zmm25
    xor rsi, rsi
    xor r9, r9
    vmovdqa64 zmm16, zmm26
    vgf2p8mulb zmm17, zmm16, zmm16
    vpxord zmm18, zmm18, zmm18
    vpxord zmm19, zmm19, zmm19
    vmovdqa64 zmm20, zmm14
    vmovdqa64 zmm21, zmm15
    mov rcx, 64
gmd_gfni_chien_eval_c0:
    vpbroadcastb zmm22, xmm20
    vgf2p8mulb zmm18, zmm18, zmm16
    vpxorq zmm18, zmm18, zmm22
    vpbroadcastb zmm23, xmm21
    vgf2p8mulb zmm19, zmm19, zmm16
    vpxorq zmm19, zmm19, zmm23
    valignq zmm22, zmm8, zmm20, 2
    vpalignr zmm20, zmm22, zmm20, 1
    valignq zmm23, zmm8, zmm21, 2
    vpalignr zmm21, zmm23, zmm21, 1
    dec rcx
    jnz gmd_gfni_chien_eval_c0
    vpxord zmm22, zmm22, zmm22
    vmovdqa64 zmm20, zmm14
    mov rcx, 32
gmd_gfni_chien_den_c0:
    vpbroadcastb zmm23, xmm20
    vgf2p8mulb zmm22, zmm22, zmm17
    vpxorq zmm22, zmm22, zmm23
    valignq zmm23, zmm8, zmm20, 2
    vpalignr zmm20, zmm23, zmm20, 2
    dec rcx
    jnz gmd_gfni_chien_den_c0
    vgf2p8affineinvqb zmm23, zmm22, zmm7, 0
    vgf2p8mulb zmm23, zmm19, zmm23
    vpcmpeqb k1, zmm18, zmm8
    kandq k1, k1, k6
    kmovq rax, k1
    popcnt rcx, rax
    add rsi, rcx
    vpcmpeqb k4, zmm22, zmm8
    kmovq rcx, k4
    mov rdx, rax
    and rdx, rcx
    test rdx, rdx
    setne dl
    movzx edx, dl
    or r9, rdx
    not rcx
    and rax, rcx
    kmovq k1, rax
    vpblendmb zmm23{k1}, zmm8, zmm23
    vpxorq zmm0, zmm0, zmm23
    vpblendmb zmm0{k6}, zmm8, zmm0
    cmp r8, 64
    jbe gmd_gfni_resyn
    vmovdqa64 zmm16, zmm27
    vgf2p8mulb zmm17, zmm16, zmm16
    vpxord zmm18, zmm18, zmm18
    vpxord zmm19, zmm19, zmm19
    vmovdqa64 zmm20, zmm14
    vmovdqa64 zmm21, zmm15
    mov rcx, 64
gmd_gfni_chien_eval_c1:
    vpbroadcastb zmm22, xmm20
    vgf2p8mulb zmm18, zmm18, zmm16
    vpxorq zmm18, zmm18, zmm22
    vpbroadcastb zmm23, xmm21
    vgf2p8mulb zmm19, zmm19, zmm16
    vpxorq zmm19, zmm19, zmm23
    valignq zmm22, zmm8, zmm20, 2
    vpalignr zmm20, zmm22, zmm20, 1
    valignq zmm23, zmm8, zmm21, 2
    vpalignr zmm21, zmm23, zmm21, 1
    dec rcx
    jnz gmd_gfni_chien_eval_c1
    vpxord zmm22, zmm22, zmm22
    vmovdqa64 zmm20, zmm14
    mov rcx, 32
gmd_gfni_chien_den_c1:
    vpbroadcastb zmm23, xmm20
    vgf2p8mulb zmm22, zmm22, zmm17
    vpxorq zmm22, zmm22, zmm23
    valignq zmm23, zmm8, zmm20, 2
    vpalignr zmm20, zmm23, zmm20, 2
    dec rcx
    jnz gmd_gfni_chien_den_c1
    vgf2p8affineinvqb zmm23, zmm22, zmm7, 0
    vgf2p8mulb zmm23, zmm19, zmm23
    vpcmpeqb k1, zmm18, zmm8
    kandq k1, k1, k7
    kmovq rax, k1
    popcnt rcx, rax
    add rsi, rcx
    vpcmpeqb k4, zmm22, zmm8
    kmovq rcx, k4
    mov rdx, rax
    and rdx, rcx
    test rdx, rdx
    setne dl
    movzx edx, dl
    or r9, rdx
    not rcx
    and rax, rcx
    kmovq k1, rax
    vpblendmb zmm23{k1}, zmm8, zmm23
    vpxorq zmm1, zmm1, zmm23
    vpblendmb zmm1{k7}, zmm8, zmm1
gmd_gfni_resyn:
    vpxord zmm2, zmm2, zmm2
    vshufi64x2 zmm20, zmm1, zmm1, 27
    vpshufb zmm20, zmm20, zmm25
    mov rcx, 64
gmd_gfni_resyn_hi:
    vpbroadcastb zmm9, xmm20
    vgf2p8mulb zmm2, zmm2, zmm6
    vpxorq zmm2, zmm2, zmm9
    valignq zmm9, zmm8, zmm20, 2
    vpalignr zmm20, zmm9, zmm20, 1
    dec rcx
    jnz gmd_gfni_resyn_hi
    vshufi64x2 zmm20, zmm0, zmm0, 27
    vpshufb zmm20, zmm20, zmm25
    mov rcx, 64
gmd_gfni_resyn_lo:
    vpbroadcastb zmm9, xmm20
    vgf2p8mulb zmm2, zmm2, zmm6
    vpxorq zmm2, zmm2, zmm9
    valignq zmm9, zmm8, zmm20, 2
    vpalignr zmm20, zmm9, zmm20, 1
    dec rcx
    jnz gmd_gfni_resyn_lo
    vpblendmb zmm2{k2}, zmm8, zmm2
    vpcmpeqb k1, zmm2, zmm8
    kmovq rax, k1
    xor edx, edx
    cmp rax, -1
    sete dl
    vmovq r11, xmm29
    mov rcx, r8
    sub rcx, r11
gmd_gfni_shift_msg:
    test rcx, rcx
    jle gmd_gfni_store_msg
    valignq zmm9, zmm1, zmm0, 2
    vpalignr zmm0, zmm9, zmm0, 1
    valignq zmm9, zmm8, zmm1, 2
    vpalignr zmm1, zmm9, zmm1, 1
    dec rcx
    jmp gmd_gfni_shift_msg
gmd_gfni_store_msg:
    vmovq rcx, xmm28
    vpbroadcastb zmm9, r11d
    vpcmpub k1, zmm24, zmm9, 1
    vmovdqu8 ZMMWORD PTR [rcx]{k1}, zmm0
    mov r11, r10
    shr r11, 8
    and r11, 255
    and r10, 255
    add r10, rdi
    lea rcx, [rdi + rdi]
    xor eax, eax
    cmp rcx, r11
    setbe al
    xor ecx, ecx
    cmp rsi, r10
    sete cl
    and eax, ecx
    mov ecx, 1
    sub ecx, r9d
    and eax, ecx
    and eax, edx
    kxorw k1, k1, k1
    kxorw k2, k2, k2
    kxorw k3, k3, k3
    kxorw k4, k4, k4
    kxorw k5, k5, k5
    kxorw k6, k6, k6
    kxorw k7, k7, k7
    vpxord zmm0, zmm0, zmm0
    vpxord zmm1, zmm1, zmm1
    vpxord zmm2, zmm2, zmm2
    vpxord zmm3, zmm3, zmm3
    vpxord zmm4, zmm4, zmm4
    vpxord zmm5, zmm5, zmm5
    vpxord zmm6, zmm6, zmm6
    vpxord zmm7, zmm7, zmm7
    vpxord zmm8, zmm8, zmm8
    vpxord zmm9, zmm9, zmm9
    vpxord zmm10, zmm10, zmm10
    vpxord zmm11, zmm11, zmm11
    vpxord zmm12, zmm12, zmm12
    vpxord zmm13, zmm13, zmm13
    vpxord zmm14, zmm14, zmm14
    vpxord zmm15, zmm15, zmm15
    vpxord zmm16, zmm16, zmm16
    vpxord zmm17, zmm17, zmm17
    vpxord zmm18, zmm18, zmm18
    vpxord zmm19, zmm19, zmm19
    vpxord zmm20, zmm20, zmm20
    vpxord zmm21, zmm21, zmm21
    vpxord zmm22, zmm22, zmm22
    vpxord zmm23, zmm23, zmm23
    vpxord zmm24, zmm24, zmm24
    vpxord zmm25, zmm25, zmm25
    vpxord zmm26, zmm26, zmm26
    vpxord zmm27, zmm27, zmm27
    vpxord zmm28, zmm28, zmm28
    vpxord zmm29, zmm29, zmm29
    vpxord zmm30, zmm30, zmm30
    vpxord zmm31, zmm31, zmm31
    vmovdqu xmm6, XMMWORD PTR [rsp + 16]
    mov QWORD PTR [rsp + 16], 0
    mov QWORD PTR [rsp + 24], 0
    vmovdqu xmm7, XMMWORD PTR [rsp + 32]
    mov QWORD PTR [rsp + 32], 0
    mov QWORD PTR [rsp + 40], 0
    vmovdqu xmm8, XMMWORD PTR [rsp + 48]
    mov QWORD PTR [rsp + 48], 0
    mov QWORD PTR [rsp + 56], 0
    vmovdqu xmm9, XMMWORD PTR [rsp + 64]
    mov QWORD PTR [rsp + 64], 0
    mov QWORD PTR [rsp + 72], 0
    vmovdqu xmm10, XMMWORD PTR [rsp + 80]
    mov QWORD PTR [rsp + 80], 0
    mov QWORD PTR [rsp + 88], 0
    vmovdqu xmm11, XMMWORD PTR [rsp + 96]
    mov QWORD PTR [rsp + 96], 0
    mov QWORD PTR [rsp + 104], 0
    vmovdqu xmm12, XMMWORD PTR [rsp + 112]
    mov QWORD PTR [rsp + 112], 0
    mov QWORD PTR [rsp + 120], 0
    vmovdqu xmm13, XMMWORD PTR [rsp + 128]
    mov QWORD PTR [rsp + 128], 0
    mov QWORD PTR [rsp + 136], 0
    vmovdqu xmm14, XMMWORD PTR [rsp + 144]
    mov QWORD PTR [rsp + 144], 0
    mov QWORD PTR [rsp + 152], 0
    vmovdqu xmm15, XMMWORD PTR [rsp + 160]
    mov QWORD PTR [rsp + 160], 0
    mov QWORD PTR [rsp + 168], 0
    mov rdi, QWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov rsi, QWORD PTR [rsp + 8]
    mov QWORD PTR [rsp + 8], 0
    add rsp, 184
    xor rcx, rcx
    xor rdx, rdx
    xor r8, r8
    xor r9, r9
    xor r10, r10
    xor r11, r11
    vzeroupper
    ret
ohqc_gmd_rs_trial_ct_gfni ENDP

PUBLIC ohqc_gf256_rs_encode_avx2
ALIGN 16
ohqc_gf256_rs_encode_avx2 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 72
    vmovdqu XMMWORD PTR [rsp + 0], xmm6
    vmovdqu XMMWORD PTR [rsp + 16], xmm7
    vmovdqu XMMWORD PTR [rsp + 32], xmm8
    vmovdqu XMMWORD PTR [rsp + 48], xmm9
    mov r10, rcx
    mov rax, rdx
    mov rcx, r8
    mov rdx, r9
    mov r8, rax
    mov r9, rcx
    mov r11, QWORD PTR [rsp + 112]
    vpxor ymm0, ymm0, ymm0
    vpxor ymm1, ymm1, ymm1
    vbroadcasti128 ymm8, XMMWORD PTR [r11 + 80]
    vmovdqu ymm2, YMMWORD PTR [rdx]
    vmovdqu ymm3, YMMWORD PTR [rdx + 32]
    vpsrlw ymm6, ymm2, 4
    vpand ymm6, ymm6, ymm8
    vpand ymm2, ymm2, ymm8
    vpsrlw ymm7, ymm3, 4
    vpand ymm7, ymm7, ymm8
    vpand ymm3, ymm3, ymm8
    vpxor xmm8, xmm8, xmm8
    test r9, r9
    jz rs_enc_avx2_done
rs_enc_avx2_loop:
    dec r9
    vextracti128 xmm4, ymm1, 1
    vpextrb eax, xmm4, 15
    movzx ecx, BYTE PTR [r8 + r9]
    xor eax, ecx
    vperm2i128 ymm5, ymm0, ymm1, 33
    vpalignr ymm1, ymm1, ymm5, 15
    vperm2i128 ymm5, ymm0, ymm0, 8
    vpalignr ymm0, ymm0, ymm5, 15
    vmovd xmm5, eax
    vpshufb xmm5, xmm5, xmm8
    vpand xmm4, xmm5, XMMWORD PTR [r11]
    vpcmpgtb xmm9, xmm8, xmm5
    vpand xmm9, xmm9, XMMWORD PTR [r11 + 64]
    vpaddb xmm5, xmm5, xmm5
    vpxor xmm5, xmm5, xmm9
    vpand xmm9, xmm5, XMMWORD PTR [r11 + 16]
    vpxor xmm4, xmm4, xmm9
    vpcmpgtb xmm9, xmm8, xmm5
    vpand xmm9, xmm9, XMMWORD PTR [r11 + 64]
    vpaddb xmm5, xmm5, xmm5
    vpxor xmm5, xmm5, xmm9
    vpand xmm9, xmm5, XMMWORD PTR [r11 + 32]
    vpxor xmm4, xmm4, xmm9
    vpcmpgtb xmm9, xmm8, xmm5
    vpand xmm9, xmm9, XMMWORD PTR [r11 + 64]
    vpaddb xmm5, xmm5, xmm5
    vpxor xmm5, xmm5, xmm9
    vpand xmm9, xmm5, XMMWORD PTR [r11 + 48]
    vpxor xmm4, xmm4, xmm9
    vinserti128 ymm4, ymm4, xmm4, 1
    vpshufb ymm9, ymm4, ymm2
    vpxor ymm0, ymm0, ymm9
    vpshufb ymm9, ymm4, ymm3
    vpxor ymm1, ymm1, ymm9
    vpcmpgtb xmm9, xmm8, xmm5
    vpand xmm9, xmm9, XMMWORD PTR [r11 + 64]
    vpaddb xmm5, xmm5, xmm5
    vpxor xmm5, xmm5, xmm9
    vpand xmm4, xmm5, XMMWORD PTR [r11]
    vpcmpgtb xmm9, xmm8, xmm5
    vpand xmm9, xmm9, XMMWORD PTR [r11 + 64]
    vpaddb xmm5, xmm5, xmm5
    vpxor xmm5, xmm5, xmm9
    vpand xmm9, xmm5, XMMWORD PTR [r11 + 16]
    vpxor xmm4, xmm4, xmm9
    vpcmpgtb xmm9, xmm8, xmm5
    vpand xmm9, xmm9, XMMWORD PTR [r11 + 64]
    vpaddb xmm5, xmm5, xmm5
    vpxor xmm5, xmm5, xmm9
    vpand xmm9, xmm5, XMMWORD PTR [r11 + 32]
    vpxor xmm4, xmm4, xmm9
    vpcmpgtb xmm9, xmm8, xmm5
    vpand xmm9, xmm9, XMMWORD PTR [r11 + 64]
    vpaddb xmm5, xmm5, xmm5
    vpxor xmm5, xmm5, xmm9
    vpand xmm9, xmm5, XMMWORD PTR [r11 + 48]
    vpxor xmm4, xmm4, xmm9
    vinserti128 ymm4, ymm4, xmm4, 1
    vpshufb ymm9, ymm4, ymm6
    vpxor ymm0, ymm0, ymm9
    vpshufb ymm9, ymm4, ymm7
    vpxor ymm1, ymm1, ymm9
    test r9, r9
    jnz rs_enc_avx2_loop
rs_enc_avx2_done:
    vmovdqu YMMWORD PTR [r10], ymm0
    vmovdqu YMMWORD PTR [r10 + 32], ymm1
    vpxor ymm0, ymm0, ymm0
    vpxor ymm1, ymm1, ymm1
    vpxor ymm2, ymm2, ymm2
    vpxor ymm3, ymm3, ymm3
    vpxor ymm4, ymm4, ymm4
    vpxor ymm5, ymm5, ymm5
    vpxor ymm6, ymm6, ymm6
    vpxor ymm7, ymm7, ymm7
    vpxor ymm8, ymm8, ymm8
    vpxor ymm9, ymm9, ymm9
    vmovdqu xmm6, XMMWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov QWORD PTR [rsp + 8], 0
    vmovdqu xmm7, XMMWORD PTR [rsp + 16]
    mov QWORD PTR [rsp + 16], 0
    mov QWORD PTR [rsp + 24], 0
    vmovdqu xmm8, XMMWORD PTR [rsp + 32]
    mov QWORD PTR [rsp + 32], 0
    mov QWORD PTR [rsp + 40], 0
    vmovdqu xmm9, XMMWORD PTR [rsp + 48]
    mov QWORD PTR [rsp + 48], 0
    mov QWORD PTR [rsp + 56], 0
    add rsp, 72
    xor rax, rax
    xor rcx, rcx
    xor rdx, rdx
    xor r8, r8
    xor r9, r9
    xor r10, r10
    xor r11, r11
    vzeroupper
    ret
ohqc_gf256_rs_encode_avx2 ENDP

PUBLIC ohqc_gf256_rs_encode_ssse3
ALIGN 16
ohqc_gf256_rs_encode_ssse3 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 168
    movdqu XMMWORD PTR [rsp + 0], xmm6
    movdqu XMMWORD PTR [rsp + 16], xmm7
    movdqu XMMWORD PTR [rsp + 32], xmm8
    movdqu XMMWORD PTR [rsp + 48], xmm9
    movdqu XMMWORD PTR [rsp + 64], xmm10
    movdqu XMMWORD PTR [rsp + 80], xmm11
    movdqu XMMWORD PTR [rsp + 96], xmm12
    movdqu XMMWORD PTR [rsp + 112], xmm13
    movdqu XMMWORD PTR [rsp + 128], xmm14
    movdqu XMMWORD PTR [rsp + 144], xmm15
    mov r10, rcx
    mov rax, rdx
    mov rcx, r8
    mov rdx, r9
    mov r8, rax
    mov r9, rcx
    mov r11, QWORD PTR [rsp + 208]
    pxor xmm0, xmm0
    pxor xmm1, xmm1
    pxor xmm2, xmm2
    pxor xmm3, xmm3
    movdqa xmm12, XMMWORD PTR [r11 + 80]
    movdqu xmm4, XMMWORD PTR [rdx]
    movdqu xmm5, XMMWORD PTR [rdx + 16]
    movdqu xmm6, XMMWORD PTR [rdx + 32]
    movdqu xmm7, XMMWORD PTR [rdx + 48]
    movdqa xmm8, xmm4
    psrlw xmm8, 4
    pand xmm8, xmm12
    pand xmm4, xmm12
    movdqa xmm9, xmm5
    psrlw xmm9, 4
    pand xmm9, xmm12
    pand xmm5, xmm12
    movdqa xmm10, xmm6
    psrlw xmm10, 4
    pand xmm10, xmm12
    pand xmm6, xmm12
    movdqa xmm11, xmm7
    psrlw xmm11, 4
    pand xmm11, xmm12
    pand xmm7, xmm12
    pxor xmm12, xmm12
    test r9, r9
    jz rs_enc_ssse3_done
rs_enc_ssse3_loop:
    dec r9
    movdqa xmm13, xmm3
    psrldq xmm13, 15
    movd eax, xmm13
    movzx ecx, BYTE PTR [r8 + r9]
    xor eax, ecx
    palignr xmm3, xmm2, 15
    palignr xmm2, xmm1, 15
    palignr xmm1, xmm0, 15
    pslldq xmm0, 1
    movd xmm14, eax
    pshufb xmm14, xmm12
    movdqa xmm13, xmm14
    pand xmm13, XMMWORD PTR [r11]
    movdqa xmm15, xmm12
    pcmpgtb xmm15, xmm14
    pand xmm15, XMMWORD PTR [r11 + 64]
    paddb xmm14, xmm14
    pxor xmm14, xmm15
    movdqa xmm15, xmm14
    pand xmm15, XMMWORD PTR [r11 + 16]
    pxor xmm13, xmm15
    movdqa xmm15, xmm12
    pcmpgtb xmm15, xmm14
    pand xmm15, XMMWORD PTR [r11 + 64]
    paddb xmm14, xmm14
    pxor xmm14, xmm15
    movdqa xmm15, xmm14
    pand xmm15, XMMWORD PTR [r11 + 32]
    pxor xmm13, xmm15
    movdqa xmm15, xmm12
    pcmpgtb xmm15, xmm14
    pand xmm15, XMMWORD PTR [r11 + 64]
    paddb xmm14, xmm14
    pxor xmm14, xmm15
    movdqa xmm15, xmm14
    pand xmm15, XMMWORD PTR [r11 + 48]
    pxor xmm13, xmm15
    movdqa xmm15, xmm13
    pshufb xmm15, xmm4
    pxor xmm0, xmm15
    movdqa xmm15, xmm13
    pshufb xmm15, xmm5
    pxor xmm1, xmm15
    movdqa xmm15, xmm13
    pshufb xmm15, xmm6
    pxor xmm2, xmm15
    movdqa xmm15, xmm13
    pshufb xmm15, xmm7
    pxor xmm3, xmm15
    movdqa xmm15, xmm12
    pcmpgtb xmm15, xmm14
    pand xmm15, XMMWORD PTR [r11 + 64]
    paddb xmm14, xmm14
    pxor xmm14, xmm15
    movdqa xmm13, xmm14
    pand xmm13, XMMWORD PTR [r11]
    movdqa xmm15, xmm12
    pcmpgtb xmm15, xmm14
    pand xmm15, XMMWORD PTR [r11 + 64]
    paddb xmm14, xmm14
    pxor xmm14, xmm15
    movdqa xmm15, xmm14
    pand xmm15, XMMWORD PTR [r11 + 16]
    pxor xmm13, xmm15
    movdqa xmm15, xmm12
    pcmpgtb xmm15, xmm14
    pand xmm15, XMMWORD PTR [r11 + 64]
    paddb xmm14, xmm14
    pxor xmm14, xmm15
    movdqa xmm15, xmm14
    pand xmm15, XMMWORD PTR [r11 + 32]
    pxor xmm13, xmm15
    movdqa xmm15, xmm12
    pcmpgtb xmm15, xmm14
    pand xmm15, XMMWORD PTR [r11 + 64]
    paddb xmm14, xmm14
    pxor xmm14, xmm15
    movdqa xmm15, xmm14
    pand xmm15, XMMWORD PTR [r11 + 48]
    pxor xmm13, xmm15
    movdqa xmm15, xmm13
    pshufb xmm15, xmm8
    pxor xmm0, xmm15
    movdqa xmm15, xmm13
    pshufb xmm15, xmm9
    pxor xmm1, xmm15
    movdqa xmm15, xmm13
    pshufb xmm15, xmm10
    pxor xmm2, xmm15
    movdqa xmm15, xmm13
    pshufb xmm15, xmm11
    pxor xmm3, xmm15
    test r9, r9
    jnz rs_enc_ssse3_loop
rs_enc_ssse3_done:
    movdqu XMMWORD PTR [r10], xmm0
    movdqu XMMWORD PTR [r10 + 16], xmm1
    movdqu XMMWORD PTR [r10 + 32], xmm2
    movdqu XMMWORD PTR [r10 + 48], xmm3
    pxor xmm0, xmm0
    pxor xmm1, xmm1
    pxor xmm2, xmm2
    pxor xmm3, xmm3
    pxor xmm4, xmm4
    pxor xmm5, xmm5
    pxor xmm6, xmm6
    pxor xmm7, xmm7
    pxor xmm8, xmm8
    pxor xmm9, xmm9
    pxor xmm10, xmm10
    pxor xmm11, xmm11
    pxor xmm12, xmm12
    pxor xmm13, xmm13
    pxor xmm14, xmm14
    pxor xmm15, xmm15
    movdqu xmm6, XMMWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov QWORD PTR [rsp + 8], 0
    movdqu xmm7, XMMWORD PTR [rsp + 16]
    mov QWORD PTR [rsp + 16], 0
    mov QWORD PTR [rsp + 24], 0
    movdqu xmm8, XMMWORD PTR [rsp + 32]
    mov QWORD PTR [rsp + 32], 0
    mov QWORD PTR [rsp + 40], 0
    movdqu xmm9, XMMWORD PTR [rsp + 48]
    mov QWORD PTR [rsp + 48], 0
    mov QWORD PTR [rsp + 56], 0
    movdqu xmm10, XMMWORD PTR [rsp + 64]
    mov QWORD PTR [rsp + 64], 0
    mov QWORD PTR [rsp + 72], 0
    movdqu xmm11, XMMWORD PTR [rsp + 80]
    mov QWORD PTR [rsp + 80], 0
    mov QWORD PTR [rsp + 88], 0
    movdqu xmm12, XMMWORD PTR [rsp + 96]
    mov QWORD PTR [rsp + 96], 0
    mov QWORD PTR [rsp + 104], 0
    movdqu xmm13, XMMWORD PTR [rsp + 112]
    mov QWORD PTR [rsp + 112], 0
    mov QWORD PTR [rsp + 120], 0
    movdqu xmm14, XMMWORD PTR [rsp + 128]
    mov QWORD PTR [rsp + 128], 0
    mov QWORD PTR [rsp + 136], 0
    movdqu xmm15, XMMWORD PTR [rsp + 144]
    mov QWORD PTR [rsp + 144], 0
    mov QWORD PTR [rsp + 152], 0
    add rsp, 168
    xor rax, rax
    xor rcx, rcx
    xor rdx, rdx
    xor r8, r8
    xor r9, r9
    xor r10, r10
    xor r11, r11
    ret
ohqc_gf256_rs_encode_ssse3 ENDP

PUBLIC ohqc_gf256_mul_acc_avx2
ALIGN 16
ohqc_gf256_mul_acc_avx2 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 24
    mov QWORD PTR [rsp + 0], rdi
    mov QWORD PTR [rsp + 8], rsi
    mov rdi, rcx
    mov rsi, rdx
    mov rdx, r8
    mov rcx, r9
    mov r8, QWORD PTR [rsp + 64]
    vmovd xmm2, edx
    vpxor xmm3, xmm3, xmm3
    vpshufb xmm2, xmm2, xmm3
    vpand xmm0, xmm2, XMMWORD PTR [r8]
    vpcmpgtb xmm4, xmm3, xmm2
    vpand xmm4, xmm4, XMMWORD PTR [r8 + 64]
    vpaddb xmm2, xmm2, xmm2
    vpxor xmm2, xmm2, xmm4
    vpand xmm4, xmm2, XMMWORD PTR [r8 + 16]
    vpxor xmm0, xmm0, xmm4
    vpcmpgtb xmm4, xmm3, xmm2
    vpand xmm4, xmm4, XMMWORD PTR [r8 + 64]
    vpaddb xmm2, xmm2, xmm2
    vpxor xmm2, xmm2, xmm4
    vpand xmm4, xmm2, XMMWORD PTR [r8 + 32]
    vpxor xmm0, xmm0, xmm4
    vpcmpgtb xmm4, xmm3, xmm2
    vpand xmm4, xmm4, XMMWORD PTR [r8 + 64]
    vpaddb xmm2, xmm2, xmm2
    vpxor xmm2, xmm2, xmm4
    vpand xmm4, xmm2, XMMWORD PTR [r8 + 48]
    vpxor xmm0, xmm0, xmm4
    vpcmpgtb xmm4, xmm3, xmm2
    vpand xmm4, xmm4, XMMWORD PTR [r8 + 64]
    vpaddb xmm2, xmm2, xmm2
    vpxor xmm2, xmm2, xmm4
    vpand xmm1, xmm2, XMMWORD PTR [r8]
    vpcmpgtb xmm4, xmm3, xmm2
    vpand xmm4, xmm4, XMMWORD PTR [r8 + 64]
    vpaddb xmm2, xmm2, xmm2
    vpxor xmm2, xmm2, xmm4
    vpand xmm4, xmm2, XMMWORD PTR [r8 + 16]
    vpxor xmm1, xmm1, xmm4
    vpcmpgtb xmm4, xmm3, xmm2
    vpand xmm4, xmm4, XMMWORD PTR [r8 + 64]
    vpaddb xmm2, xmm2, xmm2
    vpxor xmm2, xmm2, xmm4
    vpand xmm4, xmm2, XMMWORD PTR [r8 + 32]
    vpxor xmm1, xmm1, xmm4
    vpcmpgtb xmm4, xmm3, xmm2
    vpand xmm4, xmm4, XMMWORD PTR [r8 + 64]
    vpaddb xmm2, xmm2, xmm2
    vpxor xmm2, xmm2, xmm4
    vpand xmm4, xmm2, XMMWORD PTR [r8 + 48]
    vpxor xmm1, xmm1, xmm4
    vinserti128 ymm0, ymm0, xmm0, 1
    vinserti128 ymm1, ymm1, xmm1, 1
    vbroadcasti128 ymm2, XMMWORD PTR [r8 + 80]
    test rcx, rcx
    jz gf256_avx2_done
gf256_avx2_loop:
    vmovdqu ymm3, YMMWORD PTR [rsi]
    vpand ymm4, ymm3, ymm2
    vpsrlw ymm3, ymm3, 4
    vpand ymm3, ymm3, ymm2
    vpshufb ymm4, ymm0, ymm4
    vpshufb ymm3, ymm1, ymm3
    vpxor ymm4, ymm4, ymm3
    vpxor ymm4, ymm4, YMMWORD PTR [rdi]
    vmovdqu YMMWORD PTR [rdi], ymm4
    add rsi, 32
    add rdi, 32
    dec rcx
    jnz gf256_avx2_loop
gf256_avx2_done:
    vpxor ymm0, ymm0, ymm0
    vpxor ymm1, ymm1, ymm1
    vpxor ymm2, ymm2, ymm2
    vpxor ymm3, ymm3, ymm3
    vpxor ymm4, ymm4, ymm4
    mov rdi, QWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov rsi, QWORD PTR [rsp + 8]
    mov QWORD PTR [rsp + 8], 0
    add rsp, 24
    xor r8, r8
    xor r9, r9
    xor rcx, rcx
    xor rdx, rdx
    vzeroupper
    ret
ohqc_gf256_mul_acc_avx2 ENDP

PUBLIC ohqc_gf256_mul_acc_ssse3
ALIGN 16
ohqc_gf256_mul_acc_ssse3 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 24
    mov QWORD PTR [rsp + 0], rdi
    mov QWORD PTR [rsp + 8], rsi
    mov rdi, rcx
    mov rsi, rdx
    mov rdx, r8
    mov rcx, r9
    mov r8, QWORD PTR [rsp + 64]
    movd xmm2, edx
    pxor xmm3, xmm3
    pshufb xmm2, xmm3
    movdqa xmm0, xmm2
    pand xmm0, XMMWORD PTR [r8]
    movdqa xmm4, xmm3
    pcmpgtb xmm4, xmm2
    pand xmm4, XMMWORD PTR [r8 + 64]
    paddb xmm2, xmm2
    pxor xmm2, xmm4
    movdqa xmm4, xmm2
    pand xmm4, XMMWORD PTR [r8 + 16]
    pxor xmm0, xmm4
    movdqa xmm4, xmm3
    pcmpgtb xmm4, xmm2
    pand xmm4, XMMWORD PTR [r8 + 64]
    paddb xmm2, xmm2
    pxor xmm2, xmm4
    movdqa xmm4, xmm2
    pand xmm4, XMMWORD PTR [r8 + 32]
    pxor xmm0, xmm4
    movdqa xmm4, xmm3
    pcmpgtb xmm4, xmm2
    pand xmm4, XMMWORD PTR [r8 + 64]
    paddb xmm2, xmm2
    pxor xmm2, xmm4
    movdqa xmm4, xmm2
    pand xmm4, XMMWORD PTR [r8 + 48]
    pxor xmm0, xmm4
    movdqa xmm4, xmm3
    pcmpgtb xmm4, xmm2
    pand xmm4, XMMWORD PTR [r8 + 64]
    paddb xmm2, xmm2
    pxor xmm2, xmm4
    movdqa xmm1, xmm2
    pand xmm1, XMMWORD PTR [r8]
    movdqa xmm4, xmm3
    pcmpgtb xmm4, xmm2
    pand xmm4, XMMWORD PTR [r8 + 64]
    paddb xmm2, xmm2
    pxor xmm2, xmm4
    movdqa xmm4, xmm2
    pand xmm4, XMMWORD PTR [r8 + 16]
    pxor xmm1, xmm4
    movdqa xmm4, xmm3
    pcmpgtb xmm4, xmm2
    pand xmm4, XMMWORD PTR [r8 + 64]
    paddb xmm2, xmm2
    pxor xmm2, xmm4
    movdqa xmm4, xmm2
    pand xmm4, XMMWORD PTR [r8 + 32]
    pxor xmm1, xmm4
    movdqa xmm4, xmm3
    pcmpgtb xmm4, xmm2
    pand xmm4, XMMWORD PTR [r8 + 64]
    paddb xmm2, xmm2
    pxor xmm2, xmm4
    movdqa xmm4, xmm2
    pand xmm4, XMMWORD PTR [r8 + 48]
    pxor xmm1, xmm4
    movdqa xmm2, XMMWORD PTR [r8 + 80]
    test rcx, rcx
    jz gf256_sse_done
gf256_sse_loop:
    movdqu xmm3, XMMWORD PTR [rsi]
    movdqa xmm4, xmm3
    pand xmm4, xmm2
    psrlw xmm3, 4
    pand xmm3, xmm2
    movdqa xmm5, xmm0
    pshufb xmm5, xmm4
    movdqa xmm4, xmm1
    pshufb xmm4, xmm3
    pxor xmm5, xmm4
    movdqu xmm3, XMMWORD PTR [rdi]
    pxor xmm5, xmm3
    movdqu XMMWORD PTR [rdi], xmm5
    add rsi, 16
    add rdi, 16
    dec rcx
    jnz gf256_sse_loop
gf256_sse_done:
    pxor xmm0, xmm0
    pxor xmm1, xmm1
    pxor xmm2, xmm2
    pxor xmm3, xmm3
    pxor xmm4, xmm4
    pxor xmm5, xmm5
    mov rdi, QWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov rsi, QWORD PTR [rsp + 8]
    mov QWORD PTR [rsp + 8], 0
    add rsp, 24
    xor r8, r8
    xor r9, r9
    xor rcx, rcx
    xor rdx, rdx
    ret
ohqc_gf256_mul_acc_ssse3 ENDP

PUBLIC ohqc_gf256_rs_encode_gfni_avx2
ALIGN 16
ohqc_gf256_rs_encode_gfni_avx2 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    mov r10, rcx
    mov rax, r8
    mov r8, rdx
    mov r11, r9
    mov r9, rax
    vpxor ymm0, ymm0, ymm0
    vpxor ymm1, ymm1, ymm1
    vmovdqu ymm2, YMMWORD PTR [r11]
    vmovdqu ymm3, YMMWORD PTR [r11 + 32]
    test r9, r9
    jz rs_enc_gfni2_done
rs_enc_gfni2_loop:
    dec r9
    vextracti128 xmm4, ymm1, 1
    vpextrb eax, xmm4, 15
    movzx ecx, BYTE PTR [r8 + r9]
    xor eax, ecx
    vperm2i128 ymm5, ymm0, ymm1, 33
    vpalignr ymm1, ymm1, ymm5, 15
    vperm2i128 ymm5, ymm0, ymm0, 8
    vpalignr ymm0, ymm0, ymm5, 15
    vmovd xmm4, eax
    vpbroadcastb ymm4, xmm4
    vgf2p8mulb ymm5, ymm4, ymm2
    vpxor ymm0, ymm0, ymm5
    vgf2p8mulb ymm5, ymm4, ymm3
    vpxor ymm1, ymm1, ymm5
    test r9, r9
    jnz rs_enc_gfni2_loop
rs_enc_gfni2_done:
    vmovdqu YMMWORD PTR [r10], ymm0
    vmovdqu YMMWORD PTR [r10 + 32], ymm1
    vpxor ymm0, ymm0, ymm0
    vpxor ymm1, ymm1, ymm1
    vpxor ymm2, ymm2, ymm2
    vpxor ymm3, ymm3, ymm3
    vpxor ymm4, ymm4, ymm4
    vpxor ymm5, ymm5, ymm5
    xor rax, rax
    xor rcx, rcx
    xor rdx, rdx
    xor r8, r8
    xor r9, r9
    xor r10, r10
    xor r11, r11
    vzeroupper
    ret
ohqc_gf256_rs_encode_gfni_avx2 ENDP

PUBLIC ohqc_rs_decode_ct_gfni_avx2
ALIGN 16
ohqc_rs_decode_ct_gfni_avx2 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 184
    mov QWORD PTR [rsp + 0], rdi
    mov QWORD PTR [rsp + 8], rsi
    vmovdqu XMMWORD PTR [rsp + 16], xmm6
    vmovdqu XMMWORD PTR [rsp + 32], xmm7
    vmovdqu XMMWORD PTR [rsp + 48], xmm8
    vmovdqu XMMWORD PTR [rsp + 64], xmm9
    vmovdqu XMMWORD PTR [rsp + 80], xmm10
    vmovdqu XMMWORD PTR [rsp + 96], xmm11
    vmovdqu XMMWORD PTR [rsp + 112], xmm12
    vmovdqu XMMWORD PTR [rsp + 128], xmm13
    vmovdqu XMMWORD PTR [rsp + 144], xmm14
    vmovdqu XMMWORD PTR [rsp + 160], xmm15
    vmovq xmm15, rdx
    vmovq xmm14, rcx
    vpunpcklqdq xmm15, xmm15, xmm14
    vmovq xmm14, r9
    vinserti128 ymm15, ymm15, xmm14, 1
    mov rsi, rdx
    mov r10, QWORD PTR [rsp + 224]
    lea r11, [rs_gfni_consts]
    vmovdqa ymm12, YMMWORD PTR [r11]
    vmovdqa ymm13, YMMWORD PTR [r11 + 32]
    vpxor ymm0, ymm0, ymm0
    vpxor ymm1, ymm1, ymm1
    mov rcx, r8
rs_dec2_syn_loop:
    dec rcx
    movzx eax, BYTE PTR [rsi + rcx]
    vmovd xmm9, eax
    vpbroadcastb ymm9, xmm9
    vgf2p8mulb ymm0, ymm0, ymm12
    vgf2p8mulb ymm1, ymm1, ymm13
    vpxor ymm0, ymm0, ymm9
    vpxor ymm1, ymm1, ymm9
    test rcx, rcx
    jnz rs_dec2_syn_loop
    vmovdqa ymm12, YMMWORD PTR [r11 + 64]
    vmovdqa ymm13, YMMWORD PTR [r11 + 96]
    lea r11, [r10 + r10]
    vmovd xmm9, r11d
    vpbroadcastb ymm9, xmm9
    vpcmpgtb ymm10, ymm9, ymm12
    vpcmpgtb ymm11, ymm9, ymm13
    vpand ymm0, ymm0, ymm10
    vpand ymm1, ymm1, ymm11
    mov eax, 1
    vmovq xmm2, rax
    vpxor ymm3, ymm3, ymm3
    vmovq xmm4, rax
    vpxor ymm5, ymm5, ymm5
    vpxor ymm6, ymm6, ymm6
    vpxor ymm7, ymm7, ymm7
    vmovdqa ymm8, ymm0
    vmovdqa ymm9, ymm1
    xor rdi, rdi
    mov rsi, 1
    xor r9, r9
rs_dec2_bm_loop:
    vperm2i128 ymm10, ymm6, ymm7, 33
    vpalignr ymm7, ymm7, ymm10, 15
    vperm2i128 ymm10, ymm6, ymm6, 8
    vpalignr ymm6, ymm6, ymm10, 15
    vpextrb eax, xmm8, 0
    vmovd xmm10, eax
    vpor ymm6, ymm6, ymm10
    vperm2i128 ymm10, ymm8, ymm9, 33
    vpalignr ymm8, ymm10, ymm8, 1
    vperm2i128 ymm10, ymm9, ymm9, 129
    vpalignr ymm9, ymm10, ymm9, 1
    vmovd xmm10, edi
    vpbroadcastb ymm10, xmm10
    vpcmpgtb ymm11, ymm12, ymm10
    vpandn ymm11, ymm11, ymm2
    vgf2p8mulb ymm11, ymm11, ymm6
    vpcmpgtb ymm10, ymm13, ymm10
    vpandn ymm10, ymm10, ymm3
    vgf2p8mulb ymm10, ymm10, ymm7
    vpxor ymm10, ymm11, ymm10
    vextracti128 xmm11, ymm10, 1
    vpxor xmm10, xmm10, xmm11
    vpsrldq xmm11, xmm10, 8
    vpxor xmm10, xmm10, xmm11
    vmovq rax, xmm10
    mov rdx, rax
    shr rdx, 32
    xor eax, edx
    mov edx, eax
    shr edx, 16
    xor eax, edx
    mov edx, eax
    shr edx, 8
    xor eax, edx
    movzx eax, al
    mov rcx, 102040810204080h
    vmovq xmm14, rcx
    vmovq xmm10, rsi
    vgf2p8affineinvqb xmm10, xmm10, xmm14, 0
    vmovd xmm11, eax
    vgf2p8mulb xmm11, xmm11, xmm10
    vpbroadcastb ymm10, xmm11
    vperm2i128 ymm11, ymm4, ymm5, 33
    vpalignr ymm5, ymm5, ymm11, 15
    vperm2i128 ymm11, ymm4, ymm4, 8
    vpalignr ymm4, ymm4, ymm11, 15
    xor edx, edx
    test rax, rax
    setne dl
    lea rcx, [rdi + rdi]
    cmp rcx, r9
    setbe cl
    movzx ecx, cl
    and rdx, rcx
    neg rdx
    vmovq xmm14, rdx
    vpbroadcastq ymm14, xmm14
    vgf2p8mulb ymm11, ymm10, ymm4
    vpxor ymm4, ymm4, ymm2
    vpandn ymm4, ymm14, ymm4
    vpxor ymm4, ymm4, ymm2
    vpxor ymm2, ymm2, ymm11
    vgf2p8mulb ymm11, ymm10, ymm5
    vpxor ymm5, ymm5, ymm3
    vpandn ymm5, ymm14, ymm5
    vpxor ymm5, ymm5, ymm3
    vpxor ymm3, ymm3, ymm11
    lea rcx, [r9 + 1]
    sub rcx, rdi
    test rdx, rdx
    cmovne rdi, rcx
    cmovne rsi, rax
    inc r9
    cmp r9, r11
    jb rs_dec2_bm_loop
    vmovd xmm9, r10d
    vpbroadcastb ymm9, xmm9
    vpcmpgtb ymm10, ymm12, ymm9
    vpandn ymm2, ymm10, ymm2
    vpcmpgtb ymm10, ymm13, ymm9
    vpandn ymm3, ymm10, ymm3
    vpxor ymm4, ymm4, ymm4
    vpxor ymm5, ymm5, ymm5
    vmovdqa ymm6, ymm0
    vmovdqa ymm7, ymm1
    vmovdqa ymm8, ymm2
    vmovdqa ymm9, ymm3
    mov rcx, r10
rs_dec2_omega_loop:
    vpbroadcastb ymm10, xmm8
    vgf2p8mulb ymm11, ymm10, ymm6
    vpxor ymm4, ymm4, ymm11
    vgf2p8mulb ymm11, ymm10, ymm7
    vpxor ymm5, ymm5, ymm11
    vperm2i128 ymm10, ymm6, ymm7, 33
    vpalignr ymm7, ymm7, ymm10, 15
    vperm2i128 ymm10, ymm6, ymm6, 8
    vpalignr ymm6, ymm6, ymm10, 15
    vperm2i128 ymm10, ymm8, ymm9, 33
    vpalignr ymm8, ymm10, ymm8, 1
    vperm2i128 ymm10, ymm9, ymm9, 129
    vpalignr ymm9, ymm10, ymm9, 1
    dec rcx
    jnz rs_dec2_omega_loop
    vmovd xmm9, r10d
    vpbroadcastb ymm9, xmm9
    vpcmpgtb ymm10, ymm9, ymm12
    vpand ymm4, ymm4, ymm10
    lea rax, [rs_gfni_consts]
    vmovdqa ymm13, YMMWORD PTR [rax + 128]
    vperm2i128 ymm3, ymm2, ymm2, 1
    vpshufb ymm3, ymm3, ymm13
    vperm2i128 ymm4, ymm4, ymm4, 1
    vpshufb ymm4, ymm4, ymm13
    vpxor ymm0, ymm0, ymm0
    vpxor ymm1, ymm1, ymm1
    vpxor ymm2, ymm2, ymm2
    vpxor ymm14, ymm14, ymm14
    mov rax, 102040810204080h
    vmovq xmm5, rax
    vpbroadcastq ymm5, xmm5
    xor rsi, rsi
    xor r9, r9
    xor r11, r11
rs_dec2_chien_chunk_loop:
    lea rax, [rs_gfni_consts]
    add rax, r11
    vmovdqa ymm6, YMMWORD PTR [rax + 192]
    vpxor ymm8, ymm8, ymm8
    vpxor ymm9, ymm9, ymm9
    vmovdqa ymm10, ymm3
    vmovdqa ymm11, ymm4
    mov rcx, 32
rs_dec2_chien_eval:
    vpbroadcastb ymm7, xmm10
    vgf2p8mulb ymm8, ymm8, ymm6
    vpxor ymm8, ymm8, ymm7
    vpbroadcastb ymm7, xmm11
    vgf2p8mulb ymm9, ymm9, ymm6
    vpxor ymm9, ymm9, ymm7
    vperm2i128 ymm7, ymm10, ymm10, 129
    vpalignr ymm10, ymm7, ymm10, 1
    vperm2i128 ymm7, ymm11, ymm11, 129
    vpalignr ymm11, ymm7, ymm11, 1
    dec rcx
    jnz rs_dec2_chien_eval
    vgf2p8mulb ymm7, ymm6, ymm6
    vpxor ymm6, ymm6, ymm6
    vmovdqa ymm10, ymm3
    mov rcx, 16
rs_dec2_chien_den:
    vpbroadcastb ymm11, xmm10
    vgf2p8mulb ymm6, ymm6, ymm7
    vpxor ymm6, ymm6, ymm11
    vperm2i128 ymm11, ymm10, ymm10, 129
    vpalignr ymm10, ymm11, ymm10, 2
    dec rcx
    jnz rs_dec2_chien_den
    mov rax, r8
    sub rax, r11
    cmp rax, 32
    jbe rs_dec2_rem_ok
    mov rax, 32
rs_dec2_rem_ok:
    vmovd xmm10, eax
    vpbroadcastb ymm10, xmm10
    vpcmpgtb ymm10, ymm10, ymm12
    vgf2p8affineinvqb ymm7, ymm6, ymm5, 0
    vgf2p8mulb ymm7, ymm9, ymm7
    vpcmpeqb ymm8, ymm8, ymm14
    vpand ymm8, ymm8, ymm10
    vpcmpeqb ymm6, ymm6, ymm14
    vpmovmskb eax, ymm8
    vpmovmskb ecx, ymm6
    and ecx, eax
    xor edx, edx
    test ecx, ecx
    setne dl
    or r9, rdx
    mov edx, eax
    shr edx, 1
    and edx, 1431655765
    sub eax, edx
    mov edx, eax
    and eax, 858993459
    shr edx, 2
    and edx, 858993459
    add eax, edx
    mov edx, eax
    shr edx, 4
    add eax, edx
    and eax, 252645135
    mov edx, 16843009
    imul rax, rdx
    shr rax, 24
    movzx eax, al
    add rsi, rax
    vpandn ymm8, ymm6, ymm8
    vpand ymm7, ymm7, ymm8
    vmovq rax, xmm15
    add rax, r11
    mov rcx, r8
    sub rcx, r11
    cmp rcx, 32
    jb rs_dec2_load_tail
    vmovdqu ymm11, YMMWORD PTR [rax]
    jmp rs_dec2_load_done
rs_dec2_load_tail:
    cmp rcx, 16
    jb rs_dec2_load_lt16
    vmovdqu xmm11, XMMWORD PTR [rax]
    je rs_dec2_load_done
    vpxor xmm10, xmm10, xmm10
rs_dec2_load_hi_loop:
    dec rcx
    vpslldq xmm10, xmm10, 1
    movzx edx, BYTE PTR [rax + rcx]
    vmovd xmm6, edx
    vpor xmm10, xmm10, xmm6
    cmp rcx, 16
    ja rs_dec2_load_hi_loop
    vinserti128 ymm11, ymm11, xmm10, 1
    jmp rs_dec2_load_done
rs_dec2_load_lt16:
    vpxor ymm11, ymm11, ymm11
rs_dec2_load_lo_loop:
    dec rcx
    vpslldq xmm11, xmm11, 1
    movzx edx, BYTE PTR [rax + rcx]
    vmovd xmm6, edx
    vpor xmm11, xmm11, xmm6
    test rcx, rcx
    jnz rs_dec2_load_lo_loop
rs_dec2_load_done:
    vpxor ymm11, ymm11, ymm7
    cmp r11, 0
    je rs_dec2_store_c0
    cmp r11, 32
    je rs_dec2_store_c1
    vmovdqa ymm2, ymm11
    jmp rs_dec2_next_chunk
rs_dec2_store_c0:
    vmovdqa ymm0, ymm11
    jmp rs_dec2_next_chunk
rs_dec2_store_c1:
    vmovdqa ymm1, ymm11
rs_dec2_next_chunk:
    add r11, 32
    cmp r11, r8
    jb rs_dec2_chien_chunk_loop
    lea rax, [rs_gfni_consts]
    vmovdqa ymm6, YMMWORD PTR [rax]
    vmovdqa ymm7, YMMWORD PTR [rax + 32]
    vmovdqa ymm10, YMMWORD PTR [rax + 96]
    vpxor ymm4, ymm4, ymm4
    vpxor ymm5, ymm5, ymm5
    cmp r8, 64
    jbe rs_dec2_resyn_c1
    vperm2i128 ymm8, ymm2, ymm2, 1
    vpshufb ymm8, ymm8, ymm13
    mov rcx, 32
rs_dec2_resyn_loop2:
    vpbroadcastb ymm9, xmm8
    vgf2p8mulb ymm4, ymm4, ymm6
    vgf2p8mulb ymm5, ymm5, ymm7
    vpxor ymm4, ymm4, ymm9
    vpxor ymm5, ymm5, ymm9
    vperm2i128 ymm9, ymm8, ymm8, 129
    vpalignr ymm8, ymm9, ymm8, 1
    dec rcx
    jnz rs_dec2_resyn_loop2
rs_dec2_resyn_c1:
    cmp r8, 32
    jbe rs_dec2_resyn_c0
    vperm2i128 ymm8, ymm1, ymm1, 1
    vpshufb ymm8, ymm8, ymm13
    mov rcx, 32
rs_dec2_resyn_loop1:
    vpbroadcastb ymm9, xmm8
    vgf2p8mulb ymm4, ymm4, ymm6
    vgf2p8mulb ymm5, ymm5, ymm7
    vpxor ymm4, ymm4, ymm9
    vpxor ymm5, ymm5, ymm9
    vperm2i128 ymm9, ymm8, ymm8, 129
    vpalignr ymm8, ymm9, ymm8, 1
    dec rcx
    jnz rs_dec2_resyn_loop1
rs_dec2_resyn_c0:
    vperm2i128 ymm8, ymm0, ymm0, 1
    vpshufb ymm8, ymm8, ymm13
    mov rcx, 32
rs_dec2_resyn_loop0:
    vpbroadcastb ymm9, xmm8
    vgf2p8mulb ymm4, ymm4, ymm6
    vgf2p8mulb ymm5, ymm5, ymm7
    vpxor ymm4, ymm4, ymm9
    vpxor ymm5, ymm5, ymm9
    vperm2i128 ymm9, ymm8, ymm8, 129
    vpalignr ymm8, ymm9, ymm8, 1
    dec rcx
    jnz rs_dec2_resyn_loop0
    lea rax, [r10 + r10]
    vmovd xmm9, eax
    vpbroadcastb ymm9, xmm9
    vpcmpgtb ymm11, ymm9, ymm12
    vpand ymm4, ymm4, ymm11
    vpcmpgtb ymm11, ymm9, ymm10
    vpand ymm5, ymm5, ymm11
    vpor ymm4, ymm4, ymm5
    xor edx, edx
    vptest ymm4, ymm4
    sete dl
    vextracti128 xmm10, ymm15, 1
    vmovq r11, xmm10
    mov rcx, r8
    sub rcx, r11
rs_dec2_shift_msg:
    test rcx, rcx
    jbe rs_dec2_store_init
    vperm2i128 ymm9, ymm0, ymm1, 33
    vpalignr ymm0, ymm9, ymm0, 1
    vperm2i128 ymm9, ymm1, ymm2, 33
    vpalignr ymm1, ymm9, ymm1, 1
    vperm2i128 ymm9, ymm2, ymm2, 129
    vpalignr ymm2, ymm9, ymm2, 1
    dec rcx
    jmp rs_dec2_shift_msg
rs_dec2_store_init:
    vpsrldq xmm10, xmm15, 8
    vmovq r8, xmm10
    xor rcx, rcx
rs_dec2_store_loop:
    vpextrb eax, xmm0, 0
    mov BYTE PTR [r8 + rcx], al
    vperm2i128 ymm9, ymm0, ymm1, 33
    vpalignr ymm0, ymm9, ymm0, 1
    vperm2i128 ymm9, ymm1, ymm2, 33
    vpalignr ymm1, ymm9, ymm1, 1
    vperm2i128 ymm9, ymm2, ymm2, 129
    vpalignr ymm2, ymm9, ymm2, 1
    inc rcx
    cmp rcx, r11
    jb rs_dec2_store_loop
    xor eax, eax
    cmp rdi, r10
    setbe al
    xor ecx, ecx
    cmp rsi, rdi
    sete cl
    and eax, ecx
    mov ecx, 1
    sub ecx, r9d
    and eax, ecx
    and eax, edx
    vpxor ymm0, ymm0, ymm0
    vpxor ymm1, ymm1, ymm1
    vpxor ymm2, ymm2, ymm2
    vpxor ymm3, ymm3, ymm3
    vpxor ymm4, ymm4, ymm4
    vpxor ymm5, ymm5, ymm5
    vpxor ymm6, ymm6, ymm6
    vpxor ymm7, ymm7, ymm7
    vpxor ymm8, ymm8, ymm8
    vpxor ymm9, ymm9, ymm9
    vpxor ymm10, ymm10, ymm10
    vpxor ymm11, ymm11, ymm11
    vpxor ymm12, ymm12, ymm12
    vpxor ymm13, ymm13, ymm13
    vpxor ymm14, ymm14, ymm14
    vpxor ymm15, ymm15, ymm15
    vmovdqu xmm6, XMMWORD PTR [rsp + 16]
    mov QWORD PTR [rsp + 16], 0
    mov QWORD PTR [rsp + 24], 0
    vmovdqu xmm7, XMMWORD PTR [rsp + 32]
    mov QWORD PTR [rsp + 32], 0
    mov QWORD PTR [rsp + 40], 0
    vmovdqu xmm8, XMMWORD PTR [rsp + 48]
    mov QWORD PTR [rsp + 48], 0
    mov QWORD PTR [rsp + 56], 0
    vmovdqu xmm9, XMMWORD PTR [rsp + 64]
    mov QWORD PTR [rsp + 64], 0
    mov QWORD PTR [rsp + 72], 0
    vmovdqu xmm10, XMMWORD PTR [rsp + 80]
    mov QWORD PTR [rsp + 80], 0
    mov QWORD PTR [rsp + 88], 0
    vmovdqu xmm11, XMMWORD PTR [rsp + 96]
    mov QWORD PTR [rsp + 96], 0
    mov QWORD PTR [rsp + 104], 0
    vmovdqu xmm12, XMMWORD PTR [rsp + 112]
    mov QWORD PTR [rsp + 112], 0
    mov QWORD PTR [rsp + 120], 0
    vmovdqu xmm13, XMMWORD PTR [rsp + 128]
    mov QWORD PTR [rsp + 128], 0
    mov QWORD PTR [rsp + 136], 0
    vmovdqu xmm14, XMMWORD PTR [rsp + 144]
    mov QWORD PTR [rsp + 144], 0
    mov QWORD PTR [rsp + 152], 0
    vmovdqu xmm15, XMMWORD PTR [rsp + 160]
    mov QWORD PTR [rsp + 160], 0
    mov QWORD PTR [rsp + 168], 0
    mov rdi, QWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov rsi, QWORD PTR [rsp + 8]
    mov QWORD PTR [rsp + 8], 0
    add rsp, 184
    xor rcx, rcx
    xor rdx, rdx
    xor r8, r8
    xor r9, r9
    xor r10, r10
    xor r11, r11
    vzeroupper
    ret
ohqc_rs_decode_ct_gfni_avx2 ENDP

PUBLIC ohqc_gf256_syn64_gfni_avx2
ALIGN 16
ohqc_gf256_syn64_gfni_avx2 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    mov r11, r9
    mov r10, r8
    mov r9, rdx
    mov r8, rcx
    lea rcx, [rs_gfni_consts]
    vmovdqa ymm2, YMMWORD PTR [rcx]
    vmovdqa ymm3, YMMWORD PTR [rcx + 32]
    vpxor ymm0, ymm0, ymm0
    vpxor ymm1, ymm1, ymm1
    test r10, r10
    jz syn64_gfni2_mask
syn64_gfni2_loop:
    dec r10
    movzx eax, BYTE PTR [r9 + r10]
    vmovd xmm4, eax
    vpbroadcastb ymm4, xmm4
    vgf2p8mulb ymm0, ymm0, ymm2
    vgf2p8mulb ymm1, ymm1, ymm3
    vpxor ymm0, ymm0, ymm4
    vpxor ymm1, ymm1, ymm4
    test r10, r10
    jnz syn64_gfni2_loop
syn64_gfni2_mask:
    vmovd xmm4, r11d
    vpbroadcastb ymm4, xmm4
    vmovdqa ymm5, YMMWORD PTR [rcx + 64]
    vpcmpgtb ymm5, ymm4, ymm5
    vpand ymm0, ymm0, ymm5
    vmovdqa ymm5, YMMWORD PTR [rcx + 96]
    vpcmpgtb ymm5, ymm4, ymm5
    vpand ymm1, ymm1, ymm5
    vmovdqu YMMWORD PTR [r8], ymm0
    vmovdqu YMMWORD PTR [r8 + 32], ymm1
    vpxor ymm0, ymm0, ymm0
    vpxor ymm1, ymm1, ymm1
    vpxor ymm2, ymm2, ymm2
    vpxor ymm3, ymm3, ymm3
    vpxor ymm4, ymm4, ymm4
    vpxor ymm5, ymm5, ymm5
    xor rax, rax
    xor rcx, rcx
    xor rdx, rdx
    xor r8, r8
    xor r9, r9
    xor r10, r10
    xor r11, r11
    vzeroupper
    ret
ohqc_gf256_syn64_gfni_avx2 ENDP

PUBLIC ohqc_gmd_rs_trial_ct_gfni_avx2
ALIGN 16
ohqc_gmd_rs_trial_ct_gfni_avx2 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 184
    mov QWORD PTR [rsp + 0], rdi
    mov QWORD PTR [rsp + 8], rsi
    vmovdqu XMMWORD PTR [rsp + 16], xmm6
    vmovdqu XMMWORD PTR [rsp + 32], xmm7
    vmovdqu XMMWORD PTR [rsp + 48], xmm8
    vmovdqu XMMWORD PTR [rsp + 64], xmm9
    vmovdqu XMMWORD PTR [rsp + 80], xmm10
    vmovdqu XMMWORD PTR [rsp + 96], xmm11
    vmovdqu XMMWORD PTR [rsp + 112], xmm12
    vmovdqu XMMWORD PTR [rsp + 128], xmm13
    vmovdqu XMMWORD PTR [rsp + 144], xmm14
    vmovdqu XMMWORD PTR [rsp + 160], xmm15
    vmovq xmm15, rdx
    vmovq xmm14, rcx
    vpunpcklqdq xmm15, xmm15, xmm14
    mov rax, QWORD PTR [rsp + 224]
    vmovq xmm14, rax
    mov rcx, QWORD PTR [rsp + 232]
    vmovq xmm13, rcx
    vpunpcklqdq xmm14, xmm14, xmm13
    vinserti128 ymm15, ymm15, xmm14, 1
    mov r10, r8
    mov r8, r9
    lea r11, [rs_gfni_consts]
    vmovdqa ymm12, YMMWORD PTR [r11 + 64]
    vmovdqa ymm13, YMMWORD PTR [r11 + 96]
    mov rdx, rcx
    and rdx, 255
    shr rcx, 8
    and rcx, 255
    lea r11, [rcx + rcx]
    vpxor ymm0, ymm0, ymm0
    vpxor ymm1, ymm1, ymm1
    vmovdqu ymm6, YMMWORD PTR [r10]
    vmovdqu ymm7, YMMWORD PTR [r10 + 32]
    vmovdqu ymm8, YMMWORD PTR [r10 + 64]
    vmovdqu ymm9, YMMWORD PTR [r10 + 96]
    lea rax, [rdx + 1]
gmd2_xi_loop:
    vpbroadcastb ymm10, xmm8
    vgf2p8mulb ymm11, ymm10, ymm6
    vpxor ymm0, ymm0, ymm11
    vgf2p8mulb ymm11, ymm10, ymm7
    vpxor ymm1, ymm1, ymm11
    vperm2i128 ymm10, ymm6, ymm7, 33
    vpalignr ymm7, ymm7, ymm10, 15
    vperm2i128 ymm10, ymm6, ymm6, 8
    vpalignr ymm6, ymm6, ymm10, 15
    vperm2i128 ymm10, ymm8, ymm9, 33
    vpalignr ymm8, ymm10, ymm8, 1
    vperm2i128 ymm10, ymm9, ymm9, 129
    vpalignr ymm9, ymm10, ymm9, 1
    dec rax
    jnz gmd2_xi_loop
    vmovd xmm9, r11d
    vpbroadcastb ymm9, xmm9
    vpcmpgtb ymm10, ymm9, ymm12
    vpcmpgtb ymm11, ymm9, ymm13
    vpand ymm0, ymm0, ymm10
    vpand ymm1, ymm1, ymm11
    vmovdqa ymm8, ymm0
    vmovdqa ymm9, ymm1
    mov rax, rdx
    test rax, rax
    jz gmd2_bm_init
gmd2_xi_shift:
    vperm2i128 ymm10, ymm8, ymm9, 33
    vpalignr ymm8, ymm10, ymm8, 1
    vperm2i128 ymm10, ymm9, ymm9, 129
    vpalignr ymm9, ymm10, ymm9, 1
    dec rax
    jnz gmd2_xi_shift
gmd2_bm_init:
    sub r11, rdx
    mov eax, 1
    vmovq xmm2, rax
    vpxor ymm3, ymm3, ymm3
    vmovq xmm4, rax
    vpxor ymm5, ymm5, ymm5
    vpxor ymm6, ymm6, ymm6
    vpxor ymm7, ymm7, ymm7
    xor rdi, rdi
    mov rsi, 1
    xor r9, r9
    test r11, r11
    jz gmd2_after_bm
gmd2_bm_loop:
    vperm2i128 ymm10, ymm6, ymm7, 33
    vpalignr ymm7, ymm7, ymm10, 15
    vperm2i128 ymm10, ymm6, ymm6, 8
    vpalignr ymm6, ymm6, ymm10, 15
    vpextrb eax, xmm8, 0
    vmovd xmm10, eax
    vpor ymm6, ymm6, ymm10
    vperm2i128 ymm10, ymm8, ymm9, 33
    vpalignr ymm8, ymm10, ymm8, 1
    vperm2i128 ymm10, ymm9, ymm9, 129
    vpalignr ymm9, ymm10, ymm9, 1
    vmovd xmm10, edi
    vpbroadcastb ymm10, xmm10
    vpcmpgtb ymm11, ymm12, ymm10
    vpandn ymm11, ymm11, ymm2
    vgf2p8mulb ymm11, ymm11, ymm6
    vpcmpgtb ymm10, ymm13, ymm10
    vpandn ymm10, ymm10, ymm3
    vgf2p8mulb ymm10, ymm10, ymm7
    vpxor ymm10, ymm11, ymm10
    vextracti128 xmm11, ymm10, 1
    vpxor xmm10, xmm10, xmm11
    vpsrldq xmm11, xmm10, 8
    vpxor xmm10, xmm10, xmm11
    vmovq rax, xmm10
    mov rdx, rax
    shr rdx, 32
    xor eax, edx
    mov edx, eax
    shr edx, 16
    xor eax, edx
    mov edx, eax
    shr edx, 8
    xor eax, edx
    movzx eax, al
    mov rcx, 102040810204080h
    vmovq xmm14, rcx
    vmovq xmm10, rsi
    vgf2p8affineinvqb xmm10, xmm10, xmm14, 0
    vmovd xmm11, eax
    vgf2p8mulb xmm11, xmm11, xmm10
    vpbroadcastb ymm10, xmm11
    vperm2i128 ymm11, ymm4, ymm5, 33
    vpalignr ymm5, ymm5, ymm11, 15
    vperm2i128 ymm11, ymm4, ymm4, 8
    vpalignr ymm4, ymm4, ymm11, 15
    xor edx, edx
    test rax, rax
    setne dl
    lea rcx, [rdi + rdi]
    cmp rcx, r9
    setbe cl
    movzx ecx, cl
    and rdx, rcx
    neg rdx
    vmovq xmm14, rdx
    vpbroadcastq ymm14, xmm14
    vgf2p8mulb ymm11, ymm10, ymm4
    vpxor ymm4, ymm4, ymm2
    vpandn ymm4, ymm14, ymm4
    vpxor ymm4, ymm4, ymm2
    vpxor ymm2, ymm2, ymm11
    vgf2p8mulb ymm11, ymm10, ymm5
    vpxor ymm5, ymm5, ymm3
    vpandn ymm5, ymm14, ymm5
    vpxor ymm5, ymm5, ymm3
    vpxor ymm3, ymm3, ymm11
    lea rcx, [r9 + 1]
    sub rcx, rdi
    test rdx, rdx
    cmovne rdi, rcx
    cmovne rsi, rax
    inc r9
    cmp r9, r11
    jb gmd2_bm_loop
gmd2_after_bm:
    vmovd xmm9, r11d
    vpbroadcastb ymm9, xmm9
    vpcmpgtb ymm10, ymm12, ymm9
    vpandn ymm2, ymm10, ymm2
    vpcmpgtb ymm10, ymm13, ymm9
    vpandn ymm3, ymm10, ymm3
    vextracti128 xmm10, ymm15, 1
    vpextrq rcx, xmm10, 1
    mov rdx, rcx
    and rdx, 255
    shr rcx, 8
    and rcx, 255
    lea rsi, [rcx + rcx]
    vpxor ymm4, ymm4, ymm4
    vpxor ymm5, ymm5, ymm5
    vmovdqa ymm6, ymm2
    vmovdqa ymm7, ymm3
    vmovdqu ymm8, YMMWORD PTR [r10 + 64]
    vmovdqu ymm9, YMMWORD PTR [r10 + 96]
    lea rcx, [rdx + 1]
gmd2_psi_loop:
    vpbroadcastb ymm10, xmm8
    vgf2p8mulb ymm11, ymm10, ymm6
    vpxor ymm4, ymm4, ymm11
    vgf2p8mulb ymm11, ymm10, ymm7
    vpxor ymm5, ymm5, ymm11
    vperm2i128 ymm10, ymm6, ymm7, 33
    vpalignr ymm7, ymm7, ymm10, 15
    vperm2i128 ymm10, ymm6, ymm6, 8
    vpalignr ymm6, ymm6, ymm10, 15
    vperm2i128 ymm10, ymm8, ymm9, 33
    vpalignr ymm8, ymm10, ymm8, 1
    vperm2i128 ymm10, ymm9, ymm9, 129
    vpalignr ymm9, ymm10, ymm9, 1
    dec rcx
    jnz gmd2_psi_loop
    vmovd xmm9, esi
    vpbroadcastb ymm9, xmm9
    vpcmpgtb ymm10, ymm12, ymm9
    vpandn ymm2, ymm10, ymm4
    vpcmpgtb ymm10, ymm13, ymm9
    vpandn ymm3, ymm10, ymm5
    vpxor ymm4, ymm4, ymm4
    vpxor ymm5, ymm5, ymm5
    vmovdqu ymm6, YMMWORD PTR [r10]
    vmovdqu ymm7, YMMWORD PTR [r10 + 32]
    vmovdqa ymm8, ymm2
    vmovdqa ymm9, ymm3
    mov rcx, rsi
gmd2_omega_loop:
    vpbroadcastb ymm10, xmm8
    vgf2p8mulb ymm11, ymm10, ymm6
    vpxor ymm4, ymm4, ymm11
    vgf2p8mulb ymm11, ymm10, ymm7
    vpxor ymm5, ymm5, ymm11
    vperm2i128 ymm10, ymm6, ymm7, 33
    vpalignr ymm7, ymm7, ymm10, 15
    vperm2i128 ymm10, ymm6, ymm6, 8
    vpalignr ymm6, ymm6, ymm10, 15
    vperm2i128 ymm10, ymm8, ymm9, 33
    vpalignr ymm8, ymm10, ymm8, 1
    vperm2i128 ymm10, ymm9, ymm9, 129
    vpalignr ymm9, ymm10, ymm9, 1
    dec rcx
    jnz gmd2_omega_loop
    vmovd xmm9, esi
    vpbroadcastb ymm9, xmm9
    vpcmpgtb ymm10, ymm9, ymm12
    vpand ymm4, ymm4, ymm10
    vpcmpgtb ymm10, ymm9, ymm13
    vpand ymm5, ymm5, ymm10
    lea rax, [rdx + rdi]
    vmovd xmm9, eax
    vpbroadcastb ymm9, xmm9
    vpcmpgtb ymm10, ymm9, ymm12
    vpand ymm4, ymm4, ymm10
    vpcmpgtb ymm10, ymm9, ymm13
    vpand ymm5, ymm5, ymm10
    lea rax, [rs_gfni_consts]
    vmovdqa ymm10, YMMWORD PTR [rax + 128]
    vperm2i128 ymm6, ymm2, ymm2, 1
    vpshufb ymm6, ymm6, ymm10
    vperm2i128 ymm2, ymm3, ymm3, 1
    vpshufb ymm2, ymm2, ymm10
    vmovdqa ymm3, ymm6
    vperm2i128 ymm6, ymm4, ymm4, 1
    vpshufb ymm6, ymm6, ymm10
    vperm2i128 ymm4, ymm5, ymm5, 1
    vpshufb ymm4, ymm4, ymm10
    vmovdqa ymm5, ymm6
    vpxor ymm0, ymm0, ymm0
    vpxor ymm1, ymm1, ymm1
    vpxor ymm13, ymm13, ymm13
    mov rax, 102040810204080h
    vmovq xmm14, rax
    vpbroadcastq ymm14, xmm14
    xor rsi, rsi
    xor r9, r9
    xor r11, r11
gmd2_chien_chunk_loop:
    lea rax, [rs_gfni_consts]
    add rax, r11
    vmovdqa ymm6, YMMWORD PTR [rax + 192]
    vpxor ymm8, ymm8, ymm8
    vpxor ymm9, ymm9, ymm9
    vmovdqa ymm10, ymm2
    vmovdqa ymm11, ymm4
    mov rcx, 32
gmd2_chien_eval_hi:
    vpbroadcastb ymm7, xmm10
    vgf2p8mulb ymm8, ymm8, ymm6
    vpxor ymm8, ymm8, ymm7
    vpbroadcastb ymm7, xmm11
    vgf2p8mulb ymm9, ymm9, ymm6
    vpxor ymm9, ymm9, ymm7
    vperm2i128 ymm7, ymm10, ymm10, 129
    vpalignr ymm10, ymm7, ymm10, 1
    vperm2i128 ymm7, ymm11, ymm11, 129
    vpalignr ymm11, ymm7, ymm11, 1
    dec rcx
    jnz gmd2_chien_eval_hi
    vmovdqa ymm10, ymm3
    vmovdqa ymm11, ymm5
    mov rcx, 32
gmd2_chien_eval_lo:
    vpbroadcastb ymm7, xmm10
    vgf2p8mulb ymm8, ymm8, ymm6
    vpxor ymm8, ymm8, ymm7
    vpbroadcastb ymm7, xmm11
    vgf2p8mulb ymm9, ymm9, ymm6
    vpxor ymm9, ymm9, ymm7
    vperm2i128 ymm7, ymm10, ymm10, 129
    vpalignr ymm10, ymm7, ymm10, 1
    vperm2i128 ymm7, ymm11, ymm11, 129
    vpalignr ymm11, ymm7, ymm11, 1
    dec rcx
    jnz gmd2_chien_eval_lo
    vgf2p8mulb ymm7, ymm6, ymm6
    vpxor ymm6, ymm6, ymm6
    vmovdqa ymm10, ymm2
    mov rcx, 16
gmd2_chien_den_hi:
    vpbroadcastb ymm11, xmm10
    vgf2p8mulb ymm6, ymm6, ymm7
    vpxor ymm6, ymm6, ymm11
    vperm2i128 ymm11, ymm10, ymm10, 129
    vpalignr ymm10, ymm11, ymm10, 2
    dec rcx
    jnz gmd2_chien_den_hi
    vmovdqa ymm10, ymm3
    mov rcx, 16
gmd2_chien_den_lo:
    vpbroadcastb ymm11, xmm10
    vgf2p8mulb ymm6, ymm6, ymm7
    vpxor ymm6, ymm6, ymm11
    vperm2i128 ymm11, ymm10, ymm10, 129
    vpalignr ymm10, ymm11, ymm10, 2
    dec rcx
    jnz gmd2_chien_den_lo
    mov rax, r8
    sub rax, r11
    cmp rax, 32
    jbe gmd2_rem_ok
    mov rax, 32
gmd2_rem_ok:
    vmovd xmm10, eax
    vpbroadcastb ymm10, xmm10
    vpcmpgtb ymm10, ymm10, ymm12
    vgf2p8affineinvqb ymm7, ymm6, ymm14, 0
    vgf2p8mulb ymm7, ymm9, ymm7
    vpxor ymm11, ymm11, ymm11
    vpcmpeqb ymm8, ymm8, ymm11
    vpand ymm8, ymm8, ymm10
    vpcmpeqb ymm6, ymm6, ymm11
    vpmovmskb eax, ymm8
    vpmovmskb ecx, ymm6
    and ecx, eax
    xor edx, edx
    test ecx, ecx
    setne dl
    or r9, rdx
    mov edx, eax
    shr edx, 1
    and edx, 1431655765
    sub eax, edx
    mov edx, eax
    and eax, 858993459
    shr edx, 2
    and edx, 858993459
    add eax, edx
    mov edx, eax
    shr edx, 4
    add eax, edx
    and eax, 252645135
    mov edx, 16843009
    imul rax, rdx
    shr rax, 24
    movzx eax, al
    add rsi, rax
    vpandn ymm8, ymm6, ymm8
    vpand ymm7, ymm7, ymm8
    vmovq rax, xmm15
    add rax, r11
    mov rcx, r8
    sub rcx, r11
    cmp rcx, 32
    jb gmd2_load_tail
    vmovdqu ymm11, YMMWORD PTR [rax]
    jmp gmd2_load_done
gmd2_load_tail:
    cmp rcx, 16
    jb gmd2_load_lt16
    vmovdqu xmm11, XMMWORD PTR [rax]
    je gmd2_load_done
    vpxor xmm10, xmm10, xmm10
gmd2_load_hi_loop:
    dec rcx
    vpslldq xmm10, xmm10, 1
    movzx edx, BYTE PTR [rax + rcx]
    vmovd xmm6, edx
    vpor xmm10, xmm10, xmm6
    cmp rcx, 16
    ja gmd2_load_hi_loop
    vinserti128 ymm11, ymm11, xmm10, 1
    jmp gmd2_load_done
gmd2_load_lt16:
    vpxor ymm11, ymm11, ymm11
gmd2_load_lo_loop:
    dec rcx
    vpslldq xmm11, xmm11, 1
    movzx edx, BYTE PTR [rax + rcx]
    vmovd xmm6, edx
    vpor xmm11, xmm11, xmm6
    test rcx, rcx
    jnz gmd2_load_lo_loop
gmd2_load_done:
    vpxor ymm11, ymm11, ymm7
    cmp r11, 0
    je gmd2_store_c0
    cmp r11, 32
    je gmd2_store_c1
    vmovdqa ymm13, ymm11
    jmp gmd2_next_chunk
gmd2_store_c0:
    vmovdqa ymm0, ymm11
    jmp gmd2_next_chunk
gmd2_store_c1:
    vmovdqa ymm1, ymm11
gmd2_next_chunk:
    add r11, 32
    cmp r11, r8
    jb gmd2_chien_chunk_loop
    vmovdqa ymm2, ymm13
    lea rax, [rs_gfni_consts]
    vmovdqa ymm6, YMMWORD PTR [rax]
    vmovdqa ymm7, YMMWORD PTR [rax + 32]
    vmovdqa ymm10, YMMWORD PTR [rax + 96]
    vmovdqa ymm13, YMMWORD PTR [rax + 128]
    vpxor ymm4, ymm4, ymm4
    vpxor ymm5, ymm5, ymm5
    cmp r8, 64
    jbe gmd2_resyn_c1
    vperm2i128 ymm8, ymm2, ymm2, 1
    vpshufb ymm8, ymm8, ymm13
    mov rcx, 32
gmd2_resyn_loop2:
    vpbroadcastb ymm9, xmm8
    vgf2p8mulb ymm4, ymm4, ymm6
    vgf2p8mulb ymm5, ymm5, ymm7
    vpxor ymm4, ymm4, ymm9
    vpxor ymm5, ymm5, ymm9
    vperm2i128 ymm9, ymm8, ymm8, 129
    vpalignr ymm8, ymm9, ymm8, 1
    dec rcx
    jnz gmd2_resyn_loop2
gmd2_resyn_c1:
    cmp r8, 32
    jbe gmd2_resyn_c0
    vperm2i128 ymm8, ymm1, ymm1, 1
    vpshufb ymm8, ymm8, ymm13
    mov rcx, 32
gmd2_resyn_loop1:
    vpbroadcastb ymm9, xmm8
    vgf2p8mulb ymm4, ymm4, ymm6
    vgf2p8mulb ymm5, ymm5, ymm7
    vpxor ymm4, ymm4, ymm9
    vpxor ymm5, ymm5, ymm9
    vperm2i128 ymm9, ymm8, ymm8, 129
    vpalignr ymm8, ymm9, ymm8, 1
    dec rcx
    jnz gmd2_resyn_loop1
gmd2_resyn_c0:
    vperm2i128 ymm8, ymm0, ymm0, 1
    vpshufb ymm8, ymm8, ymm13
    mov rcx, 32
gmd2_resyn_loop0:
    vpbroadcastb ymm9, xmm8
    vgf2p8mulb ymm4, ymm4, ymm6
    vgf2p8mulb ymm5, ymm5, ymm7
    vpxor ymm4, ymm4, ymm9
    vpxor ymm5, ymm5, ymm9
    vperm2i128 ymm9, ymm8, ymm8, 129
    vpalignr ymm8, ymm9, ymm8, 1
    dec rcx
    jnz gmd2_resyn_loop0
    vextracti128 xmm8, ymm15, 1
    vpextrq rcx, xmm8, 1
    mov r10, rcx
    and r10, 255
    shr rcx, 8
    and rcx, 255
    lea rax, [rcx + rcx]
    vmovd xmm9, eax
    vpbroadcastb ymm9, xmm9
    vpcmpgtb ymm11, ymm9, ymm12
    vpand ymm4, ymm4, ymm11
    vpcmpgtb ymm11, ymm9, ymm10
    vpand ymm5, ymm5, ymm11
    vpor ymm4, ymm4, ymm5
    xor edx, edx
    vptest ymm4, ymm4
    sete dl
    vmovq r11, xmm8
    mov rcx, r8
    sub rcx, r11
gmd2_shift_msg:
    test rcx, rcx
    jbe gmd2_store_init
    vperm2i128 ymm9, ymm0, ymm1, 33
    vpalignr ymm0, ymm9, ymm0, 1
    vperm2i128 ymm9, ymm1, ymm2, 33
    vpalignr ymm1, ymm9, ymm1, 1
    vperm2i128 ymm9, ymm2, ymm2, 129
    vpalignr ymm2, ymm9, ymm2, 1
    dec rcx
    jmp gmd2_shift_msg
gmd2_store_init:
    vpsrldq xmm10, xmm15, 8
    vmovq r8, xmm10
    xor rcx, rcx
gmd2_store_loop:
    vpextrb ecx, xmm0, 0
    mov BYTE PTR [r8], cl
    inc r8
    vperm2i128 ymm9, ymm0, ymm1, 33
    vpalignr ymm0, ymm9, ymm0, 1
    vperm2i128 ymm9, ymm1, ymm2, 33
    vpalignr ymm1, ymm9, ymm1, 1
    vperm2i128 ymm9, ymm2, ymm2, 129
    vpalignr ymm2, ymm9, ymm2, 1
    dec r11
    jnz gmd2_store_loop
    mov r11, rax
    sub r11, r10
    add r10, rdi
    lea rcx, [rdi + rdi]
    xor eax, eax
    cmp rcx, r11
    setbe al
    xor ecx, ecx
    cmp rsi, r10
    sete cl
    and eax, ecx
    mov ecx, 1
    sub ecx, r9d
    and eax, ecx
    and eax, edx
    vpxor ymm0, ymm0, ymm0
    vpxor ymm1, ymm1, ymm1
    vpxor ymm2, ymm2, ymm2
    vpxor ymm3, ymm3, ymm3
    vpxor ymm4, ymm4, ymm4
    vpxor ymm5, ymm5, ymm5
    vpxor ymm6, ymm6, ymm6
    vpxor ymm7, ymm7, ymm7
    vpxor ymm8, ymm8, ymm8
    vpxor ymm9, ymm9, ymm9
    vpxor ymm10, ymm10, ymm10
    vpxor ymm11, ymm11, ymm11
    vpxor ymm12, ymm12, ymm12
    vpxor ymm13, ymm13, ymm13
    vpxor ymm14, ymm14, ymm14
    vpxor ymm15, ymm15, ymm15
    vmovdqu xmm6, XMMWORD PTR [rsp + 16]
    mov QWORD PTR [rsp + 16], 0
    mov QWORD PTR [rsp + 24], 0
    vmovdqu xmm7, XMMWORD PTR [rsp + 32]
    mov QWORD PTR [rsp + 32], 0
    mov QWORD PTR [rsp + 40], 0
    vmovdqu xmm8, XMMWORD PTR [rsp + 48]
    mov QWORD PTR [rsp + 48], 0
    mov QWORD PTR [rsp + 56], 0
    vmovdqu xmm9, XMMWORD PTR [rsp + 64]
    mov QWORD PTR [rsp + 64], 0
    mov QWORD PTR [rsp + 72], 0
    vmovdqu xmm10, XMMWORD PTR [rsp + 80]
    mov QWORD PTR [rsp + 80], 0
    mov QWORD PTR [rsp + 88], 0
    vmovdqu xmm11, XMMWORD PTR [rsp + 96]
    mov QWORD PTR [rsp + 96], 0
    mov QWORD PTR [rsp + 104], 0
    vmovdqu xmm12, XMMWORD PTR [rsp + 112]
    mov QWORD PTR [rsp + 112], 0
    mov QWORD PTR [rsp + 120], 0
    vmovdqu xmm13, XMMWORD PTR [rsp + 128]
    mov QWORD PTR [rsp + 128], 0
    mov QWORD PTR [rsp + 136], 0
    vmovdqu xmm14, XMMWORD PTR [rsp + 144]
    mov QWORD PTR [rsp + 144], 0
    mov QWORD PTR [rsp + 152], 0
    vmovdqu xmm15, XMMWORD PTR [rsp + 160]
    mov QWORD PTR [rsp + 160], 0
    mov QWORD PTR [rsp + 168], 0
    mov rdi, QWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov rsi, QWORD PTR [rsp + 8]
    mov QWORD PTR [rsp + 8], 0
    add rsp, 184
    xor rcx, rcx
    xor rdx, rdx
    xor r8, r8
    xor r9, r9
    xor r10, r10
    xor r11, r11
    vzeroupper
    ret
ohqc_gmd_rs_trial_ct_gfni_avx2 ENDP

PUBLIC ohqc_rm17_xor_popcnt_avx512
ALIGN 16
ohqc_rm17_xor_popcnt_avx512 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    mov r11, r9
    mov r10, r8
    mov r9, rdx
    mov r8, rcx
    vpxord zmm0, zmm0, zmm0
    vpxord zmm5, zmm5, zmm5
    vpxord zmm21, zmm21, zmm21
    lea rcx, [rm17_consts]
    vbroadcasti32x4 zmm16, XMMWORD PTR [rcx]
    vbroadcasti32x4 zmm17, XMMWORD PTR [rcx + 32]
    vbroadcasti32x4 zmm18, XMMWORD PTR [rcx + 48]
    vbroadcasti32x4 zmm19, XMMWORD PTR [rcx + 64]
    vbroadcasti32x4 zmm20, XMMWORD PTR [rcx + 80]
    test r10, r10
    jz rm17_512_reduce
    test r11, r11
    jz rm17_512_reduce
rm17_512_sym_loop:
    movzx eax, BYTE PTR [r8]
    inc r8
    vpbroadcastb xmm2, eax
    vpandq xmm3, xmm2, xmm16
    vpshufb xmm4, xmm18, xmm3
    vpsrlw xmm3, xmm2, 3
    vpandq xmm3, xmm3, xmm17
    vpshufb xmm3, xmm19, xmm3
    vpxor xmm4, xmm4, xmm3
    vpcmpgtb xmm2, xmm5, xmm2
    vpxor xmm2, xmm2, xmm4
    vinserti32x4 ymm2, ymm2, xmm2, 1
    vshufi64x2 zmm2, zmm2, zmm2, 68
    mov rdx, r11
rm17_512_rep4:
    cmp rdx, 4
    jb rm17_512_rep1
    vpxorq zmm3, zmm2, ZMMWORD PTR [r9]
    add r9, 64
    sub rdx, 4
    vpandq zmm4, zmm3, zmm16
    vpsrlw zmm3, zmm3, 4
    vpandq zmm3, zmm3, zmm16
    vpshufb zmm4, zmm20, zmm4
    vpshufb zmm3, zmm20, zmm3
    vpaddb zmm4, zmm4, zmm3
    vpsadbw zmm4, zmm4, zmm21
    vpaddq zmm0, zmm0, zmm4
    jmp rm17_512_rep4
rm17_512_rep1:
    test rdx, rdx
    jz rm17_512_next_sym
    vmovdqu xmm3, XMMWORD PTR [r9]
    add r9, 16
    dec rdx
    vpxor xmm3, xmm3, xmm2
    vpandq xmm4, xmm3, xmm16
    vpsrlw xmm3, xmm3, 4
    vpandq xmm3, xmm3, xmm16
    vpshufb xmm4, xmm20, xmm4
    vpshufb xmm3, xmm20, xmm3
    vpaddb xmm4, xmm4, xmm3
    vpsadbw xmm4, xmm4, xmm21
    vpaddq zmm0, zmm0, zmm4
    jmp rm17_512_rep1
rm17_512_next_sym:
    dec r10
    jnz rm17_512_sym_loop
rm17_512_reduce:
    vextracti64x4 ymm1, zmm0, 1
    vpaddq ymm0, ymm0, ymm1
    vextracti128 xmm1, ymm0, 1
    vpaddq xmm0, xmm0, xmm1
    vpsrldq xmm1, xmm0, 8
    vpaddq xmm0, xmm0, xmm1
    vmovd eax, xmm0
    vpxord zmm0, zmm0, zmm0
    vpxord zmm1, zmm1, zmm1
    vpxord zmm2, zmm2, zmm2
    vpxord zmm3, zmm3, zmm3
    vpxord zmm4, zmm4, zmm4
    vpxord zmm5, zmm5, zmm5
    vpxord zmm16, zmm16, zmm16
    vpxord zmm17, zmm17, zmm17
    vpxord zmm18, zmm18, zmm18
    vpxord zmm19, zmm19, zmm19
    vpxord zmm20, zmm20, zmm20
    vpxord zmm21, zmm21, zmm21
    xor rcx, rcx
    xor rdx, rdx
    xor r8, r8
    xor r9, r9
    xor r10, r10
    xor r11, r11
    vzeroupper
    ret
ohqc_rm17_xor_popcnt_avx512 ENDP

PUBLIC ohqc_rm17_xor_popcnt_avx2
ALIGN 16
ohqc_rm17_xor_popcnt_avx2 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    mov r11, r9
    mov r10, r8
    mov r9, rdx
    mov r8, rcx
    vpxor ymm0, ymm0, ymm0
    vpxor ymm1, ymm1, ymm1
    lea rcx, [rm17_consts]
    vbroadcasti128 ymm5, XMMWORD PTR [rcx + 80]
    test r10, r10
    jz rm17_256_reduce
    test r11, r11
    jz rm17_256_reduce
rm17_256_sym_loop:
    movzx eax, BYTE PTR [r8]
    inc r8
    vmovd xmm2, eax
    vpbroadcastb xmm2, xmm2
    vpand xmm3, xmm2, XMMWORD PTR [rcx]
    vmovdqa xmm4, XMMWORD PTR [rcx + 48]
    vpshufb xmm4, xmm4, xmm3
    vpsrlw xmm3, xmm2, 3
    vpand xmm3, xmm3, XMMWORD PTR [rcx + 32]
    vmovdqa xmm2, XMMWORD PTR [rcx + 64]
    vpshufb xmm3, xmm2, xmm3
    vpxor xmm4, xmm4, xmm3
    vmovd xmm2, eax
    vpbroadcastb xmm2, xmm2
    vpcmpgtb xmm2, xmm1, xmm2
    vpxor xmm2, xmm2, xmm4
    vinserti128 ymm2, ymm2, xmm2, 1
    mov rdx, r11
rm17_256_rep2:
    cmp rdx, 2
    jb rm17_256_rep1
    vpxor ymm3, ymm2, YMMWORD PTR [r9]
    add r9, 32
    sub rdx, 2
    vpand ymm4, ymm3, YMMWORD PTR [rcx]
    vpsrlw ymm3, ymm3, 4
    vpand ymm3, ymm3, YMMWORD PTR [rcx]
    vpshufb ymm4, ymm5, ymm4
    vpshufb ymm3, ymm5, ymm3
    vpaddb ymm4, ymm4, ymm3
    vpsadbw ymm4, ymm4, ymm1
    vpaddq ymm0, ymm0, ymm4
    jmp rm17_256_rep2
rm17_256_rep1:
    test rdx, rdx
    jz rm17_256_next_sym
    vpxor xmm3, xmm2, XMMWORD PTR [r9]
    add r9, 16
    dec rdx
    vpand xmm4, xmm3, XMMWORD PTR [rcx]
    vpsrlw xmm3, xmm3, 4
    vpand xmm3, xmm3, XMMWORD PTR [rcx]
    vpshufb xmm4, xmm5, xmm4
    vpshufb xmm3, xmm5, xmm3
    vpaddb xmm4, xmm4, xmm3
    vpsadbw xmm4, xmm4, xmm1
    vpaddq ymm0, ymm0, ymm4
    jmp rm17_256_rep1
rm17_256_next_sym:
    dec r10
    jnz rm17_256_sym_loop
rm17_256_reduce:
    vextracti128 xmm1, ymm0, 1
    vpaddq xmm0, xmm0, xmm1
    vpsrldq xmm1, xmm0, 8
    vpaddq xmm0, xmm0, xmm1
    vmovd eax, xmm0
    vpxor ymm0, ymm0, ymm0
    vpxor ymm1, ymm1, ymm1
    vpxor ymm2, ymm2, ymm2
    vpxor ymm3, ymm3, ymm3
    vpxor ymm4, ymm4, ymm4
    vpxor ymm5, ymm5, ymm5
    xor rcx, rcx
    xor rdx, rdx
    xor r8, r8
    xor r9, r9
    xor r10, r10
    xor r11, r11
    vzeroupper
    ret
ohqc_rm17_xor_popcnt_avx2 ENDP

PUBLIC ohqc_rm17_xor_popcnt_ssse3
ALIGN 16
ohqc_rm17_xor_popcnt_ssse3 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    mov r11, r9
    mov r10, r8
    mov r9, rdx
    mov r8, rcx
    pxor xmm0, xmm0
    pxor xmm1, xmm1
    pxor xmm2, xmm2
    pxor xmm3, xmm3
    pxor xmm4, xmm4
    lea rcx, [rm17_consts]
    movdqa xmm5, XMMWORD PTR [rcx + 80]
    test r10, r10
    jz rm17_128_reduce
    test r11, r11
    jz rm17_128_reduce
rm17_128_sym_loop:
    pxor xmm1, xmm1
    movzx eax, BYTE PTR [r8]
    inc r8
    movd xmm2, eax
    pshufb xmm2, xmm1
    movdqa xmm3, xmm2
    pand xmm3, XMMWORD PTR [rcx]
    movdqa xmm4, XMMWORD PTR [rcx + 48]
    pshufb xmm4, xmm3
    movdqa xmm3, xmm2
    psrlw xmm3, 3
    pand xmm3, XMMWORD PTR [rcx + 32]
    pcmpgtb xmm1, xmm2
    movdqa xmm2, XMMWORD PTR [rcx + 64]
    pshufb xmm2, xmm3
    pxor xmm4, xmm2
    pxor xmm4, xmm1
    mov rdx, r11
rm17_128_rep_loop:
    movdqu xmm2, XMMWORD PTR [r9]
    add r9, 16
    pxor xmm2, xmm4
    movdqa xmm3, xmm2
    pand xmm3, XMMWORD PTR [rcx]
    psrlw xmm2, 4
    pand xmm2, XMMWORD PTR [rcx]
    movdqa xmm1, xmm5
    pshufb xmm1, xmm3
    movdqa xmm3, xmm5
    pshufb xmm3, xmm2
    paddb xmm1, xmm3
    pxor xmm2, xmm2
    psadbw xmm1, xmm2
    paddq xmm0, xmm1
    dec rdx
    jnz rm17_128_rep_loop
    dec r10
    jnz rm17_128_sym_loop
rm17_128_reduce:
    movdqa xmm1, xmm0
    psrldq xmm1, 8
    paddq xmm0, xmm1
    movd eax, xmm0
    pxor xmm0, xmm0
    pxor xmm1, xmm1
    pxor xmm2, xmm2
    pxor xmm3, xmm3
    pxor xmm4, xmm4
    pxor xmm5, xmm5
    xor rcx, rcx
    xor rdx, rdx
    xor r8, r8
    xor r9, r9
    xor r10, r10
    xor r11, r11
    ret
ohqc_rm17_xor_popcnt_ssse3 ENDP

PUBLIC ohqc_fht128_decode_avx512
ALIGN 16
ohqc_fht128_decode_avx512 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 24
    mov QWORD PTR [rsp + 0], rdi
    mov QWORD PTR [rsp + 8], rsi
    mov rdi, rcx
    mov rsi, rdx
    mov rdx, r8
    mov rcx, r9
    mov r8, QWORD PTR [rsp + 64]
    mov r9, QWORD PTR [rsp + 72]
    vmovdqa64 zmm16, ZMMWORD PTR [r9]
    vmovdqa64 zmm17, ZMMWORD PTR [r9 + 64]
    vmovdqa64 zmm18, ZMMWORD PTR [r9 + 128]
    vmovdqa64 zmm19, ZMMWORD PTR [r9 + 192]
    vmovdqa64 zmm20, ZMMWORD PTR [r9 + 256]
    vmovdqa64 zmm21, ZMMWORD PTR [r9 + 320]
    vmovdqa64 zmm22, ZMMWORD PTR [r9 + 384]
    vmovdqa64 zmm23, ZMMWORD PTR [r9 + 448]
    vmovdqa64 zmm24, ZMMWORD PTR [r9 + 512]
    mov eax, 2
    vpbroadcastb zmm25, eax
    vpbroadcastb zmm26, r8d
    test rcx, rcx
    jz fht512_done
fht512_sym_loop:
    mov rax, QWORD PTR [rdx]
    mov r11, QWORD PTR [rdx + 8]
    and r11d, 1
    shl r11d, 7
    or r11d, 1
    mov r10d, eax
    and r10d, 6
    or r11d, r10d
    mov r10d, eax
    shr r10d, 1
    and r10d, 8
    or r11d, r10d
    mov r10d, eax
    shr r10d, 4
    and r10d, 16
    or r11d, r10d
    mov r10d, eax
    shr r10d, 11
    and r10d, 32
    or r11d, r10d
    shr rax, 26
    and eax, 64
    or r11d, eax
    mov r10d, DWORD PTR [rdx]
    and r10d, 1
    xor eax, eax
    sub eax, r10d
    and eax, 255
    xor r11d, eax
    vmovd xmm4, r10d
    vpbroadcastw ymm28, xmm4
    vmovd xmm4, r11d
    vpbroadcastd zmm29, xmm4
    vmovdqa64 zmm4, zmm26
    vmovdqa64 zmm5, zmm26
    mov r10, r8
fht512_mdup_loop:
    kmovq k1, QWORD PTR [rdx]
    kmovq k2, QWORD PTR [rdx + 8]
    vpsubb zmm4{k1}, zmm4, zmm25
    vpsubb zmm5{k2}, zmm5, zmm25
    add rdx, 16
    dec r10
    jnz fht512_mdup_loop
    vpmovsxbw zmm0, ymm4
    vextracti64x4 ymm1, zmm4, 1
    vpmovsxbw zmm1, ymm1
    vpmovsxbw zmm2, ymm5
    vextracti64x4 ymm3, zmm5, 1
    vpmovsxbw zmm3, ymm3
    vpshufb zmm4, zmm0, zmm16
    vpshufb zmm5, zmm0, zmm17
    vpmullw zmm5, zmm5, zmm18
    vpaddw zmm0, zmm4, zmm5
    vpshufb zmm4, zmm0, zmm19
    vpshufb zmm5, zmm0, zmm20
    vpmullw zmm5, zmm5, zmm21
    vpaddw zmm0, zmm4, zmm5
    vpshufd zmm4, zmm0, 68
    vpshufd zmm5, zmm0, 238
    vpmullw zmm5, zmm5, zmm22
    vpaddw zmm0, zmm4, zmm5
    vshufi64x2 zmm4, zmm0, zmm0, 160
    vshufi64x2 zmm5, zmm0, zmm0, 245
    vpmullw zmm5, zmm5, zmm23
    vpaddw zmm0, zmm4, zmm5
    vshufi64x2 zmm4, zmm0, zmm0, 68
    vshufi64x2 zmm5, zmm0, zmm0, 238
    vpmullw zmm5, zmm5, zmm24
    vpaddw zmm0, zmm4, zmm5
    vpshufb zmm4, zmm1, zmm16
    vpshufb zmm5, zmm1, zmm17
    vpmullw zmm5, zmm5, zmm18
    vpaddw zmm1, zmm4, zmm5
    vpshufb zmm4, zmm1, zmm19
    vpshufb zmm5, zmm1, zmm20
    vpmullw zmm5, zmm5, zmm21
    vpaddw zmm1, zmm4, zmm5
    vpshufd zmm4, zmm1, 68
    vpshufd zmm5, zmm1, 238
    vpmullw zmm5, zmm5, zmm22
    vpaddw zmm1, zmm4, zmm5
    vshufi64x2 zmm4, zmm1, zmm1, 160
    vshufi64x2 zmm5, zmm1, zmm1, 245
    vpmullw zmm5, zmm5, zmm23
    vpaddw zmm1, zmm4, zmm5
    vshufi64x2 zmm4, zmm1, zmm1, 68
    vshufi64x2 zmm5, zmm1, zmm1, 238
    vpmullw zmm5, zmm5, zmm24
    vpaddw zmm1, zmm4, zmm5
    vpshufb zmm4, zmm2, zmm16
    vpshufb zmm5, zmm2, zmm17
    vpmullw zmm5, zmm5, zmm18
    vpaddw zmm2, zmm4, zmm5
    vpshufb zmm4, zmm2, zmm19
    vpshufb zmm5, zmm2, zmm20
    vpmullw zmm5, zmm5, zmm21
    vpaddw zmm2, zmm4, zmm5
    vpshufd zmm4, zmm2, 68
    vpshufd zmm5, zmm2, 238
    vpmullw zmm5, zmm5, zmm22
    vpaddw zmm2, zmm4, zmm5
    vshufi64x2 zmm4, zmm2, zmm2, 160
    vshufi64x2 zmm5, zmm2, zmm2, 245
    vpmullw zmm5, zmm5, zmm23
    vpaddw zmm2, zmm4, zmm5
    vshufi64x2 zmm4, zmm2, zmm2, 68
    vshufi64x2 zmm5, zmm2, zmm2, 238
    vpmullw zmm5, zmm5, zmm24
    vpaddw zmm2, zmm4, zmm5
    vpshufb zmm4, zmm3, zmm16
    vpshufb zmm5, zmm3, zmm17
    vpmullw zmm5, zmm5, zmm18
    vpaddw zmm3, zmm4, zmm5
    vpshufb zmm4, zmm3, zmm19
    vpshufb zmm5, zmm3, zmm20
    vpmullw zmm5, zmm5, zmm21
    vpaddw zmm3, zmm4, zmm5
    vpshufd zmm4, zmm3, 68
    vpshufd zmm5, zmm3, 238
    vpmullw zmm5, zmm5, zmm22
    vpaddw zmm3, zmm4, zmm5
    vshufi64x2 zmm4, zmm3, zmm3, 160
    vshufi64x2 zmm5, zmm3, zmm3, 245
    vpmullw zmm5, zmm5, zmm23
    vpaddw zmm3, zmm4, zmm5
    vshufi64x2 zmm4, zmm3, zmm3, 68
    vshufi64x2 zmm5, zmm3, zmm3, 238
    vpmullw zmm5, zmm5, zmm24
    vpaddw zmm3, zmm4, zmm5
    vpaddw zmm4, zmm0, zmm1
    vpsubw zmm1, zmm0, zmm1
    vmovdqa64 zmm0, zmm4
    vpaddw zmm4, zmm2, zmm3
    vpsubw zmm3, zmm2, zmm3
    vmovdqa64 zmm2, zmm4
    vpaddw zmm4, zmm0, zmm2
    vpsubw zmm2, zmm0, zmm2
    vmovdqa64 zmm0, zmm4
    vpaddw zmm4, zmm1, zmm3
    vpsubw zmm3, zmm1, zmm3
    vmovdqa64 zmm1, zmm4
    vpxord zmm27, zmm27, zmm27
    vpxord zmm30, zmm30, zmm30
    vmovdqa ymm4, ymm0
    vpabsw ymm5, ymm4
    vpsubw ymm4, ymm4, ymm28
    vpsrlw ymm4, ymm4, 15
    vpmovzxwd zmm5, ymm5
    vpslld zmm5, zmm5, 8
    vpmovzxwd zmm4, ymm4
    vpternlogd zmm5, zmm4, ZMMWORD PTR [r9 + 576], 254
    vpxord zmm27, zmm5, zmm29
    vextracti64x4 ymm4, zmm0, 1
    vpabsw ymm5, ymm4
    vpsubw ymm4, ymm4, ymm28
    vpsrlw ymm4, ymm4, 15
    vpmovzxwd zmm5, ymm5
    vpslld zmm5, zmm5, 8
    vpmovzxwd zmm4, ymm4
    vpternlogd zmm5, zmm4, ZMMWORD PTR [r9 + 640], 254
    vpxord zmm5, zmm5, zmm29
    vpminud zmm4, zmm27, zmm5
    vpmaxud zmm27, zmm27, zmm5
    vpmaxud zmm30, zmm30, zmm4
    vmovdqa ymm4, ymm1
    vpabsw ymm5, ymm4
    vpsubw ymm4, ymm4, ymm28
    vpsrlw ymm4, ymm4, 15
    vpmovzxwd zmm5, ymm5
    vpslld zmm5, zmm5, 8
    vpmovzxwd zmm4, ymm4
    vpternlogd zmm5, zmm4, ZMMWORD PTR [r9 + 704], 254
    vpxord zmm5, zmm5, zmm29
    vpminud zmm4, zmm27, zmm5
    vpmaxud zmm27, zmm27, zmm5
    vpmaxud zmm30, zmm30, zmm4
    vextracti64x4 ymm4, zmm1, 1
    vpabsw ymm5, ymm4
    vpsubw ymm4, ymm4, ymm28
    vpsrlw ymm4, ymm4, 15
    vpmovzxwd zmm5, ymm5
    vpslld zmm5, zmm5, 8
    vpmovzxwd zmm4, ymm4
    vpternlogd zmm5, zmm4, ZMMWORD PTR [r9 + 768], 254
    vpxord zmm5, zmm5, zmm29
    vpminud zmm4, zmm27, zmm5
    vpmaxud zmm27, zmm27, zmm5
    vpmaxud zmm30, zmm30, zmm4
    vmovdqa ymm4, ymm2
    vpabsw ymm5, ymm4
    vpsubw ymm4, ymm4, ymm28
    vpsrlw ymm4, ymm4, 15
    vpmovzxwd zmm5, ymm5
    vpslld zmm5, zmm5, 8
    vpmovzxwd zmm4, ymm4
    vpternlogd zmm5, zmm4, ZMMWORD PTR [r9 + 832], 254
    vpxord zmm5, zmm5, zmm29
    vpminud zmm4, zmm27, zmm5
    vpmaxud zmm27, zmm27, zmm5
    vpmaxud zmm30, zmm30, zmm4
    vextracti64x4 ymm4, zmm2, 1
    vpabsw ymm5, ymm4
    vpsubw ymm4, ymm4, ymm28
    vpsrlw ymm4, ymm4, 15
    vpmovzxwd zmm5, ymm5
    vpslld zmm5, zmm5, 8
    vpmovzxwd zmm4, ymm4
    vpternlogd zmm5, zmm4, ZMMWORD PTR [r9 + 896], 254
    vpxord zmm5, zmm5, zmm29
    vpminud zmm4, zmm27, zmm5
    vpmaxud zmm27, zmm27, zmm5
    vpmaxud zmm30, zmm30, zmm4
    vmovdqa ymm4, ymm3
    vpabsw ymm5, ymm4
    vpsubw ymm4, ymm4, ymm28
    vpsrlw ymm4, ymm4, 15
    vpmovzxwd zmm5, ymm5
    vpslld zmm5, zmm5, 8
    vpmovzxwd zmm4, ymm4
    vpternlogd zmm5, zmm4, ZMMWORD PTR [r9 + 960], 254
    vpxord zmm5, zmm5, zmm29
    vpminud zmm4, zmm27, zmm5
    vpmaxud zmm27, zmm27, zmm5
    vpmaxud zmm30, zmm30, zmm4
    vextracti64x4 ymm4, zmm3, 1
    vpabsw ymm5, ymm4
    vpsubw ymm4, ymm4, ymm28
    vpsrlw ymm4, ymm4, 15
    vpmovzxwd zmm5, ymm5
    vpslld zmm5, zmm5, 8
    vpmovzxwd zmm4, ymm4
    vpternlogd zmm5, zmm4, ZMMWORD PTR [r9 + 1024], 254
    vpxord zmm5, zmm5, zmm29
    vpminud zmm4, zmm27, zmm5
    vpmaxud zmm27, zmm27, zmm5
    vpmaxud zmm30, zmm30, zmm4
    vextracti64x4 ymm0, zmm27, 1
    vextracti64x4 ymm1, zmm30, 1
    vpminud ymm2, ymm27, ymm0
    vpmaxud ymm27, ymm27, ymm0
    vpmaxud ymm30, ymm30, ymm1
    vpmaxud ymm30, ymm30, ymm2
    vextracti32x4 xmm0, ymm27, 1
    vextracti32x4 xmm1, ymm30, 1
    vpminud xmm2, xmm27, xmm0
    vpmaxud xmm4, xmm27, xmm0
    vpmaxud xmm30, xmm30, xmm1
    vpmaxud xmm5, xmm30, xmm2
    vpshufd xmm0, xmm4, 78
    vpshufd xmm1, xmm5, 78
    vpminud xmm2, xmm4, xmm0
    vpmaxud xmm4, xmm4, xmm0
    vpmaxud xmm5, xmm5, xmm1
    vpmaxud xmm5, xmm5, xmm2
    vpshufd xmm0, xmm4, 177
    vpshufd xmm1, xmm5, 177
    vpminud xmm2, xmm4, xmm0
    vpmaxud xmm4, xmm4, xmm0
    vpmaxud xmm5, xmm5, xmm1
    vpmaxud xmm5, xmm5, xmm2
    test rsi, rsi
    jz fht512_skip_margin
    vpsrld xmm0, xmm4, 8
    vpsrld xmm1, xmm5, 8
    vpsubd xmm0, xmm0, xmm1
    vmovd r10d, xmm0
    mov WORD PTR [rsi], r10w
    add rsi, 2
fht512_skip_margin:
    vmovd eax, xmm4
    xor eax, r11d
    mov r10d, eax
    not eax
    shr eax, 1
    and eax, 127
    and r10d, 1
    shl r10d, 7
    or eax, r10d
    mov BYTE PTR [rdi], al
    inc rdi
    dec rcx
    jnz fht512_sym_loop
fht512_done:
    kxorw k1, k1, k1
    kxorw k2, k2, k2
    vpxord zmm0, zmm0, zmm0
    vpxord zmm1, zmm1, zmm1
    vpxord zmm2, zmm2, zmm2
    vpxord zmm3, zmm3, zmm3
    vpxord zmm4, zmm4, zmm4
    vpxord zmm5, zmm5, zmm5
    vpxord zmm16, zmm16, zmm16
    vpxord zmm17, zmm17, zmm17
    vpxord zmm18, zmm18, zmm18
    vpxord zmm19, zmm19, zmm19
    vpxord zmm20, zmm20, zmm20
    vpxord zmm21, zmm21, zmm21
    vpxord zmm22, zmm22, zmm22
    vpxord zmm23, zmm23, zmm23
    vpxord zmm24, zmm24, zmm24
    vpxord zmm25, zmm25, zmm25
    vpxord zmm26, zmm26, zmm26
    vpxord zmm27, zmm27, zmm27
    vpxord zmm28, zmm28, zmm28
    vpxord zmm29, zmm29, zmm29
    vpxord zmm30, zmm30, zmm30
    mov rdi, QWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov rsi, QWORD PTR [rsp + 8]
    mov QWORD PTR [rsp + 8], 0
    add rsp, 24
    xor r10, r10
    xor r11, r11
    xor r8, r8
    xor r9, r9
    xor rax, rax
    xor rcx, rcx
    xor rdx, rdx
    vzeroupper
    ret
ohqc_fht128_decode_avx512 ENDP

PUBLIC ohqc_fht128_decode_avx2
ALIGN 16
ohqc_fht128_decode_avx2 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 168
    mov QWORD PTR [rsp + 0], rdi
    mov QWORD PTR [rsp + 8], rsi
    vmovdqu XMMWORD PTR [rsp + 16], xmm6
    vmovdqu XMMWORD PTR [rsp + 32], xmm7
    vmovdqu XMMWORD PTR [rsp + 48], xmm8
    vmovdqu XMMWORD PTR [rsp + 64], xmm9
    vmovdqu XMMWORD PTR [rsp + 80], xmm10
    vmovdqu XMMWORD PTR [rsp + 96], xmm11
    vmovdqu XMMWORD PTR [rsp + 112], xmm12
    vmovdqu XMMWORD PTR [rsp + 128], xmm13
    vmovdqu XMMWORD PTR [rsp + 144], xmm14
    mov rdi, rcx
    mov rsi, rdx
    mov rdx, r8
    mov rcx, r9
    mov r8, QWORD PTR [rsp + 208]
    mov r9, QWORD PTR [rsp + 216]
    vmovd xmm13, r8d
    vpbroadcastb ymm13, xmm13
    test rcx, rcx
    jz fht2_done
fht2_sym_loop:
    mov rax, QWORD PTR [rdx]
    mov r11, QWORD PTR [rdx + 8]
    and r11d, 1
    shl r11d, 7
    or r11d, 1
    mov r10d, eax
    and r10d, 6
    or r11d, r10d
    mov r10d, eax
    shr r10d, 1
    and r10d, 8
    or r11d, r10d
    mov r10d, eax
    shr r10d, 4
    and r10d, 16
    or r11d, r10d
    mov r10d, eax
    shr r10d, 11
    and r10d, 32
    or r11d, r10d
    shr rax, 26
    and eax, 64
    or r11d, eax
    mov r10d, DWORD PTR [rdx]
    and r10d, 1
    xor eax, eax
    sub eax, r10d
    and eax, 255
    xor r11d, eax
    shl r10d, 16
    or r11d, r10d
    vmovdqa ymm10, YMMWORD PTR [r9 + 1088]
    vmovdqa ymm11, YMMWORD PTR [r9 + 1120]
    vmovdqa ymm12, YMMWORD PTR [r9 + 1152]
    vpxor ymm0, ymm0, ymm0
    vpxor ymm1, ymm1, ymm1
    vpxor ymm2, ymm2, ymm2
    vpxor ymm3, ymm3, ymm3
    mov r10, r8
fht2_mdup_loop:
    vbroadcasti128 ymm8, XMMWORD PTR [rdx]
    vpshufd ymm14, ymm8, 68
    vpshufb ymm4, ymm14, ymm10
    vpand ymm4, ymm4, ymm12
    vpcmpeqb ymm4, ymm4, ymm12
    vpaddb ymm0, ymm0, ymm4
    vpshufb ymm5, ymm14, ymm11
    vpand ymm5, ymm5, ymm12
    vpcmpeqb ymm5, ymm5, ymm12
    vpaddb ymm1, ymm1, ymm5
    vpshufd ymm14, ymm8, 238
    vpshufb ymm6, ymm14, ymm10
    vpand ymm6, ymm6, ymm12
    vpcmpeqb ymm6, ymm6, ymm12
    vpaddb ymm2, ymm2, ymm6
    vpshufb ymm7, ymm14, ymm11
    vpand ymm7, ymm7, ymm12
    vpcmpeqb ymm7, ymm7, ymm12
    vpaddb ymm3, ymm3, ymm7
    add rdx, 16
    dec r10
    jnz fht2_mdup_loop
    vpaddb ymm0, ymm0, ymm0
    vpaddb ymm0, ymm0, ymm13
    vpaddb ymm1, ymm1, ymm1
    vpaddb ymm1, ymm1, ymm13
    vpaddb ymm2, ymm2, ymm2
    vpaddb ymm2, ymm2, ymm13
    vpaddb ymm3, ymm3, ymm3
    vpaddb ymm3, ymm3, ymm13
    vextracti128 xmm8, ymm3, 1
    vpmovsxbw ymm7, xmm8
    vpmovsxbw ymm6, xmm3
    vextracti128 xmm8, ymm2, 1
    vpmovsxbw ymm5, xmm8
    vpmovsxbw ymm4, xmm2
    vextracti128 xmm8, ymm1, 1
    vpmovsxbw ymm3, xmm8
    vpmovsxbw ymm2, xmm1
    vextracti128 xmm8, ymm0, 1
    vpmovsxbw ymm1, xmm8
    vpmovsxbw ymm0, xmm0
    vpshufb ymm8, ymm0, YMMWORD PTR [r9]
    vpshufb ymm9, ymm0, YMMWORD PTR [r9 + 64]
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 128]
    vpaddw ymm0, ymm8, ymm9
    vpshufb ymm8, ymm0, YMMWORD PTR [r9 + 192]
    vpshufb ymm9, ymm0, YMMWORD PTR [r9 + 256]
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 320]
    vpaddw ymm0, ymm8, ymm9
    vpshufd ymm8, ymm0, 68
    vpshufd ymm9, ymm0, 238
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 384]
    vpaddw ymm0, ymm8, ymm9
    vperm2i128 ymm8, ymm0, ymm0, 0
    vperm2i128 ymm9, ymm0, ymm0, 17
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 448]
    vpaddw ymm0, ymm8, ymm9
    vpshufb ymm8, ymm1, YMMWORD PTR [r9]
    vpshufb ymm9, ymm1, YMMWORD PTR [r9 + 64]
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 128]
    vpaddw ymm1, ymm8, ymm9
    vpshufb ymm8, ymm1, YMMWORD PTR [r9 + 192]
    vpshufb ymm9, ymm1, YMMWORD PTR [r9 + 256]
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 320]
    vpaddw ymm1, ymm8, ymm9
    vpshufd ymm8, ymm1, 68
    vpshufd ymm9, ymm1, 238
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 384]
    vpaddw ymm1, ymm8, ymm9
    vperm2i128 ymm8, ymm1, ymm1, 0
    vperm2i128 ymm9, ymm1, ymm1, 17
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 448]
    vpaddw ymm1, ymm8, ymm9
    vpshufb ymm8, ymm2, YMMWORD PTR [r9]
    vpshufb ymm9, ymm2, YMMWORD PTR [r9 + 64]
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 128]
    vpaddw ymm2, ymm8, ymm9
    vpshufb ymm8, ymm2, YMMWORD PTR [r9 + 192]
    vpshufb ymm9, ymm2, YMMWORD PTR [r9 + 256]
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 320]
    vpaddw ymm2, ymm8, ymm9
    vpshufd ymm8, ymm2, 68
    vpshufd ymm9, ymm2, 238
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 384]
    vpaddw ymm2, ymm8, ymm9
    vperm2i128 ymm8, ymm2, ymm2, 0
    vperm2i128 ymm9, ymm2, ymm2, 17
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 448]
    vpaddw ymm2, ymm8, ymm9
    vpshufb ymm8, ymm3, YMMWORD PTR [r9]
    vpshufb ymm9, ymm3, YMMWORD PTR [r9 + 64]
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 128]
    vpaddw ymm3, ymm8, ymm9
    vpshufb ymm8, ymm3, YMMWORD PTR [r9 + 192]
    vpshufb ymm9, ymm3, YMMWORD PTR [r9 + 256]
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 320]
    vpaddw ymm3, ymm8, ymm9
    vpshufd ymm8, ymm3, 68
    vpshufd ymm9, ymm3, 238
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 384]
    vpaddw ymm3, ymm8, ymm9
    vperm2i128 ymm8, ymm3, ymm3, 0
    vperm2i128 ymm9, ymm3, ymm3, 17
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 448]
    vpaddw ymm3, ymm8, ymm9
    vpshufb ymm8, ymm4, YMMWORD PTR [r9]
    vpshufb ymm9, ymm4, YMMWORD PTR [r9 + 64]
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 128]
    vpaddw ymm4, ymm8, ymm9
    vpshufb ymm8, ymm4, YMMWORD PTR [r9 + 192]
    vpshufb ymm9, ymm4, YMMWORD PTR [r9 + 256]
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 320]
    vpaddw ymm4, ymm8, ymm9
    vpshufd ymm8, ymm4, 68
    vpshufd ymm9, ymm4, 238
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 384]
    vpaddw ymm4, ymm8, ymm9
    vperm2i128 ymm8, ymm4, ymm4, 0
    vperm2i128 ymm9, ymm4, ymm4, 17
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 448]
    vpaddw ymm4, ymm8, ymm9
    vpshufb ymm8, ymm5, YMMWORD PTR [r9]
    vpshufb ymm9, ymm5, YMMWORD PTR [r9 + 64]
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 128]
    vpaddw ymm5, ymm8, ymm9
    vpshufb ymm8, ymm5, YMMWORD PTR [r9 + 192]
    vpshufb ymm9, ymm5, YMMWORD PTR [r9 + 256]
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 320]
    vpaddw ymm5, ymm8, ymm9
    vpshufd ymm8, ymm5, 68
    vpshufd ymm9, ymm5, 238
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 384]
    vpaddw ymm5, ymm8, ymm9
    vperm2i128 ymm8, ymm5, ymm5, 0
    vperm2i128 ymm9, ymm5, ymm5, 17
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 448]
    vpaddw ymm5, ymm8, ymm9
    vpshufb ymm8, ymm6, YMMWORD PTR [r9]
    vpshufb ymm9, ymm6, YMMWORD PTR [r9 + 64]
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 128]
    vpaddw ymm6, ymm8, ymm9
    vpshufb ymm8, ymm6, YMMWORD PTR [r9 + 192]
    vpshufb ymm9, ymm6, YMMWORD PTR [r9 + 256]
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 320]
    vpaddw ymm6, ymm8, ymm9
    vpshufd ymm8, ymm6, 68
    vpshufd ymm9, ymm6, 238
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 384]
    vpaddw ymm6, ymm8, ymm9
    vperm2i128 ymm8, ymm6, ymm6, 0
    vperm2i128 ymm9, ymm6, ymm6, 17
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 448]
    vpaddw ymm6, ymm8, ymm9
    vpshufb ymm8, ymm7, YMMWORD PTR [r9]
    vpshufb ymm9, ymm7, YMMWORD PTR [r9 + 64]
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 128]
    vpaddw ymm7, ymm8, ymm9
    vpshufb ymm8, ymm7, YMMWORD PTR [r9 + 192]
    vpshufb ymm9, ymm7, YMMWORD PTR [r9 + 256]
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 320]
    vpaddw ymm7, ymm8, ymm9
    vpshufd ymm8, ymm7, 68
    vpshufd ymm9, ymm7, 238
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 384]
    vpaddw ymm7, ymm8, ymm9
    vperm2i128 ymm8, ymm7, ymm7, 0
    vperm2i128 ymm9, ymm7, ymm7, 17
    vpmullw ymm9, ymm9, YMMWORD PTR [r9 + 448]
    vpaddw ymm7, ymm8, ymm9
    vpaddw ymm8, ymm0, ymm1
    vpsubw ymm1, ymm0, ymm1
    vmovdqa ymm0, ymm8
    vpaddw ymm8, ymm2, ymm3
    vpsubw ymm3, ymm2, ymm3
    vmovdqa ymm2, ymm8
    vpaddw ymm8, ymm4, ymm5
    vpsubw ymm5, ymm4, ymm5
    vmovdqa ymm4, ymm8
    vpaddw ymm8, ymm6, ymm7
    vpsubw ymm7, ymm6, ymm7
    vmovdqa ymm6, ymm8
    vpaddw ymm8, ymm0, ymm2
    vpsubw ymm2, ymm0, ymm2
    vmovdqa ymm0, ymm8
    vpaddw ymm8, ymm1, ymm3
    vpsubw ymm3, ymm1, ymm3
    vmovdqa ymm1, ymm8
    vpaddw ymm8, ymm4, ymm6
    vpsubw ymm6, ymm4, ymm6
    vmovdqa ymm4, ymm8
    vpaddw ymm8, ymm5, ymm7
    vpsubw ymm7, ymm5, ymm7
    vmovdqa ymm5, ymm8
    vpaddw ymm8, ymm0, ymm4
    vpsubw ymm4, ymm0, ymm4
    vmovdqa ymm0, ymm8
    vpaddw ymm8, ymm1, ymm5
    vpsubw ymm5, ymm1, ymm5
    vmovdqa ymm1, ymm8
    vpaddw ymm8, ymm2, ymm6
    vpsubw ymm6, ymm2, ymm6
    vmovdqa ymm2, ymm8
    vpaddw ymm8, ymm3, ymm7
    vpsubw ymm7, ymm3, ymm7
    vmovdqa ymm3, ymm8
    vpxor ymm14, ymm14, ymm14
    mov r10d, r11d
    shr r10d, 16
    and r11d, 255
    vmovd xmm11, r10d
    vpbroadcastw xmm11, xmm11
    vmovd xmm12, r11d
    vpbroadcastd ymm12, xmm12
    vmovdqa xmm8, xmm0
    vpabsw xmm10, xmm8
    vpsubw xmm8, xmm8, xmm11
    vpsrlw xmm8, xmm8, 15
    vpmovzxwd ymm10, xmm10
    vpslld ymm10, ymm10, 8
    vpmovzxwd ymm8, xmm8
    vpor ymm10, ymm10, ymm8
    vpor ymm10, ymm10, YMMWORD PTR [r9 + 576]
    vpxor ymm9, ymm10, ymm12
    vextracti128 xmm8, ymm0, 1
    vpabsw xmm10, xmm8
    vpsubw xmm8, xmm8, xmm11
    vpsrlw xmm8, xmm8, 15
    vpmovzxwd ymm10, xmm10
    vpslld ymm10, ymm10, 8
    vpmovzxwd ymm8, xmm8
    vpor ymm10, ymm10, ymm8
    vpor ymm10, ymm10, YMMWORD PTR [r9 + 608]
    vpxor ymm10, ymm10, ymm12
    vpminud ymm8, ymm9, ymm10
    vpmaxud ymm9, ymm9, ymm10
    vpmaxud ymm14, ymm14, ymm8
    vmovdqa xmm8, xmm1
    vpabsw xmm10, xmm8
    vpsubw xmm8, xmm8, xmm11
    vpsrlw xmm8, xmm8, 15
    vpmovzxwd ymm10, xmm10
    vpslld ymm10, ymm10, 8
    vpmovzxwd ymm8, xmm8
    vpor ymm10, ymm10, ymm8
    vpor ymm10, ymm10, YMMWORD PTR [r9 + 640]
    vpxor ymm10, ymm10, ymm12
    vpminud ymm8, ymm9, ymm10
    vpmaxud ymm9, ymm9, ymm10
    vpmaxud ymm14, ymm14, ymm8
    vextracti128 xmm8, ymm1, 1
    vpabsw xmm10, xmm8
    vpsubw xmm8, xmm8, xmm11
    vpsrlw xmm8, xmm8, 15
    vpmovzxwd ymm10, xmm10
    vpslld ymm10, ymm10, 8
    vpmovzxwd ymm8, xmm8
    vpor ymm10, ymm10, ymm8
    vpor ymm10, ymm10, YMMWORD PTR [r9 + 672]
    vpxor ymm10, ymm10, ymm12
    vpminud ymm8, ymm9, ymm10
    vpmaxud ymm9, ymm9, ymm10
    vpmaxud ymm14, ymm14, ymm8
    vmovdqa xmm8, xmm2
    vpabsw xmm10, xmm8
    vpsubw xmm8, xmm8, xmm11
    vpsrlw xmm8, xmm8, 15
    vpmovzxwd ymm10, xmm10
    vpslld ymm10, ymm10, 8
    vpmovzxwd ymm8, xmm8
    vpor ymm10, ymm10, ymm8
    vpor ymm10, ymm10, YMMWORD PTR [r9 + 704]
    vpxor ymm10, ymm10, ymm12
    vpminud ymm8, ymm9, ymm10
    vpmaxud ymm9, ymm9, ymm10
    vpmaxud ymm14, ymm14, ymm8
    vextracti128 xmm8, ymm2, 1
    vpabsw xmm10, xmm8
    vpsubw xmm8, xmm8, xmm11
    vpsrlw xmm8, xmm8, 15
    vpmovzxwd ymm10, xmm10
    vpslld ymm10, ymm10, 8
    vpmovzxwd ymm8, xmm8
    vpor ymm10, ymm10, ymm8
    vpor ymm10, ymm10, YMMWORD PTR [r9 + 736]
    vpxor ymm10, ymm10, ymm12
    vpminud ymm8, ymm9, ymm10
    vpmaxud ymm9, ymm9, ymm10
    vpmaxud ymm14, ymm14, ymm8
    vmovdqa xmm8, xmm3
    vpabsw xmm10, xmm8
    vpsubw xmm8, xmm8, xmm11
    vpsrlw xmm8, xmm8, 15
    vpmovzxwd ymm10, xmm10
    vpslld ymm10, ymm10, 8
    vpmovzxwd ymm8, xmm8
    vpor ymm10, ymm10, ymm8
    vpor ymm10, ymm10, YMMWORD PTR [r9 + 768]
    vpxor ymm10, ymm10, ymm12
    vpminud ymm8, ymm9, ymm10
    vpmaxud ymm9, ymm9, ymm10
    vpmaxud ymm14, ymm14, ymm8
    vextracti128 xmm8, ymm3, 1
    vpabsw xmm10, xmm8
    vpsubw xmm8, xmm8, xmm11
    vpsrlw xmm8, xmm8, 15
    vpmovzxwd ymm10, xmm10
    vpslld ymm10, ymm10, 8
    vpmovzxwd ymm8, xmm8
    vpor ymm10, ymm10, ymm8
    vpor ymm10, ymm10, YMMWORD PTR [r9 + 800]
    vpxor ymm10, ymm10, ymm12
    vpminud ymm8, ymm9, ymm10
    vpmaxud ymm9, ymm9, ymm10
    vpmaxud ymm14, ymm14, ymm8
    vmovdqa xmm8, xmm4
    vpabsw xmm10, xmm8
    vpsubw xmm8, xmm8, xmm11
    vpsrlw xmm8, xmm8, 15
    vpmovzxwd ymm10, xmm10
    vpslld ymm10, ymm10, 8
    vpmovzxwd ymm8, xmm8
    vpor ymm10, ymm10, ymm8
    vpor ymm10, ymm10, YMMWORD PTR [r9 + 832]
    vpxor ymm10, ymm10, ymm12
    vpminud ymm8, ymm9, ymm10
    vpmaxud ymm9, ymm9, ymm10
    vpmaxud ymm14, ymm14, ymm8
    vextracti128 xmm8, ymm4, 1
    vpabsw xmm10, xmm8
    vpsubw xmm8, xmm8, xmm11
    vpsrlw xmm8, xmm8, 15
    vpmovzxwd ymm10, xmm10
    vpslld ymm10, ymm10, 8
    vpmovzxwd ymm8, xmm8
    vpor ymm10, ymm10, ymm8
    vpor ymm10, ymm10, YMMWORD PTR [r9 + 864]
    vpxor ymm10, ymm10, ymm12
    vpminud ymm8, ymm9, ymm10
    vpmaxud ymm9, ymm9, ymm10
    vpmaxud ymm14, ymm14, ymm8
    vmovdqa xmm8, xmm5
    vpabsw xmm10, xmm8
    vpsubw xmm8, xmm8, xmm11
    vpsrlw xmm8, xmm8, 15
    vpmovzxwd ymm10, xmm10
    vpslld ymm10, ymm10, 8
    vpmovzxwd ymm8, xmm8
    vpor ymm10, ymm10, ymm8
    vpor ymm10, ymm10, YMMWORD PTR [r9 + 896]
    vpxor ymm10, ymm10, ymm12
    vpminud ymm8, ymm9, ymm10
    vpmaxud ymm9, ymm9, ymm10
    vpmaxud ymm14, ymm14, ymm8
    vextracti128 xmm8, ymm5, 1
    vpabsw xmm10, xmm8
    vpsubw xmm8, xmm8, xmm11
    vpsrlw xmm8, xmm8, 15
    vpmovzxwd ymm10, xmm10
    vpslld ymm10, ymm10, 8
    vpmovzxwd ymm8, xmm8
    vpor ymm10, ymm10, ymm8
    vpor ymm10, ymm10, YMMWORD PTR [r9 + 928]
    vpxor ymm10, ymm10, ymm12
    vpminud ymm8, ymm9, ymm10
    vpmaxud ymm9, ymm9, ymm10
    vpmaxud ymm14, ymm14, ymm8
    vmovdqa xmm8, xmm6
    vpabsw xmm10, xmm8
    vpsubw xmm8, xmm8, xmm11
    vpsrlw xmm8, xmm8, 15
    vpmovzxwd ymm10, xmm10
    vpslld ymm10, ymm10, 8
    vpmovzxwd ymm8, xmm8
    vpor ymm10, ymm10, ymm8
    vpor ymm10, ymm10, YMMWORD PTR [r9 + 960]
    vpxor ymm10, ymm10, ymm12
    vpminud ymm8, ymm9, ymm10
    vpmaxud ymm9, ymm9, ymm10
    vpmaxud ymm14, ymm14, ymm8
    vextracti128 xmm8, ymm6, 1
    vpabsw xmm10, xmm8
    vpsubw xmm8, xmm8, xmm11
    vpsrlw xmm8, xmm8, 15
    vpmovzxwd ymm10, xmm10
    vpslld ymm10, ymm10, 8
    vpmovzxwd ymm8, xmm8
    vpor ymm10, ymm10, ymm8
    vpor ymm10, ymm10, YMMWORD PTR [r9 + 992]
    vpxor ymm10, ymm10, ymm12
    vpminud ymm8, ymm9, ymm10
    vpmaxud ymm9, ymm9, ymm10
    vpmaxud ymm14, ymm14, ymm8
    vmovdqa xmm8, xmm7
    vpabsw xmm10, xmm8
    vpsubw xmm8, xmm8, xmm11
    vpsrlw xmm8, xmm8, 15
    vpmovzxwd ymm10, xmm10
    vpslld ymm10, ymm10, 8
    vpmovzxwd ymm8, xmm8
    vpor ymm10, ymm10, ymm8
    vpor ymm10, ymm10, YMMWORD PTR [r9 + 1024]
    vpxor ymm10, ymm10, ymm12
    vpminud ymm8, ymm9, ymm10
    vpmaxud ymm9, ymm9, ymm10
    vpmaxud ymm14, ymm14, ymm8
    vextracti128 xmm8, ymm7, 1
    vpabsw xmm10, xmm8
    vpsubw xmm8, xmm8, xmm11
    vpsrlw xmm8, xmm8, 15
    vpmovzxwd ymm10, xmm10
    vpslld ymm10, ymm10, 8
    vpmovzxwd ymm8, xmm8
    vpor ymm10, ymm10, ymm8
    vpor ymm10, ymm10, YMMWORD PTR [r9 + 1056]
    vpxor ymm10, ymm10, ymm12
    vpminud ymm8, ymm9, ymm10
    vpmaxud ymm9, ymm9, ymm10
    vpmaxud ymm14, ymm14, ymm8
    vextracti128 xmm0, ymm9, 1
    vextracti128 xmm1, ymm14, 1
    vpminud xmm2, xmm9, xmm0
    vpmaxud xmm9, xmm9, xmm0
    vpmaxud xmm14, xmm14, xmm1
    vpmaxud xmm14, xmm14, xmm2
    vpshufd xmm0, xmm9, 78
    vpshufd xmm1, xmm14, 78
    vpminud xmm2, xmm9, xmm0
    vpmaxud xmm9, xmm9, xmm0
    vpmaxud xmm14, xmm14, xmm1
    vpmaxud xmm14, xmm14, xmm2
    vpshufd xmm0, xmm9, 177
    vpshufd xmm1, xmm14, 177
    vpminud xmm2, xmm9, xmm0
    vpmaxud xmm9, xmm9, xmm0
    vpmaxud xmm14, xmm14, xmm1
    vpmaxud xmm14, xmm14, xmm2
    test rsi, rsi
    jz fht2_skip_margin
    vpsrld xmm0, xmm9, 8
    vpsrld xmm1, xmm14, 8
    vpsubd xmm0, xmm0, xmm1
    vmovd r10d, xmm0
    mov WORD PTR [rsi], r10w
    add rsi, 2
fht2_skip_margin:
    vmovd eax, xmm9
    xor eax, r11d
    mov r10d, eax
    not eax
    shr eax, 1
    and eax, 127
    and r10d, 1
    shl r10d, 7
    or eax, r10d
    mov BYTE PTR [rdi], al
    inc rdi
    dec rcx
    jnz fht2_sym_loop
fht2_done:
    vpxor ymm0, ymm0, ymm0
    vpxor ymm1, ymm1, ymm1
    vpxor ymm2, ymm2, ymm2
    vpxor ymm3, ymm3, ymm3
    vpxor ymm4, ymm4, ymm4
    vpxor ymm5, ymm5, ymm5
    vpxor ymm6, ymm6, ymm6
    vpxor ymm7, ymm7, ymm7
    vpxor ymm8, ymm8, ymm8
    vpxor ymm9, ymm9, ymm9
    vpxor ymm10, ymm10, ymm10
    vpxor ymm11, ymm11, ymm11
    vpxor ymm12, ymm12, ymm12
    vpxor ymm13, ymm13, ymm13
    vpxor ymm14, ymm14, ymm14
    vmovdqu xmm6, XMMWORD PTR [rsp + 16]
    mov QWORD PTR [rsp + 16], 0
    mov QWORD PTR [rsp + 24], 0
    vmovdqu xmm7, XMMWORD PTR [rsp + 32]
    mov QWORD PTR [rsp + 32], 0
    mov QWORD PTR [rsp + 40], 0
    vmovdqu xmm8, XMMWORD PTR [rsp + 48]
    mov QWORD PTR [rsp + 48], 0
    mov QWORD PTR [rsp + 56], 0
    vmovdqu xmm9, XMMWORD PTR [rsp + 64]
    mov QWORD PTR [rsp + 64], 0
    mov QWORD PTR [rsp + 72], 0
    vmovdqu xmm10, XMMWORD PTR [rsp + 80]
    mov QWORD PTR [rsp + 80], 0
    mov QWORD PTR [rsp + 88], 0
    vmovdqu xmm11, XMMWORD PTR [rsp + 96]
    mov QWORD PTR [rsp + 96], 0
    mov QWORD PTR [rsp + 104], 0
    vmovdqu xmm12, XMMWORD PTR [rsp + 112]
    mov QWORD PTR [rsp + 112], 0
    mov QWORD PTR [rsp + 120], 0
    vmovdqu xmm13, XMMWORD PTR [rsp + 128]
    mov QWORD PTR [rsp + 128], 0
    mov QWORD PTR [rsp + 136], 0
    vmovdqu xmm14, XMMWORD PTR [rsp + 144]
    mov QWORD PTR [rsp + 144], 0
    mov QWORD PTR [rsp + 152], 0
    mov rdi, QWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov rsi, QWORD PTR [rsp + 8]
    mov QWORD PTR [rsp + 8], 0
    add rsp, 168
    xor r10, r10
    xor r11, r11
    xor r8, r8
    xor r9, r9
    xor rax, rax
    xor rcx, rcx
    xor rdx, rdx
    vzeroupper
    ret
ohqc_fht128_decode_avx2 ENDP

PUBLIC ohqc_fht128_decode_sse41
ALIGN 16
ohqc_fht128_decode_sse41 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 184
    mov QWORD PTR [rsp + 0], rdi
    mov QWORD PTR [rsp + 8], rsi
    movdqu XMMWORD PTR [rsp + 16], xmm6
    movdqu XMMWORD PTR [rsp + 32], xmm7
    movdqu XMMWORD PTR [rsp + 48], xmm8
    movdqu XMMWORD PTR [rsp + 64], xmm9
    movdqu XMMWORD PTR [rsp + 80], xmm10
    movdqu XMMWORD PTR [rsp + 96], xmm11
    movdqu XMMWORD PTR [rsp + 112], xmm12
    movdqu XMMWORD PTR [rsp + 128], xmm13
    movdqu XMMWORD PTR [rsp + 144], xmm14
    movdqu XMMWORD PTR [rsp + 160], xmm15
    mov rdi, rcx
    mov rsi, rdx
    mov rdx, r8
    mov rcx, r9
    mov r8, QWORD PTR [rsp + 224]
    mov r9, QWORD PTR [rsp + 232]
    test rcx, rcx
    jz fht41_done
fht41_sym_loop:
    pxor xmm0, xmm0
    pxor xmm1, xmm1
    pxor xmm2, xmm2
    pxor xmm3, xmm3
    movdqa xmm12, XMMWORD PTR [r9 + 1152]
    mov r10, r8
    mov rax, rdx
fht41_lo_mdup:
    movq xmm8, QWORD PTR [rax]
    punpcklqdq xmm8, xmm8
    movdqa xmm9, xmm8
    pshufb xmm9, XMMWORD PTR [r9 + 1088]
    pand xmm9, xmm12
    pcmpeqb xmm9, xmm12
    paddb xmm0, xmm9
    movdqa xmm9, xmm8
    pshufb xmm9, XMMWORD PTR [r9 + 1104]
    pand xmm9, xmm12
    pcmpeqb xmm9, xmm12
    paddb xmm1, xmm9
    movdqa xmm9, xmm8
    pshufb xmm9, XMMWORD PTR [r9 + 1120]
    pand xmm9, xmm12
    pcmpeqb xmm9, xmm12
    paddb xmm2, xmm9
    pshufb xmm8, XMMWORD PTR [r9 + 1136]
    pand xmm8, xmm12
    pcmpeqb xmm8, xmm12
    paddb xmm3, xmm8
    add rax, 16
    dec r10
    jnz fht41_lo_mdup
    movd xmm13, r8d
    pxor xmm14, xmm14
    pshufb xmm13, xmm14
    paddb xmm0, xmm0
    paddb xmm0, xmm13
    paddb xmm1, xmm1
    paddb xmm1, xmm13
    paddb xmm2, xmm2
    paddb xmm2, xmm13
    paddb xmm3, xmm3
    paddb xmm3, xmm13
    movdqa xmm7, xmm3
    psrldq xmm7, 8
    pmovsxbw xmm7, xmm7
    pmovsxbw xmm6, xmm3
    movdqa xmm5, xmm2
    psrldq xmm5, 8
    pmovsxbw xmm5, xmm5
    pmovsxbw xmm4, xmm2
    movdqa xmm3, xmm1
    psrldq xmm3, 8
    pmovsxbw xmm3, xmm3
    pmovsxbw xmm2, xmm1
    movdqa xmm1, xmm0
    psrldq xmm1, 8
    pmovsxbw xmm1, xmm1
    pmovsxbw xmm0, xmm0
    movdqa xmm8, xmm0
    pshufb xmm8, XMMWORD PTR [r9]
    movdqa xmm9, xmm0
    pshufb xmm9, XMMWORD PTR [r9 + 64]
    pmullw xmm9, XMMWORD PTR [r9 + 128]
    paddw xmm8, xmm9
    movdqa xmm9, xmm8
    pshufb xmm8, XMMWORD PTR [r9 + 192]
    pshufb xmm9, XMMWORD PTR [r9 + 256]
    pmullw xmm9, XMMWORD PTR [r9 + 320]
    paddw xmm8, xmm9
    movdqa xmm9, xmm8
    pshufd xmm8, xmm8, 68
    pshufd xmm9, xmm9, 238
    pmullw xmm9, XMMWORD PTR [r9 + 384]
    paddw xmm8, xmm9
    movdqa xmm0, xmm8
    movdqa xmm8, xmm1
    pshufb xmm8, XMMWORD PTR [r9]
    movdqa xmm9, xmm1
    pshufb xmm9, XMMWORD PTR [r9 + 64]
    pmullw xmm9, XMMWORD PTR [r9 + 128]
    paddw xmm8, xmm9
    movdqa xmm9, xmm8
    pshufb xmm8, XMMWORD PTR [r9 + 192]
    pshufb xmm9, XMMWORD PTR [r9 + 256]
    pmullw xmm9, XMMWORD PTR [r9 + 320]
    paddw xmm8, xmm9
    movdqa xmm9, xmm8
    pshufd xmm8, xmm8, 68
    pshufd xmm9, xmm9, 238
    pmullw xmm9, XMMWORD PTR [r9 + 384]
    paddw xmm8, xmm9
    movdqa xmm1, xmm8
    movdqa xmm8, xmm2
    pshufb xmm8, XMMWORD PTR [r9]
    movdqa xmm9, xmm2
    pshufb xmm9, XMMWORD PTR [r9 + 64]
    pmullw xmm9, XMMWORD PTR [r9 + 128]
    paddw xmm8, xmm9
    movdqa xmm9, xmm8
    pshufb xmm8, XMMWORD PTR [r9 + 192]
    pshufb xmm9, XMMWORD PTR [r9 + 256]
    pmullw xmm9, XMMWORD PTR [r9 + 320]
    paddw xmm8, xmm9
    movdqa xmm9, xmm8
    pshufd xmm8, xmm8, 68
    pshufd xmm9, xmm9, 238
    pmullw xmm9, XMMWORD PTR [r9 + 384]
    paddw xmm8, xmm9
    movdqa xmm2, xmm8
    movdqa xmm8, xmm3
    pshufb xmm8, XMMWORD PTR [r9]
    movdqa xmm9, xmm3
    pshufb xmm9, XMMWORD PTR [r9 + 64]
    pmullw xmm9, XMMWORD PTR [r9 + 128]
    paddw xmm8, xmm9
    movdqa xmm9, xmm8
    pshufb xmm8, XMMWORD PTR [r9 + 192]
    pshufb xmm9, XMMWORD PTR [r9 + 256]
    pmullw xmm9, XMMWORD PTR [r9 + 320]
    paddw xmm8, xmm9
    movdqa xmm9, xmm8
    pshufd xmm8, xmm8, 68
    pshufd xmm9, xmm9, 238
    pmullw xmm9, XMMWORD PTR [r9 + 384]
    paddw xmm8, xmm9
    movdqa xmm3, xmm8
    movdqa xmm8, xmm4
    pshufb xmm8, XMMWORD PTR [r9]
    movdqa xmm9, xmm4
    pshufb xmm9, XMMWORD PTR [r9 + 64]
    pmullw xmm9, XMMWORD PTR [r9 + 128]
    paddw xmm8, xmm9
    movdqa xmm9, xmm8
    pshufb xmm8, XMMWORD PTR [r9 + 192]
    pshufb xmm9, XMMWORD PTR [r9 + 256]
    pmullw xmm9, XMMWORD PTR [r9 + 320]
    paddw xmm8, xmm9
    movdqa xmm9, xmm8
    pshufd xmm8, xmm8, 68
    pshufd xmm9, xmm9, 238
    pmullw xmm9, XMMWORD PTR [r9 + 384]
    paddw xmm8, xmm9
    movdqa xmm4, xmm8
    movdqa xmm8, xmm5
    pshufb xmm8, XMMWORD PTR [r9]
    movdqa xmm9, xmm5
    pshufb xmm9, XMMWORD PTR [r9 + 64]
    pmullw xmm9, XMMWORD PTR [r9 + 128]
    paddw xmm8, xmm9
    movdqa xmm9, xmm8
    pshufb xmm8, XMMWORD PTR [r9 + 192]
    pshufb xmm9, XMMWORD PTR [r9 + 256]
    pmullw xmm9, XMMWORD PTR [r9 + 320]
    paddw xmm8, xmm9
    movdqa xmm9, xmm8
    pshufd xmm8, xmm8, 68
    pshufd xmm9, xmm9, 238
    pmullw xmm9, XMMWORD PTR [r9 + 384]
    paddw xmm8, xmm9
    movdqa xmm5, xmm8
    movdqa xmm8, xmm6
    pshufb xmm8, XMMWORD PTR [r9]
    movdqa xmm9, xmm6
    pshufb xmm9, XMMWORD PTR [r9 + 64]
    pmullw xmm9, XMMWORD PTR [r9 + 128]
    paddw xmm8, xmm9
    movdqa xmm9, xmm8
    pshufb xmm8, XMMWORD PTR [r9 + 192]
    pshufb xmm9, XMMWORD PTR [r9 + 256]
    pmullw xmm9, XMMWORD PTR [r9 + 320]
    paddw xmm8, xmm9
    movdqa xmm9, xmm8
    pshufd xmm8, xmm8, 68
    pshufd xmm9, xmm9, 238
    pmullw xmm9, XMMWORD PTR [r9 + 384]
    paddw xmm8, xmm9
    movdqa xmm6, xmm8
    movdqa xmm8, xmm7
    pshufb xmm8, XMMWORD PTR [r9]
    movdqa xmm9, xmm7
    pshufb xmm9, XMMWORD PTR [r9 + 64]
    pmullw xmm9, XMMWORD PTR [r9 + 128]
    paddw xmm8, xmm9
    movdqa xmm9, xmm8
    pshufb xmm8, XMMWORD PTR [r9 + 192]
    pshufb xmm9, XMMWORD PTR [r9 + 256]
    pmullw xmm9, XMMWORD PTR [r9 + 320]
    paddw xmm8, xmm9
    movdqa xmm9, xmm8
    pshufd xmm8, xmm8, 68
    pshufd xmm9, xmm9, 238
    pmullw xmm9, XMMWORD PTR [r9 + 384]
    paddw xmm8, xmm9
    movdqa xmm7, xmm8
    movdqa xmm8, xmm0
    paddw xmm0, xmm1
    psubw xmm8, xmm1
    movdqa xmm1, xmm8
    movdqa xmm8, xmm2
    paddw xmm2, xmm3
    psubw xmm8, xmm3
    movdqa xmm3, xmm8
    movdqa xmm8, xmm4
    paddw xmm4, xmm5
    psubw xmm8, xmm5
    movdqa xmm5, xmm8
    movdqa xmm8, xmm6
    paddw xmm6, xmm7
    psubw xmm8, xmm7
    movdqa xmm7, xmm8
    movdqa xmm8, xmm0
    paddw xmm0, xmm2
    psubw xmm8, xmm2
    movdqa xmm2, xmm8
    movdqa xmm8, xmm1
    paddw xmm1, xmm3
    psubw xmm8, xmm3
    movdqa xmm3, xmm8
    movdqa xmm8, xmm4
    paddw xmm4, xmm6
    psubw xmm8, xmm6
    movdqa xmm6, xmm8
    movdqa xmm8, xmm5
    paddw xmm5, xmm7
    psubw xmm8, xmm7
    movdqa xmm7, xmm8
    movdqa xmm8, xmm0
    paddw xmm0, xmm4
    psubw xmm8, xmm4
    movdqa xmm4, xmm8
    movdqa xmm8, xmm1
    paddw xmm1, xmm5
    psubw xmm8, xmm5
    movdqa xmm5, xmm8
    movdqa xmm8, xmm2
    paddw xmm2, xmm6
    psubw xmm8, xmm6
    movdqa xmm6, xmm8
    movdqa xmm8, xmm3
    paddw xmm3, xmm7
    psubw xmm8, xmm7
    movdqa xmm7, xmm8
    movq r10, xmm0
    pextrq r11, xmm0, 1
    pxor xmm8, xmm8
    pxor xmm9, xmm9
    pxor xmm10, xmm10
    pxor xmm11, xmm11
    movdqa xmm12, XMMWORD PTR [r9 + 1152]
    mov rax, r8
fht41_hi_mdup:
    movq xmm0, QWORD PTR [rdx + 8]
    punpcklqdq xmm0, xmm0
    movdqa xmm13, xmm0
    pshufb xmm13, XMMWORD PTR [r9 + 1088]
    pand xmm13, xmm12
    pcmpeqb xmm13, xmm12
    paddb xmm8, xmm13
    movdqa xmm13, xmm0
    pshufb xmm13, XMMWORD PTR [r9 + 1104]
    pand xmm13, xmm12
    pcmpeqb xmm13, xmm12
    paddb xmm9, xmm13
    movdqa xmm13, xmm0
    pshufb xmm13, XMMWORD PTR [r9 + 1120]
    pand xmm13, xmm12
    pcmpeqb xmm13, xmm12
    paddb xmm10, xmm13
    pshufb xmm0, XMMWORD PTR [r9 + 1136]
    pand xmm0, xmm12
    pcmpeqb xmm0, xmm12
    paddb xmm11, xmm0
    add rdx, 16
    dec rax
    jnz fht41_hi_mdup
    movd xmm13, r8d
    pxor xmm14, xmm14
    pshufb xmm13, xmm14
    paddb xmm8, xmm8
    paddb xmm8, xmm13
    paddb xmm9, xmm9
    paddb xmm9, xmm13
    paddb xmm10, xmm10
    paddb xmm10, xmm13
    paddb xmm11, xmm11
    paddb xmm11, xmm13
    movdqa xmm15, xmm11
    psrldq xmm15, 8
    pmovsxbw xmm15, xmm15
    pmovsxbw xmm14, xmm11
    movdqa xmm13, xmm10
    psrldq xmm13, 8
    pmovsxbw xmm13, xmm13
    pmovsxbw xmm12, xmm10
    movdqa xmm11, xmm9
    psrldq xmm11, 8
    pmovsxbw xmm11, xmm11
    pmovsxbw xmm10, xmm9
    movdqa xmm9, xmm8
    psrldq xmm9, 8
    pmovsxbw xmm9, xmm9
    pmovsxbw xmm8, xmm8
    movdqa xmm0, xmm8
    pshufb xmm8, XMMWORD PTR [r9]
    pshufb xmm0, XMMWORD PTR [r9 + 64]
    pmullw xmm0, XMMWORD PTR [r9 + 128]
    paddw xmm8, xmm0
    movdqa xmm0, xmm8
    pshufb xmm8, XMMWORD PTR [r9 + 192]
    pshufb xmm0, XMMWORD PTR [r9 + 256]
    pmullw xmm0, XMMWORD PTR [r9 + 320]
    paddw xmm8, xmm0
    movdqa xmm0, xmm8
    pshufd xmm8, xmm8, 68
    pshufd xmm0, xmm0, 238
    pmullw xmm0, XMMWORD PTR [r9 + 384]
    paddw xmm8, xmm0
    movdqa xmm0, xmm9
    pshufb xmm9, XMMWORD PTR [r9]
    pshufb xmm0, XMMWORD PTR [r9 + 64]
    pmullw xmm0, XMMWORD PTR [r9 + 128]
    paddw xmm9, xmm0
    movdqa xmm0, xmm9
    pshufb xmm9, XMMWORD PTR [r9 + 192]
    pshufb xmm0, XMMWORD PTR [r9 + 256]
    pmullw xmm0, XMMWORD PTR [r9 + 320]
    paddw xmm9, xmm0
    movdqa xmm0, xmm9
    pshufd xmm9, xmm9, 68
    pshufd xmm0, xmm0, 238
    pmullw xmm0, XMMWORD PTR [r9 + 384]
    paddw xmm9, xmm0
    movdqa xmm0, xmm10
    pshufb xmm10, XMMWORD PTR [r9]
    pshufb xmm0, XMMWORD PTR [r9 + 64]
    pmullw xmm0, XMMWORD PTR [r9 + 128]
    paddw xmm10, xmm0
    movdqa xmm0, xmm10
    pshufb xmm10, XMMWORD PTR [r9 + 192]
    pshufb xmm0, XMMWORD PTR [r9 + 256]
    pmullw xmm0, XMMWORD PTR [r9 + 320]
    paddw xmm10, xmm0
    movdqa xmm0, xmm10
    pshufd xmm10, xmm10, 68
    pshufd xmm0, xmm0, 238
    pmullw xmm0, XMMWORD PTR [r9 + 384]
    paddw xmm10, xmm0
    movdqa xmm0, xmm11
    pshufb xmm11, XMMWORD PTR [r9]
    pshufb xmm0, XMMWORD PTR [r9 + 64]
    pmullw xmm0, XMMWORD PTR [r9 + 128]
    paddw xmm11, xmm0
    movdqa xmm0, xmm11
    pshufb xmm11, XMMWORD PTR [r9 + 192]
    pshufb xmm0, XMMWORD PTR [r9 + 256]
    pmullw xmm0, XMMWORD PTR [r9 + 320]
    paddw xmm11, xmm0
    movdqa xmm0, xmm11
    pshufd xmm11, xmm11, 68
    pshufd xmm0, xmm0, 238
    pmullw xmm0, XMMWORD PTR [r9 + 384]
    paddw xmm11, xmm0
    movdqa xmm0, xmm12
    pshufb xmm12, XMMWORD PTR [r9]
    pshufb xmm0, XMMWORD PTR [r9 + 64]
    pmullw xmm0, XMMWORD PTR [r9 + 128]
    paddw xmm12, xmm0
    movdqa xmm0, xmm12
    pshufb xmm12, XMMWORD PTR [r9 + 192]
    pshufb xmm0, XMMWORD PTR [r9 + 256]
    pmullw xmm0, XMMWORD PTR [r9 + 320]
    paddw xmm12, xmm0
    movdqa xmm0, xmm12
    pshufd xmm12, xmm12, 68
    pshufd xmm0, xmm0, 238
    pmullw xmm0, XMMWORD PTR [r9 + 384]
    paddw xmm12, xmm0
    movdqa xmm0, xmm13
    pshufb xmm13, XMMWORD PTR [r9]
    pshufb xmm0, XMMWORD PTR [r9 + 64]
    pmullw xmm0, XMMWORD PTR [r9 + 128]
    paddw xmm13, xmm0
    movdqa xmm0, xmm13
    pshufb xmm13, XMMWORD PTR [r9 + 192]
    pshufb xmm0, XMMWORD PTR [r9 + 256]
    pmullw xmm0, XMMWORD PTR [r9 + 320]
    paddw xmm13, xmm0
    movdqa xmm0, xmm13
    pshufd xmm13, xmm13, 68
    pshufd xmm0, xmm0, 238
    pmullw xmm0, XMMWORD PTR [r9 + 384]
    paddw xmm13, xmm0
    movdqa xmm0, xmm14
    pshufb xmm14, XMMWORD PTR [r9]
    pshufb xmm0, XMMWORD PTR [r9 + 64]
    pmullw xmm0, XMMWORD PTR [r9 + 128]
    paddw xmm14, xmm0
    movdqa xmm0, xmm14
    pshufb xmm14, XMMWORD PTR [r9 + 192]
    pshufb xmm0, XMMWORD PTR [r9 + 256]
    pmullw xmm0, XMMWORD PTR [r9 + 320]
    paddw xmm14, xmm0
    movdqa xmm0, xmm14
    pshufd xmm14, xmm14, 68
    pshufd xmm0, xmm0, 238
    pmullw xmm0, XMMWORD PTR [r9 + 384]
    paddw xmm14, xmm0
    movdqa xmm0, xmm15
    pshufb xmm15, XMMWORD PTR [r9]
    pshufb xmm0, XMMWORD PTR [r9 + 64]
    pmullw xmm0, XMMWORD PTR [r9 + 128]
    paddw xmm15, xmm0
    movdqa xmm0, xmm15
    pshufb xmm15, XMMWORD PTR [r9 + 192]
    pshufb xmm0, XMMWORD PTR [r9 + 256]
    pmullw xmm0, XMMWORD PTR [r9 + 320]
    paddw xmm15, xmm0
    movdqa xmm0, xmm15
    pshufd xmm15, xmm15, 68
    pshufd xmm0, xmm0, 238
    pmullw xmm0, XMMWORD PTR [r9 + 384]
    paddw xmm15, xmm0
    movdqa xmm0, xmm8
    paddw xmm8, xmm9
    psubw xmm0, xmm9
    movdqa xmm9, xmm0
    movdqa xmm0, xmm10
    paddw xmm10, xmm11
    psubw xmm0, xmm11
    movdqa xmm11, xmm0
    movdqa xmm0, xmm12
    paddw xmm12, xmm13
    psubw xmm0, xmm13
    movdqa xmm13, xmm0
    movdqa xmm0, xmm14
    paddw xmm14, xmm15
    psubw xmm0, xmm15
    movdqa xmm15, xmm0
    movdqa xmm0, xmm8
    paddw xmm8, xmm10
    psubw xmm0, xmm10
    movdqa xmm10, xmm0
    movdqa xmm0, xmm9
    paddw xmm9, xmm11
    psubw xmm0, xmm11
    movdqa xmm11, xmm0
    movdqa xmm0, xmm12
    paddw xmm12, xmm14
    psubw xmm0, xmm14
    movdqa xmm14, xmm0
    movdqa xmm0, xmm13
    paddw xmm13, xmm15
    psubw xmm0, xmm15
    movdqa xmm15, xmm0
    movdqa xmm0, xmm8
    paddw xmm8, xmm12
    psubw xmm0, xmm12
    movdqa xmm12, xmm0
    movdqa xmm0, xmm9
    paddw xmm9, xmm13
    psubw xmm0, xmm13
    movdqa xmm13, xmm0
    movdqa xmm0, xmm10
    paddw xmm10, xmm14
    psubw xmm0, xmm14
    movdqa xmm14, xmm0
    movdqa xmm0, xmm11
    paddw xmm11, xmm15
    psubw xmm0, xmm15
    movdqa xmm15, xmm0
    movq xmm0, r10
    pinsrq xmm0, r11, 1
    mov rax, r8
    shl rax, 4
    mov r10, rdx
    sub r10, rax
    mov rax, QWORD PTR [r10]
    mov r11, QWORD PTR [r10 + 8]
    and r11d, 1
    shl r11d, 7
    or r11d, 1
    mov r10d, eax
    and r10d, 6
    or r11d, r10d
    mov r10d, eax
    shr r10d, 1
    and r10d, 8
    or r11d, r10d
    mov r10d, eax
    shr r10d, 4
    and r10d, 16
    or r11d, r10d
    mov r10d, eax
    shr r10d, 11
    and r10d, 32
    or r11d, r10d
    mov r10, rax
    shr r10, 26
    and r10d, 64
    or r11d, r10d
    and eax, 1
    xor r10d, r10d
    sub r10d, eax
    and r10d, 255
    xor r11d, r10d
    shl r11d, 16
    or eax, r11d
    shl rcx, 8
    or rcx, r8
    shl rcx, 32
    or rax, rcx
    movq r10, xmm1
    pextrq r11, xmm1, 1
    movq rcx, xmm2
    pextrq r8, xmm2, 1
    movdqa xmm1, xmm0
    paddw xmm0, xmm8
    psubw xmm1, xmm8
    pmovsxwd xmm8, xmm0
    movd xmm2, eax
    pmovzxwd xmm2, xmm2
    pshufd xmm2, xmm2, 0
    psubd xmm8, xmm2
    paddd xmm2, xmm8
    psrld xmm8, 31
    pabsd xmm2, xmm2
    pslld xmm2, 8
    por xmm8, xmm2
    por xmm8, XMMWORD PTR [r9 + 576]
    movd xmm2, eax
    pmovzxwd xmm2, xmm2
    pshufd xmm2, xmm2, 85
    pxor xmm8, xmm2
    psrldq xmm0, 8
    pmovsxwd xmm0, xmm0
    movd xmm2, eax
    pmovzxwd xmm2, xmm2
    pshufd xmm2, xmm2, 0
    psubd xmm0, xmm2
    paddd xmm2, xmm0
    psrld xmm0, 31
    pabsd xmm2, xmm2
    pslld xmm2, 8
    por xmm0, xmm2
    por xmm0, XMMWORD PTR [r9 + 592]
    movd xmm2, eax
    pmovzxwd xmm2, xmm2
    pshufd xmm2, xmm2, 85
    pxor xmm0, xmm2
    movdqa xmm2, xmm0
    pminud xmm2, xmm8
    pmaxud xmm8, xmm0
    pshufd xmm0, xmm2, 78
    pmaxud xmm2, xmm0
    punpcklqdq xmm2, xmm8
    pshufd xmm0, xmm8, 238
    pmaxud xmm8, xmm0
    pminud xmm0, xmm2
    pshufd xmm0, xmm0, 78
    pmaxud xmm2, xmm0
    punpcklqdq xmm8, xmm2
    pmovsxwd xmm0, xmm1
    movd xmm2, eax
    pmovzxwd xmm2, xmm2
    pshufd xmm2, xmm2, 0
    psubd xmm0, xmm2
    paddd xmm2, xmm0
    psrld xmm0, 31
    pabsd xmm2, xmm2
    pslld xmm2, 8
    por xmm0, xmm2
    por xmm0, XMMWORD PTR [r9 + 832]
    movd xmm2, eax
    pmovzxwd xmm2, xmm2
    pshufd xmm2, xmm2, 85
    pxor xmm0, xmm2
    psrldq xmm1, 8
    pmovsxwd xmm1, xmm1
    movd xmm2, eax
    pmovzxwd xmm2, xmm2
    pshufd xmm2, xmm2, 0
    psubd xmm1, xmm2
    paddd xmm2, xmm1
    psrld xmm1, 31
    pabsd xmm2, xmm2
    pslld xmm2, 8
    por xmm1, xmm2
    por xmm1, XMMWORD PTR [r9 + 848]
    movd xmm2, eax
    pmovzxwd xmm2, xmm2
    pshufd xmm2, xmm2, 85
    pxor xmm1, xmm2
    movdqa xmm2, xmm1
    pminud xmm2, xmm0
    pmaxud xmm0, xmm1
    pshufd xmm1, xmm2, 78
    pmaxud xmm2, xmm1
    punpcklqdq xmm2, xmm0
    pshufd xmm1, xmm0, 238
    pmaxud xmm0, xmm1
    pminud xmm1, xmm2
    pshufd xmm1, xmm1, 78
    pmaxud xmm2, xmm1
    punpcklqdq xmm0, xmm2
    movdqa xmm1, xmm8
    pmaxud xmm8, xmm0
    pminud xmm1, xmm0
    pshufd xmm0, xmm8, 78
    pmaxud xmm0, xmm1
    pxor xmm2, xmm2
    punpcklqdq xmm8, xmm2
    movq xmm2, rcx
    pinsrq xmm2, r8, 1
    movq rcx, xmm0
    movq xmm1, r10
    pinsrq xmm1, r11, 1
    movdqa xmm0, xmm1
    paddw xmm1, xmm9
    psubw xmm0, xmm9
    movq xmm9, rcx
    movq r10, xmm0
    pextrq r11, xmm0, 1
    pextrq rcx, xmm1, 1
    pmovsxwd xmm0, xmm1
    movd xmm1, eax
    pmovzxwd xmm1, xmm1
    pshufd xmm1, xmm1, 0
    psubd xmm0, xmm1
    paddd xmm1, xmm0
    psrld xmm0, 31
    pabsd xmm1, xmm1
    pslld xmm1, 8
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 608]
    movd xmm0, eax
    pmovzxwd xmm0, xmm0
    pshufd xmm0, xmm0, 85
    pxor xmm1, xmm0
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    movq xmm0, rcx
    pmovsxwd xmm0, xmm0
    movd xmm1, eax
    pmovzxwd xmm1, xmm1
    pshufd xmm1, xmm1, 0
    psubd xmm0, xmm1
    paddd xmm1, xmm0
    psrld xmm0, 31
    pabsd xmm1, xmm1
    pslld xmm1, 8
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 624]
    movd xmm0, eax
    pmovzxwd xmm0, xmm0
    pshufd xmm0, xmm0, 85
    pxor xmm1, xmm0
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    movq xmm0, r10
    pmovsxwd xmm0, xmm0
    movd xmm1, eax
    pmovzxwd xmm1, xmm1
    pshufd xmm1, xmm1, 0
    psubd xmm0, xmm1
    paddd xmm1, xmm0
    psrld xmm0, 31
    pabsd xmm1, xmm1
    pslld xmm1, 8
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 864]
    movd xmm0, eax
    pmovzxwd xmm0, xmm0
    pshufd xmm0, xmm0, 85
    pxor xmm1, xmm0
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    movq xmm0, r11
    pmovsxwd xmm0, xmm0
    movd xmm1, eax
    pmovzxwd xmm1, xmm1
    pshufd xmm1, xmm1, 0
    psubd xmm0, xmm1
    paddd xmm1, xmm0
    psrld xmm0, 31
    pabsd xmm1, xmm1
    pslld xmm1, 8
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 880]
    movd xmm0, eax
    pmovzxwd xmm0, xmm0
    pshufd xmm0, xmm0, 85
    pxor xmm1, xmm0
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    mov rcx, rax
    shr rcx, 32
    mov r8d, ecx
    and r8d, 255
    shr rcx, 8
    movdqa xmm0, xmm2
    paddw xmm2, xmm10
    psubw xmm0, xmm10
    movdqa xmm10, xmm0
    pmovsxwd xmm0, xmm2
    movd xmm1, eax
    pmovzxwd xmm1, xmm1
    pshufd xmm1, xmm1, 0
    psubd xmm0, xmm1
    paddd xmm1, xmm0
    psrld xmm0, 31
    pabsd xmm1, xmm1
    pslld xmm1, 8
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 640]
    movd xmm0, eax
    pmovzxwd xmm0, xmm0
    pshufd xmm0, xmm0, 85
    pxor xmm1, xmm0
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    psrldq xmm2, 8
    pmovsxwd xmm0, xmm2
    movd xmm1, eax
    pmovzxwd xmm1, xmm1
    pshufd xmm1, xmm1, 0
    psubd xmm0, xmm1
    paddd xmm1, xmm0
    psrld xmm0, 31
    pabsd xmm1, xmm1
    pslld xmm1, 8
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 656]
    movd xmm0, eax
    pmovzxwd xmm0, xmm0
    pshufd xmm0, xmm0, 85
    pxor xmm1, xmm0
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    pmovsxwd xmm0, xmm10
    movd xmm1, eax
    pmovzxwd xmm1, xmm1
    pshufd xmm1, xmm1, 0
    psubd xmm0, xmm1
    paddd xmm1, xmm0
    psrld xmm0, 31
    pabsd xmm1, xmm1
    pslld xmm1, 8
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 896]
    movd xmm0, eax
    pmovzxwd xmm0, xmm0
    pshufd xmm0, xmm0, 85
    pxor xmm1, xmm0
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    psrldq xmm10, 8
    pmovsxwd xmm0, xmm10
    movd xmm1, eax
    pmovzxwd xmm1, xmm1
    pshufd xmm1, xmm1, 0
    psubd xmm0, xmm1
    paddd xmm1, xmm0
    psrld xmm0, 31
    pabsd xmm1, xmm1
    pslld xmm1, 8
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 912]
    movd xmm0, eax
    pmovzxwd xmm0, xmm0
    pshufd xmm0, xmm0, 85
    pxor xmm1, xmm0
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    movd xmm10, eax
    pmovzxwd xmm10, xmm10
    pshufd xmm2, xmm10, 85
    pshufd xmm10, xmm10, 0
    movdqa xmm0, xmm3
    paddw xmm3, xmm11
    psubw xmm0, xmm11
    movdqa xmm11, xmm0
    pmovsxwd xmm0, xmm3
    pabsd xmm1, xmm0
    pslld xmm1, 8
    psubd xmm0, xmm10
    psrld xmm0, 31
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 672]
    pxor xmm1, xmm2
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    psrldq xmm3, 8
    pmovsxwd xmm0, xmm3
    pabsd xmm1, xmm0
    pslld xmm1, 8
    psubd xmm0, xmm10
    psrld xmm0, 31
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 688]
    pxor xmm1, xmm2
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    pmovsxwd xmm0, xmm11
    pabsd xmm1, xmm0
    pslld xmm1, 8
    psubd xmm0, xmm10
    psrld xmm0, 31
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 928]
    pxor xmm1, xmm2
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    psrldq xmm11, 8
    pmovsxwd xmm0, xmm11
    pabsd xmm1, xmm0
    pslld xmm1, 8
    psubd xmm0, xmm10
    psrld xmm0, 31
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 944]
    pxor xmm1, xmm2
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    movdqa xmm0, xmm4
    paddw xmm4, xmm12
    psubw xmm0, xmm12
    movdqa xmm12, xmm0
    pmovsxwd xmm0, xmm4
    pabsd xmm1, xmm0
    pslld xmm1, 8
    psubd xmm0, xmm10
    psrld xmm0, 31
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 704]
    pxor xmm1, xmm2
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    psrldq xmm4, 8
    pmovsxwd xmm0, xmm4
    pabsd xmm1, xmm0
    pslld xmm1, 8
    psubd xmm0, xmm10
    psrld xmm0, 31
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 720]
    pxor xmm1, xmm2
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    pmovsxwd xmm0, xmm12
    pabsd xmm1, xmm0
    pslld xmm1, 8
    psubd xmm0, xmm10
    psrld xmm0, 31
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 960]
    pxor xmm1, xmm2
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    psrldq xmm12, 8
    pmovsxwd xmm0, xmm12
    pabsd xmm1, xmm0
    pslld xmm1, 8
    psubd xmm0, xmm10
    psrld xmm0, 31
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 976]
    pxor xmm1, xmm2
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    movdqa xmm0, xmm5
    paddw xmm5, xmm13
    psubw xmm0, xmm13
    movdqa xmm13, xmm0
    pmovsxwd xmm0, xmm5
    pabsd xmm1, xmm0
    pslld xmm1, 8
    psubd xmm0, xmm10
    psrld xmm0, 31
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 736]
    pxor xmm1, xmm2
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    psrldq xmm5, 8
    pmovsxwd xmm0, xmm5
    pabsd xmm1, xmm0
    pslld xmm1, 8
    psubd xmm0, xmm10
    psrld xmm0, 31
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 752]
    pxor xmm1, xmm2
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    pmovsxwd xmm0, xmm13
    pabsd xmm1, xmm0
    pslld xmm1, 8
    psubd xmm0, xmm10
    psrld xmm0, 31
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 992]
    pxor xmm1, xmm2
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    psrldq xmm13, 8
    pmovsxwd xmm0, xmm13
    pabsd xmm1, xmm0
    pslld xmm1, 8
    psubd xmm0, xmm10
    psrld xmm0, 31
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 1008]
    pxor xmm1, xmm2
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    movdqa xmm0, xmm6
    paddw xmm6, xmm14
    psubw xmm0, xmm14
    movdqa xmm14, xmm0
    pmovsxwd xmm0, xmm6
    pabsd xmm1, xmm0
    pslld xmm1, 8
    psubd xmm0, xmm10
    psrld xmm0, 31
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 768]
    pxor xmm1, xmm2
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    psrldq xmm6, 8
    pmovsxwd xmm0, xmm6
    pabsd xmm1, xmm0
    pslld xmm1, 8
    psubd xmm0, xmm10
    psrld xmm0, 31
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 784]
    pxor xmm1, xmm2
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    pmovsxwd xmm0, xmm14
    pabsd xmm1, xmm0
    pslld xmm1, 8
    psubd xmm0, xmm10
    psrld xmm0, 31
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 1024]
    pxor xmm1, xmm2
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    psrldq xmm14, 8
    pmovsxwd xmm0, xmm14
    pabsd xmm1, xmm0
    pslld xmm1, 8
    psubd xmm0, xmm10
    psrld xmm0, 31
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 1040]
    pxor xmm1, xmm2
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    movdqa xmm0, xmm7
    paddw xmm7, xmm15
    psubw xmm0, xmm15
    movdqa xmm15, xmm0
    pmovsxwd xmm0, xmm7
    pabsd xmm1, xmm0
    pslld xmm1, 8
    psubd xmm0, xmm10
    psrld xmm0, 31
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 800]
    pxor xmm1, xmm2
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    psrldq xmm7, 8
    pmovsxwd xmm0, xmm7
    pabsd xmm1, xmm0
    pslld xmm1, 8
    psubd xmm0, xmm10
    psrld xmm0, 31
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 816]
    pxor xmm1, xmm2
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    pmovsxwd xmm0, xmm15
    pabsd xmm1, xmm0
    pslld xmm1, 8
    psubd xmm0, xmm10
    psrld xmm0, 31
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 1056]
    pxor xmm1, xmm2
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    psrldq xmm15, 8
    pmovsxwd xmm0, xmm15
    pabsd xmm1, xmm0
    pslld xmm1, 8
    psubd xmm0, xmm10
    psrld xmm0, 31
    por xmm1, xmm0
    por xmm1, XMMWORD PTR [r9 + 1072]
    pxor xmm1, xmm2
    movdqa xmm0, xmm1
    pminud xmm0, xmm8
    pmaxud xmm8, xmm1
    pmaxud xmm9, xmm0
    pshufd xmm0, xmm8, 78
    pshufd xmm1, xmm9, 78
    movdqa xmm2, xmm8
    pminud xmm2, xmm0
    pmaxud xmm8, xmm0
    pmaxud xmm9, xmm1
    pmaxud xmm9, xmm2
    pshufd xmm0, xmm8, 177
    pshufd xmm1, xmm9, 177
    movdqa xmm2, xmm8
    pminud xmm2, xmm0
    pmaxud xmm8, xmm0
    pmaxud xmm9, xmm1
    pmaxud xmm9, xmm2
    test rsi, rsi
    jz fht41_skip_margin
    movdqa xmm0, xmm8
    movdqa xmm1, xmm9
    psrld xmm0, 8
    psrld xmm1, 8
    psubd xmm0, xmm1
    movd r10d, xmm0
    mov WORD PTR [rsi], r10w
    add rsi, 2
fht41_skip_margin:
    shr eax, 16
    and eax, 255
    mov r10d, eax
    movd eax, xmm8
    xor eax, r10d
    mov r10d, eax
    not eax
    shr eax, 1
    and eax, 127
    and r10d, 1
    shl r10d, 7
    or eax, r10d
    mov BYTE PTR [rdi], al
    inc rdi
    dec rcx
    jnz fht41_sym_loop
fht41_done:
    pxor xmm0, xmm0
    pxor xmm1, xmm1
    pxor xmm2, xmm2
    pxor xmm3, xmm3
    pxor xmm4, xmm4
    pxor xmm5, xmm5
    pxor xmm6, xmm6
    pxor xmm7, xmm7
    pxor xmm8, xmm8
    pxor xmm9, xmm9
    pxor xmm10, xmm10
    pxor xmm11, xmm11
    pxor xmm12, xmm12
    pxor xmm13, xmm13
    pxor xmm14, xmm14
    pxor xmm15, xmm15
    movdqu xmm6, XMMWORD PTR [rsp + 16]
    mov QWORD PTR [rsp + 16], 0
    mov QWORD PTR [rsp + 24], 0
    movdqu xmm7, XMMWORD PTR [rsp + 32]
    mov QWORD PTR [rsp + 32], 0
    mov QWORD PTR [rsp + 40], 0
    movdqu xmm8, XMMWORD PTR [rsp + 48]
    mov QWORD PTR [rsp + 48], 0
    mov QWORD PTR [rsp + 56], 0
    movdqu xmm9, XMMWORD PTR [rsp + 64]
    mov QWORD PTR [rsp + 64], 0
    mov QWORD PTR [rsp + 72], 0
    movdqu xmm10, XMMWORD PTR [rsp + 80]
    mov QWORD PTR [rsp + 80], 0
    mov QWORD PTR [rsp + 88], 0
    movdqu xmm11, XMMWORD PTR [rsp + 96]
    mov QWORD PTR [rsp + 96], 0
    mov QWORD PTR [rsp + 104], 0
    movdqu xmm12, XMMWORD PTR [rsp + 112]
    mov QWORD PTR [rsp + 112], 0
    mov QWORD PTR [rsp + 120], 0
    movdqu xmm13, XMMWORD PTR [rsp + 128]
    mov QWORD PTR [rsp + 128], 0
    mov QWORD PTR [rsp + 136], 0
    movdqu xmm14, XMMWORD PTR [rsp + 144]
    mov QWORD PTR [rsp + 144], 0
    mov QWORD PTR [rsp + 152], 0
    movdqu xmm15, XMMWORD PTR [rsp + 160]
    mov QWORD PTR [rsp + 160], 0
    mov QWORD PTR [rsp + 168], 0
    mov rdi, QWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov rsi, QWORD PTR [rsp + 8]
    mov QWORD PTR [rsp + 8], 0
    add rsp, 184
    xor r10, r10
    xor r11, r11
    xor r8, r8
    xor r9, r9
    xor rax, rax
    xor rcx, rcx
    xor rdx, rdx
    ret
ohqc_fht128_decode_sse41 ENDP

PUBLIC ohqc_keccak_f1600_avx512
ALIGN 16
ohqc_keccak_f1600_avx512 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 168
    vmovdqu XMMWORD PTR [rsp + 0], xmm6
    vmovdqu XMMWORD PTR [rsp + 16], xmm7
    vmovdqu XMMWORD PTR [rsp + 32], xmm8
    vmovdqu XMMWORD PTR [rsp + 48], xmm9
    vmovdqu XMMWORD PTR [rsp + 64], xmm10
    vmovdqu XMMWORD PTR [rsp + 80], xmm11
    vmovdqu XMMWORD PTR [rsp + 96], xmm12
    vmovdqu XMMWORD PTR [rsp + 112], xmm13
    vmovdqu XMMWORD PTR [rsp + 128], xmm14
    vmovdqu XMMWORD PTR [rsp + 144], xmm15
    vmovq xmm0, QWORD PTR [rcx]
    vmovq xmm1, QWORD PTR [rcx + 8]
    vmovq xmm2, QWORD PTR [rcx + 16]
    vmovq xmm3, QWORD PTR [rcx + 24]
    vmovq xmm4, QWORD PTR [rcx + 32]
    vmovq xmm5, QWORD PTR [rcx + 40]
    vmovq xmm6, QWORD PTR [rcx + 48]
    vmovq xmm7, QWORD PTR [rcx + 56]
    vmovq xmm8, QWORD PTR [rcx + 64]
    vmovq xmm9, QWORD PTR [rcx + 72]
    vmovq xmm10, QWORD PTR [rcx + 80]
    vmovq xmm11, QWORD PTR [rcx + 88]
    vmovq xmm12, QWORD PTR [rcx + 96]
    vmovq xmm13, QWORD PTR [rcx + 104]
    vmovq xmm14, QWORD PTR [rcx + 112]
    vmovq xmm15, QWORD PTR [rcx + 120]
    vmovq xmm16, QWORD PTR [rcx + 128]
    vmovq xmm17, QWORD PTR [rcx + 136]
    vmovq xmm18, QWORD PTR [rcx + 144]
    vmovq xmm19, QWORD PTR [rcx + 152]
    vmovq xmm20, QWORD PTR [rcx + 160]
    vmovq xmm21, QWORD PTR [rcx + 168]
    vmovq xmm22, QWORD PTR [rcx + 176]
    vmovq xmm23, QWORD PTR [rcx + 184]
    vmovq xmm24, QWORD PTR [rcx + 192]
    vpxorq xmm25, xmm0, xmm5
    vpternlogq xmm25, xmm10, xmm15, 150
    vpxorq xmm25, xmm25, xmm20
    vpxorq xmm26, xmm1, xmm6
    vpternlogq xmm26, xmm11, xmm16, 150
    vpxorq xmm26, xmm26, xmm21
    vpxorq xmm27, xmm2, xmm7
    vpternlogq xmm27, xmm12, xmm17, 150
    vpxorq xmm27, xmm27, xmm22
    vpxorq xmm28, xmm3, xmm8
    vpternlogq xmm28, xmm13, xmm18, 150
    vpxorq xmm28, xmm28, xmm23
    vpxorq xmm29, xmm4, xmm9
    vpternlogq xmm29, xmm14, xmm19, 150
    vpxorq xmm29, xmm29, xmm24
    vprolq xmm30, xmm26, 1
    vpxorq xmm30, xmm30, xmm29
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm5, xmm5, xmm30
    vpxorq xmm10, xmm10, xmm30
    vpxorq xmm15, xmm15, xmm30
    vpxorq xmm20, xmm20, xmm30
    vprolq xmm30, xmm27, 1
    vpxorq xmm30, xmm30, xmm25
    vpxorq xmm1, xmm1, xmm30
    vpxorq xmm6, xmm6, xmm30
    vpxorq xmm11, xmm11, xmm30
    vpxorq xmm16, xmm16, xmm30
    vpxorq xmm21, xmm21, xmm30
    vprolq xmm30, xmm28, 1
    vpxorq xmm30, xmm30, xmm26
    vpxorq xmm2, xmm2, xmm30
    vpxorq xmm7, xmm7, xmm30
    vpxorq xmm12, xmm12, xmm30
    vpxorq xmm17, xmm17, xmm30
    vpxorq xmm22, xmm22, xmm30
    vprolq xmm30, xmm29, 1
    vpxorq xmm30, xmm30, xmm27
    vpxorq xmm3, xmm3, xmm30
    vpxorq xmm8, xmm8, xmm30
    vpxorq xmm13, xmm13, xmm30
    vpxorq xmm18, xmm18, xmm30
    vpxorq xmm23, xmm23, xmm30
    vprolq xmm30, xmm25, 1
    vpxorq xmm30, xmm30, xmm28
    vpxorq xmm4, xmm4, xmm30
    vpxorq xmm9, xmm9, xmm30
    vpxorq xmm14, xmm14, xmm30
    vpxorq xmm19, xmm19, xmm30
    vpxorq xmm24, xmm24, xmm30
    vprolq xmm1, xmm1, 1
    vprolq xmm2, xmm2, 62
    vprolq xmm3, xmm3, 28
    vprolq xmm4, xmm4, 27
    vprolq xmm5, xmm5, 36
    vprolq xmm6, xmm6, 44
    vprolq xmm7, xmm7, 6
    vprolq xmm8, xmm8, 55
    vprolq xmm9, xmm9, 20
    vprolq xmm10, xmm10, 3
    vprolq xmm11, xmm11, 10
    vprolq xmm12, xmm12, 43
    vprolq xmm13, xmm13, 25
    vprolq xmm14, xmm14, 39
    vprolq xmm15, xmm15, 41
    vprolq xmm16, xmm16, 45
    vprolq xmm17, xmm17, 15
    vprolq xmm18, xmm18, 21
    vprolq xmm19, xmm19, 8
    vprolq xmm20, xmm20, 18
    vprolq xmm21, xmm21, 2
    vprolq xmm22, xmm22, 61
    vprolq xmm23, xmm23, 56
    vprolq xmm24, xmm24, 14
    vmovdqa64 xmm25, xmm0
    vmovdqa64 xmm26, xmm6
    vpternlogq xmm0, xmm6, xmm12, 210
    vpternlogq xmm6, xmm12, xmm18, 210
    vpternlogq xmm12, xmm18, xmm24, 210
    vpternlogq xmm18, xmm24, xmm25, 210
    vpternlogq xmm24, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm3
    vmovdqa64 xmm26, xmm9
    vpternlogq xmm3, xmm9, xmm10, 210
    vpternlogq xmm9, xmm10, xmm16, 210
    vpternlogq xmm10, xmm16, xmm22, 210
    vpternlogq xmm16, xmm22, xmm25, 210
    vpternlogq xmm22, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm1
    vmovdqa64 xmm26, xmm7
    vpternlogq xmm1, xmm7, xmm13, 210
    vpternlogq xmm7, xmm13, xmm19, 210
    vpternlogq xmm13, xmm19, xmm20, 210
    vpternlogq xmm19, xmm20, xmm25, 210
    vpternlogq xmm20, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm4
    vmovdqa64 xmm26, xmm5
    vpternlogq xmm4, xmm5, xmm11, 210
    vpternlogq xmm5, xmm11, xmm17, 210
    vpternlogq xmm11, xmm17, xmm23, 210
    vpternlogq xmm17, xmm23, xmm25, 210
    vpternlogq xmm23, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm2
    vmovdqa64 xmm26, xmm8
    vpternlogq xmm2, xmm8, xmm14, 210
    vpternlogq xmm8, xmm14, xmm15, 210
    vpternlogq xmm14, xmm15, xmm21, 210
    vpternlogq xmm15, xmm21, xmm25, 210
    vpternlogq xmm21, xmm25, xmm26, 210
    vmovq xmm30, QWORD PTR [rdx]
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm25, xmm0, xmm3
    vpternlogq xmm25, xmm1, xmm4, 150
    vpxorq xmm25, xmm25, xmm2
    vpxorq xmm26, xmm6, xmm9
    vpternlogq xmm26, xmm7, xmm5, 150
    vpxorq xmm26, xmm26, xmm8
    vpxorq xmm27, xmm12, xmm10
    vpternlogq xmm27, xmm13, xmm11, 150
    vpxorq xmm27, xmm27, xmm14
    vpxorq xmm28, xmm18, xmm16
    vpternlogq xmm28, xmm19, xmm17, 150
    vpxorq xmm28, xmm28, xmm15
    vpxorq xmm29, xmm24, xmm22
    vpternlogq xmm29, xmm20, xmm23, 150
    vpxorq xmm29, xmm29, xmm21
    vprolq xmm30, xmm26, 1
    vpxorq xmm30, xmm30, xmm29
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm3, xmm3, xmm30
    vpxorq xmm1, xmm1, xmm30
    vpxorq xmm4, xmm4, xmm30
    vpxorq xmm2, xmm2, xmm30
    vprolq xmm30, xmm27, 1
    vpxorq xmm30, xmm30, xmm25
    vpxorq xmm6, xmm6, xmm30
    vpxorq xmm9, xmm9, xmm30
    vpxorq xmm7, xmm7, xmm30
    vpxorq xmm5, xmm5, xmm30
    vpxorq xmm8, xmm8, xmm30
    vprolq xmm30, xmm28, 1
    vpxorq xmm30, xmm30, xmm26
    vpxorq xmm12, xmm12, xmm30
    vpxorq xmm10, xmm10, xmm30
    vpxorq xmm13, xmm13, xmm30
    vpxorq xmm11, xmm11, xmm30
    vpxorq xmm14, xmm14, xmm30
    vprolq xmm30, xmm29, 1
    vpxorq xmm30, xmm30, xmm27
    vpxorq xmm18, xmm18, xmm30
    vpxorq xmm16, xmm16, xmm30
    vpxorq xmm19, xmm19, xmm30
    vpxorq xmm17, xmm17, xmm30
    vpxorq xmm15, xmm15, xmm30
    vprolq xmm30, xmm25, 1
    vpxorq xmm30, xmm30, xmm28
    vpxorq xmm24, xmm24, xmm30
    vpxorq xmm22, xmm22, xmm30
    vpxorq xmm20, xmm20, xmm30
    vpxorq xmm23, xmm23, xmm30
    vpxorq xmm21, xmm21, xmm30
    vprolq xmm6, xmm6, 1
    vprolq xmm12, xmm12, 62
    vprolq xmm18, xmm18, 28
    vprolq xmm24, xmm24, 27
    vprolq xmm3, xmm3, 36
    vprolq xmm9, xmm9, 44
    vprolq xmm10, xmm10, 6
    vprolq xmm16, xmm16, 55
    vprolq xmm22, xmm22, 20
    vprolq xmm1, xmm1, 3
    vprolq xmm7, xmm7, 10
    vprolq xmm13, xmm13, 43
    vprolq xmm19, xmm19, 25
    vprolq xmm20, xmm20, 39
    vprolq xmm4, xmm4, 41
    vprolq xmm5, xmm5, 45
    vprolq xmm11, xmm11, 15
    vprolq xmm17, xmm17, 21
    vprolq xmm23, xmm23, 8
    vprolq xmm2, xmm2, 18
    vprolq xmm8, xmm8, 2
    vprolq xmm14, xmm14, 61
    vprolq xmm15, xmm15, 56
    vprolq xmm21, xmm21, 14
    vmovdqa64 xmm25, xmm0
    vmovdqa64 xmm26, xmm9
    vpternlogq xmm0, xmm9, xmm13, 210
    vpternlogq xmm9, xmm13, xmm17, 210
    vpternlogq xmm13, xmm17, xmm21, 210
    vpternlogq xmm17, xmm21, xmm25, 210
    vpternlogq xmm21, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm18
    vmovdqa64 xmm26, xmm22
    vpternlogq xmm18, xmm22, xmm1, 210
    vpternlogq xmm22, xmm1, xmm5, 210
    vpternlogq xmm1, xmm5, xmm14, 210
    vpternlogq xmm5, xmm14, xmm25, 210
    vpternlogq xmm14, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm6
    vmovdqa64 xmm26, xmm10
    vpternlogq xmm6, xmm10, xmm19, 210
    vpternlogq xmm10, xmm19, xmm23, 210
    vpternlogq xmm19, xmm23, xmm2, 210
    vpternlogq xmm23, xmm2, xmm25, 210
    vpternlogq xmm2, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm24
    vmovdqa64 xmm26, xmm3
    vpternlogq xmm24, xmm3, xmm7, 210
    vpternlogq xmm3, xmm7, xmm11, 210
    vpternlogq xmm7, xmm11, xmm15, 210
    vpternlogq xmm11, xmm15, xmm25, 210
    vpternlogq xmm15, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm12
    vmovdqa64 xmm26, xmm16
    vpternlogq xmm12, xmm16, xmm20, 210
    vpternlogq xmm16, xmm20, xmm4, 210
    vpternlogq xmm20, xmm4, xmm8, 210
    vpternlogq xmm4, xmm8, xmm25, 210
    vpternlogq xmm8, xmm25, xmm26, 210
    vmovq xmm30, QWORD PTR [rdx + 8]
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm25, xmm0, xmm18
    vpternlogq xmm25, xmm6, xmm24, 150
    vpxorq xmm25, xmm25, xmm12
    vpxorq xmm26, xmm9, xmm22
    vpternlogq xmm26, xmm10, xmm3, 150
    vpxorq xmm26, xmm26, xmm16
    vpxorq xmm27, xmm13, xmm1
    vpternlogq xmm27, xmm19, xmm7, 150
    vpxorq xmm27, xmm27, xmm20
    vpxorq xmm28, xmm17, xmm5
    vpternlogq xmm28, xmm23, xmm11, 150
    vpxorq xmm28, xmm28, xmm4
    vpxorq xmm29, xmm21, xmm14
    vpternlogq xmm29, xmm2, xmm15, 150
    vpxorq xmm29, xmm29, xmm8
    vprolq xmm30, xmm26, 1
    vpxorq xmm30, xmm30, xmm29
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm18, xmm18, xmm30
    vpxorq xmm6, xmm6, xmm30
    vpxorq xmm24, xmm24, xmm30
    vpxorq xmm12, xmm12, xmm30
    vprolq xmm30, xmm27, 1
    vpxorq xmm30, xmm30, xmm25
    vpxorq xmm9, xmm9, xmm30
    vpxorq xmm22, xmm22, xmm30
    vpxorq xmm10, xmm10, xmm30
    vpxorq xmm3, xmm3, xmm30
    vpxorq xmm16, xmm16, xmm30
    vprolq xmm30, xmm28, 1
    vpxorq xmm30, xmm30, xmm26
    vpxorq xmm13, xmm13, xmm30
    vpxorq xmm1, xmm1, xmm30
    vpxorq xmm19, xmm19, xmm30
    vpxorq xmm7, xmm7, xmm30
    vpxorq xmm20, xmm20, xmm30
    vprolq xmm30, xmm29, 1
    vpxorq xmm30, xmm30, xmm27
    vpxorq xmm17, xmm17, xmm30
    vpxorq xmm5, xmm5, xmm30
    vpxorq xmm23, xmm23, xmm30
    vpxorq xmm11, xmm11, xmm30
    vpxorq xmm4, xmm4, xmm30
    vprolq xmm30, xmm25, 1
    vpxorq xmm30, xmm30, xmm28
    vpxorq xmm21, xmm21, xmm30
    vpxorq xmm14, xmm14, xmm30
    vpxorq xmm2, xmm2, xmm30
    vpxorq xmm15, xmm15, xmm30
    vpxorq xmm8, xmm8, xmm30
    vprolq xmm9, xmm9, 1
    vprolq xmm13, xmm13, 62
    vprolq xmm17, xmm17, 28
    vprolq xmm21, xmm21, 27
    vprolq xmm18, xmm18, 36
    vprolq xmm22, xmm22, 44
    vprolq xmm1, xmm1, 6
    vprolq xmm5, xmm5, 55
    vprolq xmm14, xmm14, 20
    vprolq xmm6, xmm6, 3
    vprolq xmm10, xmm10, 10
    vprolq xmm19, xmm19, 43
    vprolq xmm23, xmm23, 25
    vprolq xmm2, xmm2, 39
    vprolq xmm24, xmm24, 41
    vprolq xmm3, xmm3, 45
    vprolq xmm7, xmm7, 15
    vprolq xmm11, xmm11, 21
    vprolq xmm15, xmm15, 8
    vprolq xmm12, xmm12, 18
    vprolq xmm16, xmm16, 2
    vprolq xmm20, xmm20, 61
    vprolq xmm4, xmm4, 56
    vprolq xmm8, xmm8, 14
    vmovdqa64 xmm25, xmm0
    vmovdqa64 xmm26, xmm22
    vpternlogq xmm0, xmm22, xmm19, 210
    vpternlogq xmm22, xmm19, xmm11, 210
    vpternlogq xmm19, xmm11, xmm8, 210
    vpternlogq xmm11, xmm8, xmm25, 210
    vpternlogq xmm8, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm17
    vmovdqa64 xmm26, xmm14
    vpternlogq xmm17, xmm14, xmm6, 210
    vpternlogq xmm14, xmm6, xmm3, 210
    vpternlogq xmm6, xmm3, xmm20, 210
    vpternlogq xmm3, xmm20, xmm25, 210
    vpternlogq xmm20, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm9
    vmovdqa64 xmm26, xmm1
    vpternlogq xmm9, xmm1, xmm23, 210
    vpternlogq xmm1, xmm23, xmm15, 210
    vpternlogq xmm23, xmm15, xmm12, 210
    vpternlogq xmm15, xmm12, xmm25, 210
    vpternlogq xmm12, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm21
    vmovdqa64 xmm26, xmm18
    vpternlogq xmm21, xmm18, xmm10, 210
    vpternlogq xmm18, xmm10, xmm7, 210
    vpternlogq xmm10, xmm7, xmm4, 210
    vpternlogq xmm7, xmm4, xmm25, 210
    vpternlogq xmm4, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm13
    vmovdqa64 xmm26, xmm5
    vpternlogq xmm13, xmm5, xmm2, 210
    vpternlogq xmm5, xmm2, xmm24, 210
    vpternlogq xmm2, xmm24, xmm16, 210
    vpternlogq xmm24, xmm16, xmm25, 210
    vpternlogq xmm16, xmm25, xmm26, 210
    vmovq xmm30, QWORD PTR [rdx + 16]
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm25, xmm0, xmm17
    vpternlogq xmm25, xmm9, xmm21, 150
    vpxorq xmm25, xmm25, xmm13
    vpxorq xmm26, xmm22, xmm14
    vpternlogq xmm26, xmm1, xmm18, 150
    vpxorq xmm26, xmm26, xmm5
    vpxorq xmm27, xmm19, xmm6
    vpternlogq xmm27, xmm23, xmm10, 150
    vpxorq xmm27, xmm27, xmm2
    vpxorq xmm28, xmm11, xmm3
    vpternlogq xmm28, xmm15, xmm7, 150
    vpxorq xmm28, xmm28, xmm24
    vpxorq xmm29, xmm8, xmm20
    vpternlogq xmm29, xmm12, xmm4, 150
    vpxorq xmm29, xmm29, xmm16
    vprolq xmm30, xmm26, 1
    vpxorq xmm30, xmm30, xmm29
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm17, xmm17, xmm30
    vpxorq xmm9, xmm9, xmm30
    vpxorq xmm21, xmm21, xmm30
    vpxorq xmm13, xmm13, xmm30
    vprolq xmm30, xmm27, 1
    vpxorq xmm30, xmm30, xmm25
    vpxorq xmm22, xmm22, xmm30
    vpxorq xmm14, xmm14, xmm30
    vpxorq xmm1, xmm1, xmm30
    vpxorq xmm18, xmm18, xmm30
    vpxorq xmm5, xmm5, xmm30
    vprolq xmm30, xmm28, 1
    vpxorq xmm30, xmm30, xmm26
    vpxorq xmm19, xmm19, xmm30
    vpxorq xmm6, xmm6, xmm30
    vpxorq xmm23, xmm23, xmm30
    vpxorq xmm10, xmm10, xmm30
    vpxorq xmm2, xmm2, xmm30
    vprolq xmm30, xmm29, 1
    vpxorq xmm30, xmm30, xmm27
    vpxorq xmm11, xmm11, xmm30
    vpxorq xmm3, xmm3, xmm30
    vpxorq xmm15, xmm15, xmm30
    vpxorq xmm7, xmm7, xmm30
    vpxorq xmm24, xmm24, xmm30
    vprolq xmm30, xmm25, 1
    vpxorq xmm30, xmm30, xmm28
    vpxorq xmm8, xmm8, xmm30
    vpxorq xmm20, xmm20, xmm30
    vpxorq xmm12, xmm12, xmm30
    vpxorq xmm4, xmm4, xmm30
    vpxorq xmm16, xmm16, xmm30
    vprolq xmm22, xmm22, 1
    vprolq xmm19, xmm19, 62
    vprolq xmm11, xmm11, 28
    vprolq xmm8, xmm8, 27
    vprolq xmm17, xmm17, 36
    vprolq xmm14, xmm14, 44
    vprolq xmm6, xmm6, 6
    vprolq xmm3, xmm3, 55
    vprolq xmm20, xmm20, 20
    vprolq xmm9, xmm9, 3
    vprolq xmm1, xmm1, 10
    vprolq xmm23, xmm23, 43
    vprolq xmm15, xmm15, 25
    vprolq xmm12, xmm12, 39
    vprolq xmm21, xmm21, 41
    vprolq xmm18, xmm18, 45
    vprolq xmm10, xmm10, 15
    vprolq xmm7, xmm7, 21
    vprolq xmm4, xmm4, 8
    vprolq xmm13, xmm13, 18
    vprolq xmm5, xmm5, 2
    vprolq xmm2, xmm2, 61
    vprolq xmm24, xmm24, 56
    vprolq xmm16, xmm16, 14
    vmovdqa64 xmm25, xmm0
    vmovdqa64 xmm26, xmm14
    vpternlogq xmm0, xmm14, xmm23, 210
    vpternlogq xmm14, xmm23, xmm7, 210
    vpternlogq xmm23, xmm7, xmm16, 210
    vpternlogq xmm7, xmm16, xmm25, 210
    vpternlogq xmm16, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm11
    vmovdqa64 xmm26, xmm20
    vpternlogq xmm11, xmm20, xmm9, 210
    vpternlogq xmm20, xmm9, xmm18, 210
    vpternlogq xmm9, xmm18, xmm2, 210
    vpternlogq xmm18, xmm2, xmm25, 210
    vpternlogq xmm2, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm22
    vmovdqa64 xmm26, xmm6
    vpternlogq xmm22, xmm6, xmm15, 210
    vpternlogq xmm6, xmm15, xmm4, 210
    vpternlogq xmm15, xmm4, xmm13, 210
    vpternlogq xmm4, xmm13, xmm25, 210
    vpternlogq xmm13, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm8
    vmovdqa64 xmm26, xmm17
    vpternlogq xmm8, xmm17, xmm1, 210
    vpternlogq xmm17, xmm1, xmm10, 210
    vpternlogq xmm1, xmm10, xmm24, 210
    vpternlogq xmm10, xmm24, xmm25, 210
    vpternlogq xmm24, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm19
    vmovdqa64 xmm26, xmm3
    vpternlogq xmm19, xmm3, xmm12, 210
    vpternlogq xmm3, xmm12, xmm21, 210
    vpternlogq xmm12, xmm21, xmm5, 210
    vpternlogq xmm21, xmm5, xmm25, 210
    vpternlogq xmm5, xmm25, xmm26, 210
    vmovq xmm30, QWORD PTR [rdx + 24]
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm25, xmm0, xmm11
    vpternlogq xmm25, xmm22, xmm8, 150
    vpxorq xmm25, xmm25, xmm19
    vpxorq xmm26, xmm14, xmm20
    vpternlogq xmm26, xmm6, xmm17, 150
    vpxorq xmm26, xmm26, xmm3
    vpxorq xmm27, xmm23, xmm9
    vpternlogq xmm27, xmm15, xmm1, 150
    vpxorq xmm27, xmm27, xmm12
    vpxorq xmm28, xmm7, xmm18
    vpternlogq xmm28, xmm4, xmm10, 150
    vpxorq xmm28, xmm28, xmm21
    vpxorq xmm29, xmm16, xmm2
    vpternlogq xmm29, xmm13, xmm24, 150
    vpxorq xmm29, xmm29, xmm5
    vprolq xmm30, xmm26, 1
    vpxorq xmm30, xmm30, xmm29
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm11, xmm11, xmm30
    vpxorq xmm22, xmm22, xmm30
    vpxorq xmm8, xmm8, xmm30
    vpxorq xmm19, xmm19, xmm30
    vprolq xmm30, xmm27, 1
    vpxorq xmm30, xmm30, xmm25
    vpxorq xmm14, xmm14, xmm30
    vpxorq xmm20, xmm20, xmm30
    vpxorq xmm6, xmm6, xmm30
    vpxorq xmm17, xmm17, xmm30
    vpxorq xmm3, xmm3, xmm30
    vprolq xmm30, xmm28, 1
    vpxorq xmm30, xmm30, xmm26
    vpxorq xmm23, xmm23, xmm30
    vpxorq xmm9, xmm9, xmm30
    vpxorq xmm15, xmm15, xmm30
    vpxorq xmm1, xmm1, xmm30
    vpxorq xmm12, xmm12, xmm30
    vprolq xmm30, xmm29, 1
    vpxorq xmm30, xmm30, xmm27
    vpxorq xmm7, xmm7, xmm30
    vpxorq xmm18, xmm18, xmm30
    vpxorq xmm4, xmm4, xmm30
    vpxorq xmm10, xmm10, xmm30
    vpxorq xmm21, xmm21, xmm30
    vprolq xmm30, xmm25, 1
    vpxorq xmm30, xmm30, xmm28
    vpxorq xmm16, xmm16, xmm30
    vpxorq xmm2, xmm2, xmm30
    vpxorq xmm13, xmm13, xmm30
    vpxorq xmm24, xmm24, xmm30
    vpxorq xmm5, xmm5, xmm30
    vprolq xmm14, xmm14, 1
    vprolq xmm23, xmm23, 62
    vprolq xmm7, xmm7, 28
    vprolq xmm16, xmm16, 27
    vprolq xmm11, xmm11, 36
    vprolq xmm20, xmm20, 44
    vprolq xmm9, xmm9, 6
    vprolq xmm18, xmm18, 55
    vprolq xmm2, xmm2, 20
    vprolq xmm22, xmm22, 3
    vprolq xmm6, xmm6, 10
    vprolq xmm15, xmm15, 43
    vprolq xmm4, xmm4, 25
    vprolq xmm13, xmm13, 39
    vprolq xmm8, xmm8, 41
    vprolq xmm17, xmm17, 45
    vprolq xmm1, xmm1, 15
    vprolq xmm10, xmm10, 21
    vprolq xmm24, xmm24, 8
    vprolq xmm19, xmm19, 18
    vprolq xmm3, xmm3, 2
    vprolq xmm12, xmm12, 61
    vprolq xmm21, xmm21, 56
    vprolq xmm5, xmm5, 14
    vmovdqa64 xmm25, xmm0
    vmovdqa64 xmm26, xmm20
    vpternlogq xmm0, xmm20, xmm15, 210
    vpternlogq xmm20, xmm15, xmm10, 210
    vpternlogq xmm15, xmm10, xmm5, 210
    vpternlogq xmm10, xmm5, xmm25, 210
    vpternlogq xmm5, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm7
    vmovdqa64 xmm26, xmm2
    vpternlogq xmm7, xmm2, xmm22, 210
    vpternlogq xmm2, xmm22, xmm17, 210
    vpternlogq xmm22, xmm17, xmm12, 210
    vpternlogq xmm17, xmm12, xmm25, 210
    vpternlogq xmm12, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm14
    vmovdqa64 xmm26, xmm9
    vpternlogq xmm14, xmm9, xmm4, 210
    vpternlogq xmm9, xmm4, xmm24, 210
    vpternlogq xmm4, xmm24, xmm19, 210
    vpternlogq xmm24, xmm19, xmm25, 210
    vpternlogq xmm19, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm16
    vmovdqa64 xmm26, xmm11
    vpternlogq xmm16, xmm11, xmm6, 210
    vpternlogq xmm11, xmm6, xmm1, 210
    vpternlogq xmm6, xmm1, xmm21, 210
    vpternlogq xmm1, xmm21, xmm25, 210
    vpternlogq xmm21, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm23
    vmovdqa64 xmm26, xmm18
    vpternlogq xmm23, xmm18, xmm13, 210
    vpternlogq xmm18, xmm13, xmm8, 210
    vpternlogq xmm13, xmm8, xmm3, 210
    vpternlogq xmm8, xmm3, xmm25, 210
    vpternlogq xmm3, xmm25, xmm26, 210
    vmovq xmm30, QWORD PTR [rdx + 32]
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm25, xmm0, xmm7
    vpternlogq xmm25, xmm14, xmm16, 150
    vpxorq xmm25, xmm25, xmm23
    vpxorq xmm26, xmm20, xmm2
    vpternlogq xmm26, xmm9, xmm11, 150
    vpxorq xmm26, xmm26, xmm18
    vpxorq xmm27, xmm15, xmm22
    vpternlogq xmm27, xmm4, xmm6, 150
    vpxorq xmm27, xmm27, xmm13
    vpxorq xmm28, xmm10, xmm17
    vpternlogq xmm28, xmm24, xmm1, 150
    vpxorq xmm28, xmm28, xmm8
    vpxorq xmm29, xmm5, xmm12
    vpternlogq xmm29, xmm19, xmm21, 150
    vpxorq xmm29, xmm29, xmm3
    vprolq xmm30, xmm26, 1
    vpxorq xmm30, xmm30, xmm29
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm7, xmm7, xmm30
    vpxorq xmm14, xmm14, xmm30
    vpxorq xmm16, xmm16, xmm30
    vpxorq xmm23, xmm23, xmm30
    vprolq xmm30, xmm27, 1
    vpxorq xmm30, xmm30, xmm25
    vpxorq xmm20, xmm20, xmm30
    vpxorq xmm2, xmm2, xmm30
    vpxorq xmm9, xmm9, xmm30
    vpxorq xmm11, xmm11, xmm30
    vpxorq xmm18, xmm18, xmm30
    vprolq xmm30, xmm28, 1
    vpxorq xmm30, xmm30, xmm26
    vpxorq xmm15, xmm15, xmm30
    vpxorq xmm22, xmm22, xmm30
    vpxorq xmm4, xmm4, xmm30
    vpxorq xmm6, xmm6, xmm30
    vpxorq xmm13, xmm13, xmm30
    vprolq xmm30, xmm29, 1
    vpxorq xmm30, xmm30, xmm27
    vpxorq xmm10, xmm10, xmm30
    vpxorq xmm17, xmm17, xmm30
    vpxorq xmm24, xmm24, xmm30
    vpxorq xmm1, xmm1, xmm30
    vpxorq xmm8, xmm8, xmm30
    vprolq xmm30, xmm25, 1
    vpxorq xmm30, xmm30, xmm28
    vpxorq xmm5, xmm5, xmm30
    vpxorq xmm12, xmm12, xmm30
    vpxorq xmm19, xmm19, xmm30
    vpxorq xmm21, xmm21, xmm30
    vpxorq xmm3, xmm3, xmm30
    vprolq xmm20, xmm20, 1
    vprolq xmm15, xmm15, 62
    vprolq xmm10, xmm10, 28
    vprolq xmm5, xmm5, 27
    vprolq xmm7, xmm7, 36
    vprolq xmm2, xmm2, 44
    vprolq xmm22, xmm22, 6
    vprolq xmm17, xmm17, 55
    vprolq xmm12, xmm12, 20
    vprolq xmm14, xmm14, 3
    vprolq xmm9, xmm9, 10
    vprolq xmm4, xmm4, 43
    vprolq xmm24, xmm24, 25
    vprolq xmm19, xmm19, 39
    vprolq xmm16, xmm16, 41
    vprolq xmm11, xmm11, 45
    vprolq xmm6, xmm6, 15
    vprolq xmm1, xmm1, 21
    vprolq xmm21, xmm21, 8
    vprolq xmm23, xmm23, 18
    vprolq xmm18, xmm18, 2
    vprolq xmm13, xmm13, 61
    vprolq xmm8, xmm8, 56
    vprolq xmm3, xmm3, 14
    vmovdqa64 xmm25, xmm0
    vmovdqa64 xmm26, xmm2
    vpternlogq xmm0, xmm2, xmm4, 210
    vpternlogq xmm2, xmm4, xmm1, 210
    vpternlogq xmm4, xmm1, xmm3, 210
    vpternlogq xmm1, xmm3, xmm25, 210
    vpternlogq xmm3, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm10
    vmovdqa64 xmm26, xmm12
    vpternlogq xmm10, xmm12, xmm14, 210
    vpternlogq xmm12, xmm14, xmm11, 210
    vpternlogq xmm14, xmm11, xmm13, 210
    vpternlogq xmm11, xmm13, xmm25, 210
    vpternlogq xmm13, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm20
    vmovdqa64 xmm26, xmm22
    vpternlogq xmm20, xmm22, xmm24, 210
    vpternlogq xmm22, xmm24, xmm21, 210
    vpternlogq xmm24, xmm21, xmm23, 210
    vpternlogq xmm21, xmm23, xmm25, 210
    vpternlogq xmm23, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm5
    vmovdqa64 xmm26, xmm7
    vpternlogq xmm5, xmm7, xmm9, 210
    vpternlogq xmm7, xmm9, xmm6, 210
    vpternlogq xmm9, xmm6, xmm8, 210
    vpternlogq xmm6, xmm8, xmm25, 210
    vpternlogq xmm8, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm15
    vmovdqa64 xmm26, xmm17
    vpternlogq xmm15, xmm17, xmm19, 210
    vpternlogq xmm17, xmm19, xmm16, 210
    vpternlogq xmm19, xmm16, xmm18, 210
    vpternlogq xmm16, xmm18, xmm25, 210
    vpternlogq xmm18, xmm25, xmm26, 210
    vmovq xmm30, QWORD PTR [rdx + 40]
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm25, xmm0, xmm10
    vpternlogq xmm25, xmm20, xmm5, 150
    vpxorq xmm25, xmm25, xmm15
    vpxorq xmm26, xmm2, xmm12
    vpternlogq xmm26, xmm22, xmm7, 150
    vpxorq xmm26, xmm26, xmm17
    vpxorq xmm27, xmm4, xmm14
    vpternlogq xmm27, xmm24, xmm9, 150
    vpxorq xmm27, xmm27, xmm19
    vpxorq xmm28, xmm1, xmm11
    vpternlogq xmm28, xmm21, xmm6, 150
    vpxorq xmm28, xmm28, xmm16
    vpxorq xmm29, xmm3, xmm13
    vpternlogq xmm29, xmm23, xmm8, 150
    vpxorq xmm29, xmm29, xmm18
    vprolq xmm30, xmm26, 1
    vpxorq xmm30, xmm30, xmm29
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm10, xmm10, xmm30
    vpxorq xmm20, xmm20, xmm30
    vpxorq xmm5, xmm5, xmm30
    vpxorq xmm15, xmm15, xmm30
    vprolq xmm30, xmm27, 1
    vpxorq xmm30, xmm30, xmm25
    vpxorq xmm2, xmm2, xmm30
    vpxorq xmm12, xmm12, xmm30
    vpxorq xmm22, xmm22, xmm30
    vpxorq xmm7, xmm7, xmm30
    vpxorq xmm17, xmm17, xmm30
    vprolq xmm30, xmm28, 1
    vpxorq xmm30, xmm30, xmm26
    vpxorq xmm4, xmm4, xmm30
    vpxorq xmm14, xmm14, xmm30
    vpxorq xmm24, xmm24, xmm30
    vpxorq xmm9, xmm9, xmm30
    vpxorq xmm19, xmm19, xmm30
    vprolq xmm30, xmm29, 1
    vpxorq xmm30, xmm30, xmm27
    vpxorq xmm1, xmm1, xmm30
    vpxorq xmm11, xmm11, xmm30
    vpxorq xmm21, xmm21, xmm30
    vpxorq xmm6, xmm6, xmm30
    vpxorq xmm16, xmm16, xmm30
    vprolq xmm30, xmm25, 1
    vpxorq xmm30, xmm30, xmm28
    vpxorq xmm3, xmm3, xmm30
    vpxorq xmm13, xmm13, xmm30
    vpxorq xmm23, xmm23, xmm30
    vpxorq xmm8, xmm8, xmm30
    vpxorq xmm18, xmm18, xmm30
    vprolq xmm2, xmm2, 1
    vprolq xmm4, xmm4, 62
    vprolq xmm1, xmm1, 28
    vprolq xmm3, xmm3, 27
    vprolq xmm10, xmm10, 36
    vprolq xmm12, xmm12, 44
    vprolq xmm14, xmm14, 6
    vprolq xmm11, xmm11, 55
    vprolq xmm13, xmm13, 20
    vprolq xmm20, xmm20, 3
    vprolq xmm22, xmm22, 10
    vprolq xmm24, xmm24, 43
    vprolq xmm21, xmm21, 25
    vprolq xmm23, xmm23, 39
    vprolq xmm5, xmm5, 41
    vprolq xmm7, xmm7, 45
    vprolq xmm9, xmm9, 15
    vprolq xmm6, xmm6, 21
    vprolq xmm8, xmm8, 8
    vprolq xmm15, xmm15, 18
    vprolq xmm17, xmm17, 2
    vprolq xmm19, xmm19, 61
    vprolq xmm16, xmm16, 56
    vprolq xmm18, xmm18, 14
    vmovdqa64 xmm25, xmm0
    vmovdqa64 xmm26, xmm12
    vpternlogq xmm0, xmm12, xmm24, 210
    vpternlogq xmm12, xmm24, xmm6, 210
    vpternlogq xmm24, xmm6, xmm18, 210
    vpternlogq xmm6, xmm18, xmm25, 210
    vpternlogq xmm18, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm1
    vmovdqa64 xmm26, xmm13
    vpternlogq xmm1, xmm13, xmm20, 210
    vpternlogq xmm13, xmm20, xmm7, 210
    vpternlogq xmm20, xmm7, xmm19, 210
    vpternlogq xmm7, xmm19, xmm25, 210
    vpternlogq xmm19, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm2
    vmovdqa64 xmm26, xmm14
    vpternlogq xmm2, xmm14, xmm21, 210
    vpternlogq xmm14, xmm21, xmm8, 210
    vpternlogq xmm21, xmm8, xmm15, 210
    vpternlogq xmm8, xmm15, xmm25, 210
    vpternlogq xmm15, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm3
    vmovdqa64 xmm26, xmm10
    vpternlogq xmm3, xmm10, xmm22, 210
    vpternlogq xmm10, xmm22, xmm9, 210
    vpternlogq xmm22, xmm9, xmm16, 210
    vpternlogq xmm9, xmm16, xmm25, 210
    vpternlogq xmm16, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm4
    vmovdqa64 xmm26, xmm11
    vpternlogq xmm4, xmm11, xmm23, 210
    vpternlogq xmm11, xmm23, xmm5, 210
    vpternlogq xmm23, xmm5, xmm17, 210
    vpternlogq xmm5, xmm17, xmm25, 210
    vpternlogq xmm17, xmm25, xmm26, 210
    vmovq xmm30, QWORD PTR [rdx + 48]
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm25, xmm0, xmm1
    vpternlogq xmm25, xmm2, xmm3, 150
    vpxorq xmm25, xmm25, xmm4
    vpxorq xmm26, xmm12, xmm13
    vpternlogq xmm26, xmm14, xmm10, 150
    vpxorq xmm26, xmm26, xmm11
    vpxorq xmm27, xmm24, xmm20
    vpternlogq xmm27, xmm21, xmm22, 150
    vpxorq xmm27, xmm27, xmm23
    vpxorq xmm28, xmm6, xmm7
    vpternlogq xmm28, xmm8, xmm9, 150
    vpxorq xmm28, xmm28, xmm5
    vpxorq xmm29, xmm18, xmm19
    vpternlogq xmm29, xmm15, xmm16, 150
    vpxorq xmm29, xmm29, xmm17
    vprolq xmm30, xmm26, 1
    vpxorq xmm30, xmm30, xmm29
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm1, xmm1, xmm30
    vpxorq xmm2, xmm2, xmm30
    vpxorq xmm3, xmm3, xmm30
    vpxorq xmm4, xmm4, xmm30
    vprolq xmm30, xmm27, 1
    vpxorq xmm30, xmm30, xmm25
    vpxorq xmm12, xmm12, xmm30
    vpxorq xmm13, xmm13, xmm30
    vpxorq xmm14, xmm14, xmm30
    vpxorq xmm10, xmm10, xmm30
    vpxorq xmm11, xmm11, xmm30
    vprolq xmm30, xmm28, 1
    vpxorq xmm30, xmm30, xmm26
    vpxorq xmm24, xmm24, xmm30
    vpxorq xmm20, xmm20, xmm30
    vpxorq xmm21, xmm21, xmm30
    vpxorq xmm22, xmm22, xmm30
    vpxorq xmm23, xmm23, xmm30
    vprolq xmm30, xmm29, 1
    vpxorq xmm30, xmm30, xmm27
    vpxorq xmm6, xmm6, xmm30
    vpxorq xmm7, xmm7, xmm30
    vpxorq xmm8, xmm8, xmm30
    vpxorq xmm9, xmm9, xmm30
    vpxorq xmm5, xmm5, xmm30
    vprolq xmm30, xmm25, 1
    vpxorq xmm30, xmm30, xmm28
    vpxorq xmm18, xmm18, xmm30
    vpxorq xmm19, xmm19, xmm30
    vpxorq xmm15, xmm15, xmm30
    vpxorq xmm16, xmm16, xmm30
    vpxorq xmm17, xmm17, xmm30
    vprolq xmm12, xmm12, 1
    vprolq xmm24, xmm24, 62
    vprolq xmm6, xmm6, 28
    vprolq xmm18, xmm18, 27
    vprolq xmm1, xmm1, 36
    vprolq xmm13, xmm13, 44
    vprolq xmm20, xmm20, 6
    vprolq xmm7, xmm7, 55
    vprolq xmm19, xmm19, 20
    vprolq xmm2, xmm2, 3
    vprolq xmm14, xmm14, 10
    vprolq xmm21, xmm21, 43
    vprolq xmm8, xmm8, 25
    vprolq xmm15, xmm15, 39
    vprolq xmm3, xmm3, 41
    vprolq xmm10, xmm10, 45
    vprolq xmm22, xmm22, 15
    vprolq xmm9, xmm9, 21
    vprolq xmm16, xmm16, 8
    vprolq xmm4, xmm4, 18
    vprolq xmm11, xmm11, 2
    vprolq xmm23, xmm23, 61
    vprolq xmm5, xmm5, 56
    vprolq xmm17, xmm17, 14
    vmovdqa64 xmm25, xmm0
    vmovdqa64 xmm26, xmm13
    vpternlogq xmm0, xmm13, xmm21, 210
    vpternlogq xmm13, xmm21, xmm9, 210
    vpternlogq xmm21, xmm9, xmm17, 210
    vpternlogq xmm9, xmm17, xmm25, 210
    vpternlogq xmm17, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm6
    vmovdqa64 xmm26, xmm19
    vpternlogq xmm6, xmm19, xmm2, 210
    vpternlogq xmm19, xmm2, xmm10, 210
    vpternlogq xmm2, xmm10, xmm23, 210
    vpternlogq xmm10, xmm23, xmm25, 210
    vpternlogq xmm23, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm12
    vmovdqa64 xmm26, xmm20
    vpternlogq xmm12, xmm20, xmm8, 210
    vpternlogq xmm20, xmm8, xmm16, 210
    vpternlogq xmm8, xmm16, xmm4, 210
    vpternlogq xmm16, xmm4, xmm25, 210
    vpternlogq xmm4, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm18
    vmovdqa64 xmm26, xmm1
    vpternlogq xmm18, xmm1, xmm14, 210
    vpternlogq xmm1, xmm14, xmm22, 210
    vpternlogq xmm14, xmm22, xmm5, 210
    vpternlogq xmm22, xmm5, xmm25, 210
    vpternlogq xmm5, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm24
    vmovdqa64 xmm26, xmm7
    vpternlogq xmm24, xmm7, xmm15, 210
    vpternlogq xmm7, xmm15, xmm3, 210
    vpternlogq xmm15, xmm3, xmm11, 210
    vpternlogq xmm3, xmm11, xmm25, 210
    vpternlogq xmm11, xmm25, xmm26, 210
    vmovq xmm30, QWORD PTR [rdx + 56]
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm25, xmm0, xmm6
    vpternlogq xmm25, xmm12, xmm18, 150
    vpxorq xmm25, xmm25, xmm24
    vpxorq xmm26, xmm13, xmm19
    vpternlogq xmm26, xmm20, xmm1, 150
    vpxorq xmm26, xmm26, xmm7
    vpxorq xmm27, xmm21, xmm2
    vpternlogq xmm27, xmm8, xmm14, 150
    vpxorq xmm27, xmm27, xmm15
    vpxorq xmm28, xmm9, xmm10
    vpternlogq xmm28, xmm16, xmm22, 150
    vpxorq xmm28, xmm28, xmm3
    vpxorq xmm29, xmm17, xmm23
    vpternlogq xmm29, xmm4, xmm5, 150
    vpxorq xmm29, xmm29, xmm11
    vprolq xmm30, xmm26, 1
    vpxorq xmm30, xmm30, xmm29
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm6, xmm6, xmm30
    vpxorq xmm12, xmm12, xmm30
    vpxorq xmm18, xmm18, xmm30
    vpxorq xmm24, xmm24, xmm30
    vprolq xmm30, xmm27, 1
    vpxorq xmm30, xmm30, xmm25
    vpxorq xmm13, xmm13, xmm30
    vpxorq xmm19, xmm19, xmm30
    vpxorq xmm20, xmm20, xmm30
    vpxorq xmm1, xmm1, xmm30
    vpxorq xmm7, xmm7, xmm30
    vprolq xmm30, xmm28, 1
    vpxorq xmm30, xmm30, xmm26
    vpxorq xmm21, xmm21, xmm30
    vpxorq xmm2, xmm2, xmm30
    vpxorq xmm8, xmm8, xmm30
    vpxorq xmm14, xmm14, xmm30
    vpxorq xmm15, xmm15, xmm30
    vprolq xmm30, xmm29, 1
    vpxorq xmm30, xmm30, xmm27
    vpxorq xmm9, xmm9, xmm30
    vpxorq xmm10, xmm10, xmm30
    vpxorq xmm16, xmm16, xmm30
    vpxorq xmm22, xmm22, xmm30
    vpxorq xmm3, xmm3, xmm30
    vprolq xmm30, xmm25, 1
    vpxorq xmm30, xmm30, xmm28
    vpxorq xmm17, xmm17, xmm30
    vpxorq xmm23, xmm23, xmm30
    vpxorq xmm4, xmm4, xmm30
    vpxorq xmm5, xmm5, xmm30
    vpxorq xmm11, xmm11, xmm30
    vprolq xmm13, xmm13, 1
    vprolq xmm21, xmm21, 62
    vprolq xmm9, xmm9, 28
    vprolq xmm17, xmm17, 27
    vprolq xmm6, xmm6, 36
    vprolq xmm19, xmm19, 44
    vprolq xmm2, xmm2, 6
    vprolq xmm10, xmm10, 55
    vprolq xmm23, xmm23, 20
    vprolq xmm12, xmm12, 3
    vprolq xmm20, xmm20, 10
    vprolq xmm8, xmm8, 43
    vprolq xmm16, xmm16, 25
    vprolq xmm4, xmm4, 39
    vprolq xmm18, xmm18, 41
    vprolq xmm1, xmm1, 45
    vprolq xmm14, xmm14, 15
    vprolq xmm22, xmm22, 21
    vprolq xmm5, xmm5, 8
    vprolq xmm24, xmm24, 18
    vprolq xmm7, xmm7, 2
    vprolq xmm15, xmm15, 61
    vprolq xmm3, xmm3, 56
    vprolq xmm11, xmm11, 14
    vmovdqa64 xmm25, xmm0
    vmovdqa64 xmm26, xmm19
    vpternlogq xmm0, xmm19, xmm8, 210
    vpternlogq xmm19, xmm8, xmm22, 210
    vpternlogq xmm8, xmm22, xmm11, 210
    vpternlogq xmm22, xmm11, xmm25, 210
    vpternlogq xmm11, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm9
    vmovdqa64 xmm26, xmm23
    vpternlogq xmm9, xmm23, xmm12, 210
    vpternlogq xmm23, xmm12, xmm1, 210
    vpternlogq xmm12, xmm1, xmm15, 210
    vpternlogq xmm1, xmm15, xmm25, 210
    vpternlogq xmm15, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm13
    vmovdqa64 xmm26, xmm2
    vpternlogq xmm13, xmm2, xmm16, 210
    vpternlogq xmm2, xmm16, xmm5, 210
    vpternlogq xmm16, xmm5, xmm24, 210
    vpternlogq xmm5, xmm24, xmm25, 210
    vpternlogq xmm24, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm17
    vmovdqa64 xmm26, xmm6
    vpternlogq xmm17, xmm6, xmm20, 210
    vpternlogq xmm6, xmm20, xmm14, 210
    vpternlogq xmm20, xmm14, xmm3, 210
    vpternlogq xmm14, xmm3, xmm25, 210
    vpternlogq xmm3, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm21
    vmovdqa64 xmm26, xmm10
    vpternlogq xmm21, xmm10, xmm4, 210
    vpternlogq xmm10, xmm4, xmm18, 210
    vpternlogq xmm4, xmm18, xmm7, 210
    vpternlogq xmm18, xmm7, xmm25, 210
    vpternlogq xmm7, xmm25, xmm26, 210
    vmovq xmm30, QWORD PTR [rdx + 64]
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm25, xmm0, xmm9
    vpternlogq xmm25, xmm13, xmm17, 150
    vpxorq xmm25, xmm25, xmm21
    vpxorq xmm26, xmm19, xmm23
    vpternlogq xmm26, xmm2, xmm6, 150
    vpxorq xmm26, xmm26, xmm10
    vpxorq xmm27, xmm8, xmm12
    vpternlogq xmm27, xmm16, xmm20, 150
    vpxorq xmm27, xmm27, xmm4
    vpxorq xmm28, xmm22, xmm1
    vpternlogq xmm28, xmm5, xmm14, 150
    vpxorq xmm28, xmm28, xmm18
    vpxorq xmm29, xmm11, xmm15
    vpternlogq xmm29, xmm24, xmm3, 150
    vpxorq xmm29, xmm29, xmm7
    vprolq xmm30, xmm26, 1
    vpxorq xmm30, xmm30, xmm29
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm9, xmm9, xmm30
    vpxorq xmm13, xmm13, xmm30
    vpxorq xmm17, xmm17, xmm30
    vpxorq xmm21, xmm21, xmm30
    vprolq xmm30, xmm27, 1
    vpxorq xmm30, xmm30, xmm25
    vpxorq xmm19, xmm19, xmm30
    vpxorq xmm23, xmm23, xmm30
    vpxorq xmm2, xmm2, xmm30
    vpxorq xmm6, xmm6, xmm30
    vpxorq xmm10, xmm10, xmm30
    vprolq xmm30, xmm28, 1
    vpxorq xmm30, xmm30, xmm26
    vpxorq xmm8, xmm8, xmm30
    vpxorq xmm12, xmm12, xmm30
    vpxorq xmm16, xmm16, xmm30
    vpxorq xmm20, xmm20, xmm30
    vpxorq xmm4, xmm4, xmm30
    vprolq xmm30, xmm29, 1
    vpxorq xmm30, xmm30, xmm27
    vpxorq xmm22, xmm22, xmm30
    vpxorq xmm1, xmm1, xmm30
    vpxorq xmm5, xmm5, xmm30
    vpxorq xmm14, xmm14, xmm30
    vpxorq xmm18, xmm18, xmm30
    vprolq xmm30, xmm25, 1
    vpxorq xmm30, xmm30, xmm28
    vpxorq xmm11, xmm11, xmm30
    vpxorq xmm15, xmm15, xmm30
    vpxorq xmm24, xmm24, xmm30
    vpxorq xmm3, xmm3, xmm30
    vpxorq xmm7, xmm7, xmm30
    vprolq xmm19, xmm19, 1
    vprolq xmm8, xmm8, 62
    vprolq xmm22, xmm22, 28
    vprolq xmm11, xmm11, 27
    vprolq xmm9, xmm9, 36
    vprolq xmm23, xmm23, 44
    vprolq xmm12, xmm12, 6
    vprolq xmm1, xmm1, 55
    vprolq xmm15, xmm15, 20
    vprolq xmm13, xmm13, 3
    vprolq xmm2, xmm2, 10
    vprolq xmm16, xmm16, 43
    vprolq xmm5, xmm5, 25
    vprolq xmm24, xmm24, 39
    vprolq xmm17, xmm17, 41
    vprolq xmm6, xmm6, 45
    vprolq xmm20, xmm20, 15
    vprolq xmm14, xmm14, 21
    vprolq xmm3, xmm3, 8
    vprolq xmm21, xmm21, 18
    vprolq xmm10, xmm10, 2
    vprolq xmm4, xmm4, 61
    vprolq xmm18, xmm18, 56
    vprolq xmm7, xmm7, 14
    vmovdqa64 xmm25, xmm0
    vmovdqa64 xmm26, xmm23
    vpternlogq xmm0, xmm23, xmm16, 210
    vpternlogq xmm23, xmm16, xmm14, 210
    vpternlogq xmm16, xmm14, xmm7, 210
    vpternlogq xmm14, xmm7, xmm25, 210
    vpternlogq xmm7, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm22
    vmovdqa64 xmm26, xmm15
    vpternlogq xmm22, xmm15, xmm13, 210
    vpternlogq xmm15, xmm13, xmm6, 210
    vpternlogq xmm13, xmm6, xmm4, 210
    vpternlogq xmm6, xmm4, xmm25, 210
    vpternlogq xmm4, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm19
    vmovdqa64 xmm26, xmm12
    vpternlogq xmm19, xmm12, xmm5, 210
    vpternlogq xmm12, xmm5, xmm3, 210
    vpternlogq xmm5, xmm3, xmm21, 210
    vpternlogq xmm3, xmm21, xmm25, 210
    vpternlogq xmm21, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm11
    vmovdqa64 xmm26, xmm9
    vpternlogq xmm11, xmm9, xmm2, 210
    vpternlogq xmm9, xmm2, xmm20, 210
    vpternlogq xmm2, xmm20, xmm18, 210
    vpternlogq xmm20, xmm18, xmm25, 210
    vpternlogq xmm18, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm8
    vmovdqa64 xmm26, xmm1
    vpternlogq xmm8, xmm1, xmm24, 210
    vpternlogq xmm1, xmm24, xmm17, 210
    vpternlogq xmm24, xmm17, xmm10, 210
    vpternlogq xmm17, xmm10, xmm25, 210
    vpternlogq xmm10, xmm25, xmm26, 210
    vmovq xmm30, QWORD PTR [rdx + 72]
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm25, xmm0, xmm22
    vpternlogq xmm25, xmm19, xmm11, 150
    vpxorq xmm25, xmm25, xmm8
    vpxorq xmm26, xmm23, xmm15
    vpternlogq xmm26, xmm12, xmm9, 150
    vpxorq xmm26, xmm26, xmm1
    vpxorq xmm27, xmm16, xmm13
    vpternlogq xmm27, xmm5, xmm2, 150
    vpxorq xmm27, xmm27, xmm24
    vpxorq xmm28, xmm14, xmm6
    vpternlogq xmm28, xmm3, xmm20, 150
    vpxorq xmm28, xmm28, xmm17
    vpxorq xmm29, xmm7, xmm4
    vpternlogq xmm29, xmm21, xmm18, 150
    vpxorq xmm29, xmm29, xmm10
    vprolq xmm30, xmm26, 1
    vpxorq xmm30, xmm30, xmm29
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm22, xmm22, xmm30
    vpxorq xmm19, xmm19, xmm30
    vpxorq xmm11, xmm11, xmm30
    vpxorq xmm8, xmm8, xmm30
    vprolq xmm30, xmm27, 1
    vpxorq xmm30, xmm30, xmm25
    vpxorq xmm23, xmm23, xmm30
    vpxorq xmm15, xmm15, xmm30
    vpxorq xmm12, xmm12, xmm30
    vpxorq xmm9, xmm9, xmm30
    vpxorq xmm1, xmm1, xmm30
    vprolq xmm30, xmm28, 1
    vpxorq xmm30, xmm30, xmm26
    vpxorq xmm16, xmm16, xmm30
    vpxorq xmm13, xmm13, xmm30
    vpxorq xmm5, xmm5, xmm30
    vpxorq xmm2, xmm2, xmm30
    vpxorq xmm24, xmm24, xmm30
    vprolq xmm30, xmm29, 1
    vpxorq xmm30, xmm30, xmm27
    vpxorq xmm14, xmm14, xmm30
    vpxorq xmm6, xmm6, xmm30
    vpxorq xmm3, xmm3, xmm30
    vpxorq xmm20, xmm20, xmm30
    vpxorq xmm17, xmm17, xmm30
    vprolq xmm30, xmm25, 1
    vpxorq xmm30, xmm30, xmm28
    vpxorq xmm7, xmm7, xmm30
    vpxorq xmm4, xmm4, xmm30
    vpxorq xmm21, xmm21, xmm30
    vpxorq xmm18, xmm18, xmm30
    vpxorq xmm10, xmm10, xmm30
    vprolq xmm23, xmm23, 1
    vprolq xmm16, xmm16, 62
    vprolq xmm14, xmm14, 28
    vprolq xmm7, xmm7, 27
    vprolq xmm22, xmm22, 36
    vprolq xmm15, xmm15, 44
    vprolq xmm13, xmm13, 6
    vprolq xmm6, xmm6, 55
    vprolq xmm4, xmm4, 20
    vprolq xmm19, xmm19, 3
    vprolq xmm12, xmm12, 10
    vprolq xmm5, xmm5, 43
    vprolq xmm3, xmm3, 25
    vprolq xmm21, xmm21, 39
    vprolq xmm11, xmm11, 41
    vprolq xmm9, xmm9, 45
    vprolq xmm2, xmm2, 15
    vprolq xmm20, xmm20, 21
    vprolq xmm18, xmm18, 8
    vprolq xmm8, xmm8, 18
    vprolq xmm1, xmm1, 2
    vprolq xmm24, xmm24, 61
    vprolq xmm17, xmm17, 56
    vprolq xmm10, xmm10, 14
    vmovdqa64 xmm25, xmm0
    vmovdqa64 xmm26, xmm15
    vpternlogq xmm0, xmm15, xmm5, 210
    vpternlogq xmm15, xmm5, xmm20, 210
    vpternlogq xmm5, xmm20, xmm10, 210
    vpternlogq xmm20, xmm10, xmm25, 210
    vpternlogq xmm10, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm14
    vmovdqa64 xmm26, xmm4
    vpternlogq xmm14, xmm4, xmm19, 210
    vpternlogq xmm4, xmm19, xmm9, 210
    vpternlogq xmm19, xmm9, xmm24, 210
    vpternlogq xmm9, xmm24, xmm25, 210
    vpternlogq xmm24, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm23
    vmovdqa64 xmm26, xmm13
    vpternlogq xmm23, xmm13, xmm3, 210
    vpternlogq xmm13, xmm3, xmm18, 210
    vpternlogq xmm3, xmm18, xmm8, 210
    vpternlogq xmm18, xmm8, xmm25, 210
    vpternlogq xmm8, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm7
    vmovdqa64 xmm26, xmm22
    vpternlogq xmm7, xmm22, xmm12, 210
    vpternlogq xmm22, xmm12, xmm2, 210
    vpternlogq xmm12, xmm2, xmm17, 210
    vpternlogq xmm2, xmm17, xmm25, 210
    vpternlogq xmm17, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm16
    vmovdqa64 xmm26, xmm6
    vpternlogq xmm16, xmm6, xmm21, 210
    vpternlogq xmm6, xmm21, xmm11, 210
    vpternlogq xmm21, xmm11, xmm1, 210
    vpternlogq xmm11, xmm1, xmm25, 210
    vpternlogq xmm1, xmm25, xmm26, 210
    vmovq xmm30, QWORD PTR [rdx + 80]
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm25, xmm0, xmm14
    vpternlogq xmm25, xmm23, xmm7, 150
    vpxorq xmm25, xmm25, xmm16
    vpxorq xmm26, xmm15, xmm4
    vpternlogq xmm26, xmm13, xmm22, 150
    vpxorq xmm26, xmm26, xmm6
    vpxorq xmm27, xmm5, xmm19
    vpternlogq xmm27, xmm3, xmm12, 150
    vpxorq xmm27, xmm27, xmm21
    vpxorq xmm28, xmm20, xmm9
    vpternlogq xmm28, xmm18, xmm2, 150
    vpxorq xmm28, xmm28, xmm11
    vpxorq xmm29, xmm10, xmm24
    vpternlogq xmm29, xmm8, xmm17, 150
    vpxorq xmm29, xmm29, xmm1
    vprolq xmm30, xmm26, 1
    vpxorq xmm30, xmm30, xmm29
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm14, xmm14, xmm30
    vpxorq xmm23, xmm23, xmm30
    vpxorq xmm7, xmm7, xmm30
    vpxorq xmm16, xmm16, xmm30
    vprolq xmm30, xmm27, 1
    vpxorq xmm30, xmm30, xmm25
    vpxorq xmm15, xmm15, xmm30
    vpxorq xmm4, xmm4, xmm30
    vpxorq xmm13, xmm13, xmm30
    vpxorq xmm22, xmm22, xmm30
    vpxorq xmm6, xmm6, xmm30
    vprolq xmm30, xmm28, 1
    vpxorq xmm30, xmm30, xmm26
    vpxorq xmm5, xmm5, xmm30
    vpxorq xmm19, xmm19, xmm30
    vpxorq xmm3, xmm3, xmm30
    vpxorq xmm12, xmm12, xmm30
    vpxorq xmm21, xmm21, xmm30
    vprolq xmm30, xmm29, 1
    vpxorq xmm30, xmm30, xmm27
    vpxorq xmm20, xmm20, xmm30
    vpxorq xmm9, xmm9, xmm30
    vpxorq xmm18, xmm18, xmm30
    vpxorq xmm2, xmm2, xmm30
    vpxorq xmm11, xmm11, xmm30
    vprolq xmm30, xmm25, 1
    vpxorq xmm30, xmm30, xmm28
    vpxorq xmm10, xmm10, xmm30
    vpxorq xmm24, xmm24, xmm30
    vpxorq xmm8, xmm8, xmm30
    vpxorq xmm17, xmm17, xmm30
    vpxorq xmm1, xmm1, xmm30
    vprolq xmm15, xmm15, 1
    vprolq xmm5, xmm5, 62
    vprolq xmm20, xmm20, 28
    vprolq xmm10, xmm10, 27
    vprolq xmm14, xmm14, 36
    vprolq xmm4, xmm4, 44
    vprolq xmm19, xmm19, 6
    vprolq xmm9, xmm9, 55
    vprolq xmm24, xmm24, 20
    vprolq xmm23, xmm23, 3
    vprolq xmm13, xmm13, 10
    vprolq xmm3, xmm3, 43
    vprolq xmm18, xmm18, 25
    vprolq xmm8, xmm8, 39
    vprolq xmm7, xmm7, 41
    vprolq xmm22, xmm22, 45
    vprolq xmm12, xmm12, 15
    vprolq xmm2, xmm2, 21
    vprolq xmm17, xmm17, 8
    vprolq xmm16, xmm16, 18
    vprolq xmm6, xmm6, 2
    vprolq xmm21, xmm21, 61
    vprolq xmm11, xmm11, 56
    vprolq xmm1, xmm1, 14
    vmovdqa64 xmm25, xmm0
    vmovdqa64 xmm26, xmm4
    vpternlogq xmm0, xmm4, xmm3, 210
    vpternlogq xmm4, xmm3, xmm2, 210
    vpternlogq xmm3, xmm2, xmm1, 210
    vpternlogq xmm2, xmm1, xmm25, 210
    vpternlogq xmm1, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm20
    vmovdqa64 xmm26, xmm24
    vpternlogq xmm20, xmm24, xmm23, 210
    vpternlogq xmm24, xmm23, xmm22, 210
    vpternlogq xmm23, xmm22, xmm21, 210
    vpternlogq xmm22, xmm21, xmm25, 210
    vpternlogq xmm21, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm15
    vmovdqa64 xmm26, xmm19
    vpternlogq xmm15, xmm19, xmm18, 210
    vpternlogq xmm19, xmm18, xmm17, 210
    vpternlogq xmm18, xmm17, xmm16, 210
    vpternlogq xmm17, xmm16, xmm25, 210
    vpternlogq xmm16, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm10
    vmovdqa64 xmm26, xmm14
    vpternlogq xmm10, xmm14, xmm13, 210
    vpternlogq xmm14, xmm13, xmm12, 210
    vpternlogq xmm13, xmm12, xmm11, 210
    vpternlogq xmm12, xmm11, xmm25, 210
    vpternlogq xmm11, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm5
    vmovdqa64 xmm26, xmm9
    vpternlogq xmm5, xmm9, xmm8, 210
    vpternlogq xmm9, xmm8, xmm7, 210
    vpternlogq xmm8, xmm7, xmm6, 210
    vpternlogq xmm7, xmm6, xmm25, 210
    vpternlogq xmm6, xmm25, xmm26, 210
    vmovq xmm30, QWORD PTR [rdx + 88]
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm25, xmm0, xmm20
    vpternlogq xmm25, xmm15, xmm10, 150
    vpxorq xmm25, xmm25, xmm5
    vpxorq xmm26, xmm4, xmm24
    vpternlogq xmm26, xmm19, xmm14, 150
    vpxorq xmm26, xmm26, xmm9
    vpxorq xmm27, xmm3, xmm23
    vpternlogq xmm27, xmm18, xmm13, 150
    vpxorq xmm27, xmm27, xmm8
    vpxorq xmm28, xmm2, xmm22
    vpternlogq xmm28, xmm17, xmm12, 150
    vpxorq xmm28, xmm28, xmm7
    vpxorq xmm29, xmm1, xmm21
    vpternlogq xmm29, xmm16, xmm11, 150
    vpxorq xmm29, xmm29, xmm6
    vprolq xmm30, xmm26, 1
    vpxorq xmm30, xmm30, xmm29
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm20, xmm20, xmm30
    vpxorq xmm15, xmm15, xmm30
    vpxorq xmm10, xmm10, xmm30
    vpxorq xmm5, xmm5, xmm30
    vprolq xmm30, xmm27, 1
    vpxorq xmm30, xmm30, xmm25
    vpxorq xmm4, xmm4, xmm30
    vpxorq xmm24, xmm24, xmm30
    vpxorq xmm19, xmm19, xmm30
    vpxorq xmm14, xmm14, xmm30
    vpxorq xmm9, xmm9, xmm30
    vprolq xmm30, xmm28, 1
    vpxorq xmm30, xmm30, xmm26
    vpxorq xmm3, xmm3, xmm30
    vpxorq xmm23, xmm23, xmm30
    vpxorq xmm18, xmm18, xmm30
    vpxorq xmm13, xmm13, xmm30
    vpxorq xmm8, xmm8, xmm30
    vprolq xmm30, xmm29, 1
    vpxorq xmm30, xmm30, xmm27
    vpxorq xmm2, xmm2, xmm30
    vpxorq xmm22, xmm22, xmm30
    vpxorq xmm17, xmm17, xmm30
    vpxorq xmm12, xmm12, xmm30
    vpxorq xmm7, xmm7, xmm30
    vprolq xmm30, xmm25, 1
    vpxorq xmm30, xmm30, xmm28
    vpxorq xmm1, xmm1, xmm30
    vpxorq xmm21, xmm21, xmm30
    vpxorq xmm16, xmm16, xmm30
    vpxorq xmm11, xmm11, xmm30
    vpxorq xmm6, xmm6, xmm30
    vprolq xmm4, xmm4, 1
    vprolq xmm3, xmm3, 62
    vprolq xmm2, xmm2, 28
    vprolq xmm1, xmm1, 27
    vprolq xmm20, xmm20, 36
    vprolq xmm24, xmm24, 44
    vprolq xmm23, xmm23, 6
    vprolq xmm22, xmm22, 55
    vprolq xmm21, xmm21, 20
    vprolq xmm15, xmm15, 3
    vprolq xmm19, xmm19, 10
    vprolq xmm18, xmm18, 43
    vprolq xmm17, xmm17, 25
    vprolq xmm16, xmm16, 39
    vprolq xmm10, xmm10, 41
    vprolq xmm14, xmm14, 45
    vprolq xmm13, xmm13, 15
    vprolq xmm12, xmm12, 21
    vprolq xmm11, xmm11, 8
    vprolq xmm5, xmm5, 18
    vprolq xmm9, xmm9, 2
    vprolq xmm8, xmm8, 61
    vprolq xmm7, xmm7, 56
    vprolq xmm6, xmm6, 14
    vmovdqa64 xmm25, xmm0
    vmovdqa64 xmm26, xmm24
    vpternlogq xmm0, xmm24, xmm18, 210
    vpternlogq xmm24, xmm18, xmm12, 210
    vpternlogq xmm18, xmm12, xmm6, 210
    vpternlogq xmm12, xmm6, xmm25, 210
    vpternlogq xmm6, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm2
    vmovdqa64 xmm26, xmm21
    vpternlogq xmm2, xmm21, xmm15, 210
    vpternlogq xmm21, xmm15, xmm14, 210
    vpternlogq xmm15, xmm14, xmm8, 210
    vpternlogq xmm14, xmm8, xmm25, 210
    vpternlogq xmm8, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm4
    vmovdqa64 xmm26, xmm23
    vpternlogq xmm4, xmm23, xmm17, 210
    vpternlogq xmm23, xmm17, xmm11, 210
    vpternlogq xmm17, xmm11, xmm5, 210
    vpternlogq xmm11, xmm5, xmm25, 210
    vpternlogq xmm5, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm1
    vmovdqa64 xmm26, xmm20
    vpternlogq xmm1, xmm20, xmm19, 210
    vpternlogq xmm20, xmm19, xmm13, 210
    vpternlogq xmm19, xmm13, xmm7, 210
    vpternlogq xmm13, xmm7, xmm25, 210
    vpternlogq xmm7, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm3
    vmovdqa64 xmm26, xmm22
    vpternlogq xmm3, xmm22, xmm16, 210
    vpternlogq xmm22, xmm16, xmm10, 210
    vpternlogq xmm16, xmm10, xmm9, 210
    vpternlogq xmm10, xmm9, xmm25, 210
    vpternlogq xmm9, xmm25, xmm26, 210
    vmovq xmm30, QWORD PTR [rdx + 96]
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm25, xmm0, xmm2
    vpternlogq xmm25, xmm4, xmm1, 150
    vpxorq xmm25, xmm25, xmm3
    vpxorq xmm26, xmm24, xmm21
    vpternlogq xmm26, xmm23, xmm20, 150
    vpxorq xmm26, xmm26, xmm22
    vpxorq xmm27, xmm18, xmm15
    vpternlogq xmm27, xmm17, xmm19, 150
    vpxorq xmm27, xmm27, xmm16
    vpxorq xmm28, xmm12, xmm14
    vpternlogq xmm28, xmm11, xmm13, 150
    vpxorq xmm28, xmm28, xmm10
    vpxorq xmm29, xmm6, xmm8
    vpternlogq xmm29, xmm5, xmm7, 150
    vpxorq xmm29, xmm29, xmm9
    vprolq xmm30, xmm26, 1
    vpxorq xmm30, xmm30, xmm29
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm2, xmm2, xmm30
    vpxorq xmm4, xmm4, xmm30
    vpxorq xmm1, xmm1, xmm30
    vpxorq xmm3, xmm3, xmm30
    vprolq xmm30, xmm27, 1
    vpxorq xmm30, xmm30, xmm25
    vpxorq xmm24, xmm24, xmm30
    vpxorq xmm21, xmm21, xmm30
    vpxorq xmm23, xmm23, xmm30
    vpxorq xmm20, xmm20, xmm30
    vpxorq xmm22, xmm22, xmm30
    vprolq xmm30, xmm28, 1
    vpxorq xmm30, xmm30, xmm26
    vpxorq xmm18, xmm18, xmm30
    vpxorq xmm15, xmm15, xmm30
    vpxorq xmm17, xmm17, xmm30
    vpxorq xmm19, xmm19, xmm30
    vpxorq xmm16, xmm16, xmm30
    vprolq xmm30, xmm29, 1
    vpxorq xmm30, xmm30, xmm27
    vpxorq xmm12, xmm12, xmm30
    vpxorq xmm14, xmm14, xmm30
    vpxorq xmm11, xmm11, xmm30
    vpxorq xmm13, xmm13, xmm30
    vpxorq xmm10, xmm10, xmm30
    vprolq xmm30, xmm25, 1
    vpxorq xmm30, xmm30, xmm28
    vpxorq xmm6, xmm6, xmm30
    vpxorq xmm8, xmm8, xmm30
    vpxorq xmm5, xmm5, xmm30
    vpxorq xmm7, xmm7, xmm30
    vpxorq xmm9, xmm9, xmm30
    vprolq xmm24, xmm24, 1
    vprolq xmm18, xmm18, 62
    vprolq xmm12, xmm12, 28
    vprolq xmm6, xmm6, 27
    vprolq xmm2, xmm2, 36
    vprolq xmm21, xmm21, 44
    vprolq xmm15, xmm15, 6
    vprolq xmm14, xmm14, 55
    vprolq xmm8, xmm8, 20
    vprolq xmm4, xmm4, 3
    vprolq xmm23, xmm23, 10
    vprolq xmm17, xmm17, 43
    vprolq xmm11, xmm11, 25
    vprolq xmm5, xmm5, 39
    vprolq xmm1, xmm1, 41
    vprolq xmm20, xmm20, 45
    vprolq xmm19, xmm19, 15
    vprolq xmm13, xmm13, 21
    vprolq xmm7, xmm7, 8
    vprolq xmm3, xmm3, 18
    vprolq xmm22, xmm22, 2
    vprolq xmm16, xmm16, 61
    vprolq xmm10, xmm10, 56
    vprolq xmm9, xmm9, 14
    vmovdqa64 xmm25, xmm0
    vmovdqa64 xmm26, xmm21
    vpternlogq xmm0, xmm21, xmm17, 210
    vpternlogq xmm21, xmm17, xmm13, 210
    vpternlogq xmm17, xmm13, xmm9, 210
    vpternlogq xmm13, xmm9, xmm25, 210
    vpternlogq xmm9, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm12
    vmovdqa64 xmm26, xmm8
    vpternlogq xmm12, xmm8, xmm4, 210
    vpternlogq xmm8, xmm4, xmm20, 210
    vpternlogq xmm4, xmm20, xmm16, 210
    vpternlogq xmm20, xmm16, xmm25, 210
    vpternlogq xmm16, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm24
    vmovdqa64 xmm26, xmm15
    vpternlogq xmm24, xmm15, xmm11, 210
    vpternlogq xmm15, xmm11, xmm7, 210
    vpternlogq xmm11, xmm7, xmm3, 210
    vpternlogq xmm7, xmm3, xmm25, 210
    vpternlogq xmm3, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm6
    vmovdqa64 xmm26, xmm2
    vpternlogq xmm6, xmm2, xmm23, 210
    vpternlogq xmm2, xmm23, xmm19, 210
    vpternlogq xmm23, xmm19, xmm10, 210
    vpternlogq xmm19, xmm10, xmm25, 210
    vpternlogq xmm10, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm18
    vmovdqa64 xmm26, xmm14
    vpternlogq xmm18, xmm14, xmm5, 210
    vpternlogq xmm14, xmm5, xmm1, 210
    vpternlogq xmm5, xmm1, xmm22, 210
    vpternlogq xmm1, xmm22, xmm25, 210
    vpternlogq xmm22, xmm25, xmm26, 210
    vmovq xmm30, QWORD PTR [rdx + 104]
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm25, xmm0, xmm12
    vpternlogq xmm25, xmm24, xmm6, 150
    vpxorq xmm25, xmm25, xmm18
    vpxorq xmm26, xmm21, xmm8
    vpternlogq xmm26, xmm15, xmm2, 150
    vpxorq xmm26, xmm26, xmm14
    vpxorq xmm27, xmm17, xmm4
    vpternlogq xmm27, xmm11, xmm23, 150
    vpxorq xmm27, xmm27, xmm5
    vpxorq xmm28, xmm13, xmm20
    vpternlogq xmm28, xmm7, xmm19, 150
    vpxorq xmm28, xmm28, xmm1
    vpxorq xmm29, xmm9, xmm16
    vpternlogq xmm29, xmm3, xmm10, 150
    vpxorq xmm29, xmm29, xmm22
    vprolq xmm30, xmm26, 1
    vpxorq xmm30, xmm30, xmm29
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm12, xmm12, xmm30
    vpxorq xmm24, xmm24, xmm30
    vpxorq xmm6, xmm6, xmm30
    vpxorq xmm18, xmm18, xmm30
    vprolq xmm30, xmm27, 1
    vpxorq xmm30, xmm30, xmm25
    vpxorq xmm21, xmm21, xmm30
    vpxorq xmm8, xmm8, xmm30
    vpxorq xmm15, xmm15, xmm30
    vpxorq xmm2, xmm2, xmm30
    vpxorq xmm14, xmm14, xmm30
    vprolq xmm30, xmm28, 1
    vpxorq xmm30, xmm30, xmm26
    vpxorq xmm17, xmm17, xmm30
    vpxorq xmm4, xmm4, xmm30
    vpxorq xmm11, xmm11, xmm30
    vpxorq xmm23, xmm23, xmm30
    vpxorq xmm5, xmm5, xmm30
    vprolq xmm30, xmm29, 1
    vpxorq xmm30, xmm30, xmm27
    vpxorq xmm13, xmm13, xmm30
    vpxorq xmm20, xmm20, xmm30
    vpxorq xmm7, xmm7, xmm30
    vpxorq xmm19, xmm19, xmm30
    vpxorq xmm1, xmm1, xmm30
    vprolq xmm30, xmm25, 1
    vpxorq xmm30, xmm30, xmm28
    vpxorq xmm9, xmm9, xmm30
    vpxorq xmm16, xmm16, xmm30
    vpxorq xmm3, xmm3, xmm30
    vpxorq xmm10, xmm10, xmm30
    vpxorq xmm22, xmm22, xmm30
    vprolq xmm21, xmm21, 1
    vprolq xmm17, xmm17, 62
    vprolq xmm13, xmm13, 28
    vprolq xmm9, xmm9, 27
    vprolq xmm12, xmm12, 36
    vprolq xmm8, xmm8, 44
    vprolq xmm4, xmm4, 6
    vprolq xmm20, xmm20, 55
    vprolq xmm16, xmm16, 20
    vprolq xmm24, xmm24, 3
    vprolq xmm15, xmm15, 10
    vprolq xmm11, xmm11, 43
    vprolq xmm7, xmm7, 25
    vprolq xmm3, xmm3, 39
    vprolq xmm6, xmm6, 41
    vprolq xmm2, xmm2, 45
    vprolq xmm23, xmm23, 15
    vprolq xmm19, xmm19, 21
    vprolq xmm10, xmm10, 8
    vprolq xmm18, xmm18, 18
    vprolq xmm14, xmm14, 2
    vprolq xmm5, xmm5, 61
    vprolq xmm1, xmm1, 56
    vprolq xmm22, xmm22, 14
    vmovdqa64 xmm25, xmm0
    vmovdqa64 xmm26, xmm8
    vpternlogq xmm0, xmm8, xmm11, 210
    vpternlogq xmm8, xmm11, xmm19, 210
    vpternlogq xmm11, xmm19, xmm22, 210
    vpternlogq xmm19, xmm22, xmm25, 210
    vpternlogq xmm22, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm13
    vmovdqa64 xmm26, xmm16
    vpternlogq xmm13, xmm16, xmm24, 210
    vpternlogq xmm16, xmm24, xmm2, 210
    vpternlogq xmm24, xmm2, xmm5, 210
    vpternlogq xmm2, xmm5, xmm25, 210
    vpternlogq xmm5, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm21
    vmovdqa64 xmm26, xmm4
    vpternlogq xmm21, xmm4, xmm7, 210
    vpternlogq xmm4, xmm7, xmm10, 210
    vpternlogq xmm7, xmm10, xmm18, 210
    vpternlogq xmm10, xmm18, xmm25, 210
    vpternlogq xmm18, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm9
    vmovdqa64 xmm26, xmm12
    vpternlogq xmm9, xmm12, xmm15, 210
    vpternlogq xmm12, xmm15, xmm23, 210
    vpternlogq xmm15, xmm23, xmm1, 210
    vpternlogq xmm23, xmm1, xmm25, 210
    vpternlogq xmm1, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm17
    vmovdqa64 xmm26, xmm20
    vpternlogq xmm17, xmm20, xmm3, 210
    vpternlogq xmm20, xmm3, xmm6, 210
    vpternlogq xmm3, xmm6, xmm14, 210
    vpternlogq xmm6, xmm14, xmm25, 210
    vpternlogq xmm14, xmm25, xmm26, 210
    vmovq xmm30, QWORD PTR [rdx + 112]
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm25, xmm0, xmm13
    vpternlogq xmm25, xmm21, xmm9, 150
    vpxorq xmm25, xmm25, xmm17
    vpxorq xmm26, xmm8, xmm16
    vpternlogq xmm26, xmm4, xmm12, 150
    vpxorq xmm26, xmm26, xmm20
    vpxorq xmm27, xmm11, xmm24
    vpternlogq xmm27, xmm7, xmm15, 150
    vpxorq xmm27, xmm27, xmm3
    vpxorq xmm28, xmm19, xmm2
    vpternlogq xmm28, xmm10, xmm23, 150
    vpxorq xmm28, xmm28, xmm6
    vpxorq xmm29, xmm22, xmm5
    vpternlogq xmm29, xmm18, xmm1, 150
    vpxorq xmm29, xmm29, xmm14
    vprolq xmm30, xmm26, 1
    vpxorq xmm30, xmm30, xmm29
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm13, xmm13, xmm30
    vpxorq xmm21, xmm21, xmm30
    vpxorq xmm9, xmm9, xmm30
    vpxorq xmm17, xmm17, xmm30
    vprolq xmm30, xmm27, 1
    vpxorq xmm30, xmm30, xmm25
    vpxorq xmm8, xmm8, xmm30
    vpxorq xmm16, xmm16, xmm30
    vpxorq xmm4, xmm4, xmm30
    vpxorq xmm12, xmm12, xmm30
    vpxorq xmm20, xmm20, xmm30
    vprolq xmm30, xmm28, 1
    vpxorq xmm30, xmm30, xmm26
    vpxorq xmm11, xmm11, xmm30
    vpxorq xmm24, xmm24, xmm30
    vpxorq xmm7, xmm7, xmm30
    vpxorq xmm15, xmm15, xmm30
    vpxorq xmm3, xmm3, xmm30
    vprolq xmm30, xmm29, 1
    vpxorq xmm30, xmm30, xmm27
    vpxorq xmm19, xmm19, xmm30
    vpxorq xmm2, xmm2, xmm30
    vpxorq xmm10, xmm10, xmm30
    vpxorq xmm23, xmm23, xmm30
    vpxorq xmm6, xmm6, xmm30
    vprolq xmm30, xmm25, 1
    vpxorq xmm30, xmm30, xmm28
    vpxorq xmm22, xmm22, xmm30
    vpxorq xmm5, xmm5, xmm30
    vpxorq xmm18, xmm18, xmm30
    vpxorq xmm1, xmm1, xmm30
    vpxorq xmm14, xmm14, xmm30
    vprolq xmm8, xmm8, 1
    vprolq xmm11, xmm11, 62
    vprolq xmm19, xmm19, 28
    vprolq xmm22, xmm22, 27
    vprolq xmm13, xmm13, 36
    vprolq xmm16, xmm16, 44
    vprolq xmm24, xmm24, 6
    vprolq xmm2, xmm2, 55
    vprolq xmm5, xmm5, 20
    vprolq xmm21, xmm21, 3
    vprolq xmm4, xmm4, 10
    vprolq xmm7, xmm7, 43
    vprolq xmm10, xmm10, 25
    vprolq xmm18, xmm18, 39
    vprolq xmm9, xmm9, 41
    vprolq xmm12, xmm12, 45
    vprolq xmm15, xmm15, 15
    vprolq xmm23, xmm23, 21
    vprolq xmm1, xmm1, 8
    vprolq xmm17, xmm17, 18
    vprolq xmm20, xmm20, 2
    vprolq xmm3, xmm3, 61
    vprolq xmm6, xmm6, 56
    vprolq xmm14, xmm14, 14
    vmovdqa64 xmm25, xmm0
    vmovdqa64 xmm26, xmm16
    vpternlogq xmm0, xmm16, xmm7, 210
    vpternlogq xmm16, xmm7, xmm23, 210
    vpternlogq xmm7, xmm23, xmm14, 210
    vpternlogq xmm23, xmm14, xmm25, 210
    vpternlogq xmm14, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm19
    vmovdqa64 xmm26, xmm5
    vpternlogq xmm19, xmm5, xmm21, 210
    vpternlogq xmm5, xmm21, xmm12, 210
    vpternlogq xmm21, xmm12, xmm3, 210
    vpternlogq xmm12, xmm3, xmm25, 210
    vpternlogq xmm3, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm8
    vmovdqa64 xmm26, xmm24
    vpternlogq xmm8, xmm24, xmm10, 210
    vpternlogq xmm24, xmm10, xmm1, 210
    vpternlogq xmm10, xmm1, xmm17, 210
    vpternlogq xmm1, xmm17, xmm25, 210
    vpternlogq xmm17, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm22
    vmovdqa64 xmm26, xmm13
    vpternlogq xmm22, xmm13, xmm4, 210
    vpternlogq xmm13, xmm4, xmm15, 210
    vpternlogq xmm4, xmm15, xmm6, 210
    vpternlogq xmm15, xmm6, xmm25, 210
    vpternlogq xmm6, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm11
    vmovdqa64 xmm26, xmm2
    vpternlogq xmm11, xmm2, xmm18, 210
    vpternlogq xmm2, xmm18, xmm9, 210
    vpternlogq xmm18, xmm9, xmm20, 210
    vpternlogq xmm9, xmm20, xmm25, 210
    vpternlogq xmm20, xmm25, xmm26, 210
    vmovq xmm30, QWORD PTR [rdx + 120]
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm25, xmm0, xmm19
    vpternlogq xmm25, xmm8, xmm22, 150
    vpxorq xmm25, xmm25, xmm11
    vpxorq xmm26, xmm16, xmm5
    vpternlogq xmm26, xmm24, xmm13, 150
    vpxorq xmm26, xmm26, xmm2
    vpxorq xmm27, xmm7, xmm21
    vpternlogq xmm27, xmm10, xmm4, 150
    vpxorq xmm27, xmm27, xmm18
    vpxorq xmm28, xmm23, xmm12
    vpternlogq xmm28, xmm1, xmm15, 150
    vpxorq xmm28, xmm28, xmm9
    vpxorq xmm29, xmm14, xmm3
    vpternlogq xmm29, xmm17, xmm6, 150
    vpxorq xmm29, xmm29, xmm20
    vprolq xmm30, xmm26, 1
    vpxorq xmm30, xmm30, xmm29
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm19, xmm19, xmm30
    vpxorq xmm8, xmm8, xmm30
    vpxorq xmm22, xmm22, xmm30
    vpxorq xmm11, xmm11, xmm30
    vprolq xmm30, xmm27, 1
    vpxorq xmm30, xmm30, xmm25
    vpxorq xmm16, xmm16, xmm30
    vpxorq xmm5, xmm5, xmm30
    vpxorq xmm24, xmm24, xmm30
    vpxorq xmm13, xmm13, xmm30
    vpxorq xmm2, xmm2, xmm30
    vprolq xmm30, xmm28, 1
    vpxorq xmm30, xmm30, xmm26
    vpxorq xmm7, xmm7, xmm30
    vpxorq xmm21, xmm21, xmm30
    vpxorq xmm10, xmm10, xmm30
    vpxorq xmm4, xmm4, xmm30
    vpxorq xmm18, xmm18, xmm30
    vprolq xmm30, xmm29, 1
    vpxorq xmm30, xmm30, xmm27
    vpxorq xmm23, xmm23, xmm30
    vpxorq xmm12, xmm12, xmm30
    vpxorq xmm1, xmm1, xmm30
    vpxorq xmm15, xmm15, xmm30
    vpxorq xmm9, xmm9, xmm30
    vprolq xmm30, xmm25, 1
    vpxorq xmm30, xmm30, xmm28
    vpxorq xmm14, xmm14, xmm30
    vpxorq xmm3, xmm3, xmm30
    vpxorq xmm17, xmm17, xmm30
    vpxorq xmm6, xmm6, xmm30
    vpxorq xmm20, xmm20, xmm30
    vprolq xmm16, xmm16, 1
    vprolq xmm7, xmm7, 62
    vprolq xmm23, xmm23, 28
    vprolq xmm14, xmm14, 27
    vprolq xmm19, xmm19, 36
    vprolq xmm5, xmm5, 44
    vprolq xmm21, xmm21, 6
    vprolq xmm12, xmm12, 55
    vprolq xmm3, xmm3, 20
    vprolq xmm8, xmm8, 3
    vprolq xmm24, xmm24, 10
    vprolq xmm10, xmm10, 43
    vprolq xmm1, xmm1, 25
    vprolq xmm17, xmm17, 39
    vprolq xmm22, xmm22, 41
    vprolq xmm13, xmm13, 45
    vprolq xmm4, xmm4, 15
    vprolq xmm15, xmm15, 21
    vprolq xmm6, xmm6, 8
    vprolq xmm11, xmm11, 18
    vprolq xmm2, xmm2, 2
    vprolq xmm18, xmm18, 61
    vprolq xmm9, xmm9, 56
    vprolq xmm20, xmm20, 14
    vmovdqa64 xmm25, xmm0
    vmovdqa64 xmm26, xmm5
    vpternlogq xmm0, xmm5, xmm10, 210
    vpternlogq xmm5, xmm10, xmm15, 210
    vpternlogq xmm10, xmm15, xmm20, 210
    vpternlogq xmm15, xmm20, xmm25, 210
    vpternlogq xmm20, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm23
    vmovdqa64 xmm26, xmm3
    vpternlogq xmm23, xmm3, xmm8, 210
    vpternlogq xmm3, xmm8, xmm13, 210
    vpternlogq xmm8, xmm13, xmm18, 210
    vpternlogq xmm13, xmm18, xmm25, 210
    vpternlogq xmm18, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm16
    vmovdqa64 xmm26, xmm21
    vpternlogq xmm16, xmm21, xmm1, 210
    vpternlogq xmm21, xmm1, xmm6, 210
    vpternlogq xmm1, xmm6, xmm11, 210
    vpternlogq xmm6, xmm11, xmm25, 210
    vpternlogq xmm11, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm14
    vmovdqa64 xmm26, xmm19
    vpternlogq xmm14, xmm19, xmm24, 210
    vpternlogq xmm19, xmm24, xmm4, 210
    vpternlogq xmm24, xmm4, xmm9, 210
    vpternlogq xmm4, xmm9, xmm25, 210
    vpternlogq xmm9, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm7
    vmovdqa64 xmm26, xmm12
    vpternlogq xmm7, xmm12, xmm17, 210
    vpternlogq xmm12, xmm17, xmm22, 210
    vpternlogq xmm17, xmm22, xmm2, 210
    vpternlogq xmm22, xmm2, xmm25, 210
    vpternlogq xmm2, xmm25, xmm26, 210
    vmovq xmm30, QWORD PTR [rdx + 128]
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm25, xmm0, xmm23
    vpternlogq xmm25, xmm16, xmm14, 150
    vpxorq xmm25, xmm25, xmm7
    vpxorq xmm26, xmm5, xmm3
    vpternlogq xmm26, xmm21, xmm19, 150
    vpxorq xmm26, xmm26, xmm12
    vpxorq xmm27, xmm10, xmm8
    vpternlogq xmm27, xmm1, xmm24, 150
    vpxorq xmm27, xmm27, xmm17
    vpxorq xmm28, xmm15, xmm13
    vpternlogq xmm28, xmm6, xmm4, 150
    vpxorq xmm28, xmm28, xmm22
    vpxorq xmm29, xmm20, xmm18
    vpternlogq xmm29, xmm11, xmm9, 150
    vpxorq xmm29, xmm29, xmm2
    vprolq xmm30, xmm26, 1
    vpxorq xmm30, xmm30, xmm29
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm23, xmm23, xmm30
    vpxorq xmm16, xmm16, xmm30
    vpxorq xmm14, xmm14, xmm30
    vpxorq xmm7, xmm7, xmm30
    vprolq xmm30, xmm27, 1
    vpxorq xmm30, xmm30, xmm25
    vpxorq xmm5, xmm5, xmm30
    vpxorq xmm3, xmm3, xmm30
    vpxorq xmm21, xmm21, xmm30
    vpxorq xmm19, xmm19, xmm30
    vpxorq xmm12, xmm12, xmm30
    vprolq xmm30, xmm28, 1
    vpxorq xmm30, xmm30, xmm26
    vpxorq xmm10, xmm10, xmm30
    vpxorq xmm8, xmm8, xmm30
    vpxorq xmm1, xmm1, xmm30
    vpxorq xmm24, xmm24, xmm30
    vpxorq xmm17, xmm17, xmm30
    vprolq xmm30, xmm29, 1
    vpxorq xmm30, xmm30, xmm27
    vpxorq xmm15, xmm15, xmm30
    vpxorq xmm13, xmm13, xmm30
    vpxorq xmm6, xmm6, xmm30
    vpxorq xmm4, xmm4, xmm30
    vpxorq xmm22, xmm22, xmm30
    vprolq xmm30, xmm25, 1
    vpxorq xmm30, xmm30, xmm28
    vpxorq xmm20, xmm20, xmm30
    vpxorq xmm18, xmm18, xmm30
    vpxorq xmm11, xmm11, xmm30
    vpxorq xmm9, xmm9, xmm30
    vpxorq xmm2, xmm2, xmm30
    vprolq xmm5, xmm5, 1
    vprolq xmm10, xmm10, 62
    vprolq xmm15, xmm15, 28
    vprolq xmm20, xmm20, 27
    vprolq xmm23, xmm23, 36
    vprolq xmm3, xmm3, 44
    vprolq xmm8, xmm8, 6
    vprolq xmm13, xmm13, 55
    vprolq xmm18, xmm18, 20
    vprolq xmm16, xmm16, 3
    vprolq xmm21, xmm21, 10
    vprolq xmm1, xmm1, 43
    vprolq xmm6, xmm6, 25
    vprolq xmm11, xmm11, 39
    vprolq xmm14, xmm14, 41
    vprolq xmm19, xmm19, 45
    vprolq xmm24, xmm24, 15
    vprolq xmm4, xmm4, 21
    vprolq xmm9, xmm9, 8
    vprolq xmm7, xmm7, 18
    vprolq xmm12, xmm12, 2
    vprolq xmm17, xmm17, 61
    vprolq xmm22, xmm22, 56
    vprolq xmm2, xmm2, 14
    vmovdqa64 xmm25, xmm0
    vmovdqa64 xmm26, xmm3
    vpternlogq xmm0, xmm3, xmm1, 210
    vpternlogq xmm3, xmm1, xmm4, 210
    vpternlogq xmm1, xmm4, xmm2, 210
    vpternlogq xmm4, xmm2, xmm25, 210
    vpternlogq xmm2, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm15
    vmovdqa64 xmm26, xmm18
    vpternlogq xmm15, xmm18, xmm16, 210
    vpternlogq xmm18, xmm16, xmm19, 210
    vpternlogq xmm16, xmm19, xmm17, 210
    vpternlogq xmm19, xmm17, xmm25, 210
    vpternlogq xmm17, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm5
    vmovdqa64 xmm26, xmm8
    vpternlogq xmm5, xmm8, xmm6, 210
    vpternlogq xmm8, xmm6, xmm9, 210
    vpternlogq xmm6, xmm9, xmm7, 210
    vpternlogq xmm9, xmm7, xmm25, 210
    vpternlogq xmm7, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm20
    vmovdqa64 xmm26, xmm23
    vpternlogq xmm20, xmm23, xmm21, 210
    vpternlogq xmm23, xmm21, xmm24, 210
    vpternlogq xmm21, xmm24, xmm22, 210
    vpternlogq xmm24, xmm22, xmm25, 210
    vpternlogq xmm22, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm10
    vmovdqa64 xmm26, xmm13
    vpternlogq xmm10, xmm13, xmm11, 210
    vpternlogq xmm13, xmm11, xmm14, 210
    vpternlogq xmm11, xmm14, xmm12, 210
    vpternlogq xmm14, xmm12, xmm25, 210
    vpternlogq xmm12, xmm25, xmm26, 210
    vmovq xmm30, QWORD PTR [rdx + 136]
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm25, xmm0, xmm15
    vpternlogq xmm25, xmm5, xmm20, 150
    vpxorq xmm25, xmm25, xmm10
    vpxorq xmm26, xmm3, xmm18
    vpternlogq xmm26, xmm8, xmm23, 150
    vpxorq xmm26, xmm26, xmm13
    vpxorq xmm27, xmm1, xmm16
    vpternlogq xmm27, xmm6, xmm21, 150
    vpxorq xmm27, xmm27, xmm11
    vpxorq xmm28, xmm4, xmm19
    vpternlogq xmm28, xmm9, xmm24, 150
    vpxorq xmm28, xmm28, xmm14
    vpxorq xmm29, xmm2, xmm17
    vpternlogq xmm29, xmm7, xmm22, 150
    vpxorq xmm29, xmm29, xmm12
    vprolq xmm30, xmm26, 1
    vpxorq xmm30, xmm30, xmm29
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm15, xmm15, xmm30
    vpxorq xmm5, xmm5, xmm30
    vpxorq xmm20, xmm20, xmm30
    vpxorq xmm10, xmm10, xmm30
    vprolq xmm30, xmm27, 1
    vpxorq xmm30, xmm30, xmm25
    vpxorq xmm3, xmm3, xmm30
    vpxorq xmm18, xmm18, xmm30
    vpxorq xmm8, xmm8, xmm30
    vpxorq xmm23, xmm23, xmm30
    vpxorq xmm13, xmm13, xmm30
    vprolq xmm30, xmm28, 1
    vpxorq xmm30, xmm30, xmm26
    vpxorq xmm1, xmm1, xmm30
    vpxorq xmm16, xmm16, xmm30
    vpxorq xmm6, xmm6, xmm30
    vpxorq xmm21, xmm21, xmm30
    vpxorq xmm11, xmm11, xmm30
    vprolq xmm30, xmm29, 1
    vpxorq xmm30, xmm30, xmm27
    vpxorq xmm4, xmm4, xmm30
    vpxorq xmm19, xmm19, xmm30
    vpxorq xmm9, xmm9, xmm30
    vpxorq xmm24, xmm24, xmm30
    vpxorq xmm14, xmm14, xmm30
    vprolq xmm30, xmm25, 1
    vpxorq xmm30, xmm30, xmm28
    vpxorq xmm2, xmm2, xmm30
    vpxorq xmm17, xmm17, xmm30
    vpxorq xmm7, xmm7, xmm30
    vpxorq xmm22, xmm22, xmm30
    vpxorq xmm12, xmm12, xmm30
    vprolq xmm3, xmm3, 1
    vprolq xmm1, xmm1, 62
    vprolq xmm4, xmm4, 28
    vprolq xmm2, xmm2, 27
    vprolq xmm15, xmm15, 36
    vprolq xmm18, xmm18, 44
    vprolq xmm16, xmm16, 6
    vprolq xmm19, xmm19, 55
    vprolq xmm17, xmm17, 20
    vprolq xmm5, xmm5, 3
    vprolq xmm8, xmm8, 10
    vprolq xmm6, xmm6, 43
    vprolq xmm9, xmm9, 25
    vprolq xmm7, xmm7, 39
    vprolq xmm20, xmm20, 41
    vprolq xmm23, xmm23, 45
    vprolq xmm21, xmm21, 15
    vprolq xmm24, xmm24, 21
    vprolq xmm22, xmm22, 8
    vprolq xmm10, xmm10, 18
    vprolq xmm13, xmm13, 2
    vprolq xmm11, xmm11, 61
    vprolq xmm14, xmm14, 56
    vprolq xmm12, xmm12, 14
    vmovdqa64 xmm25, xmm0
    vmovdqa64 xmm26, xmm18
    vpternlogq xmm0, xmm18, xmm6, 210
    vpternlogq xmm18, xmm6, xmm24, 210
    vpternlogq xmm6, xmm24, xmm12, 210
    vpternlogq xmm24, xmm12, xmm25, 210
    vpternlogq xmm12, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm4
    vmovdqa64 xmm26, xmm17
    vpternlogq xmm4, xmm17, xmm5, 210
    vpternlogq xmm17, xmm5, xmm23, 210
    vpternlogq xmm5, xmm23, xmm11, 210
    vpternlogq xmm23, xmm11, xmm25, 210
    vpternlogq xmm11, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm3
    vmovdqa64 xmm26, xmm16
    vpternlogq xmm3, xmm16, xmm9, 210
    vpternlogq xmm16, xmm9, xmm22, 210
    vpternlogq xmm9, xmm22, xmm10, 210
    vpternlogq xmm22, xmm10, xmm25, 210
    vpternlogq xmm10, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm2
    vmovdqa64 xmm26, xmm15
    vpternlogq xmm2, xmm15, xmm8, 210
    vpternlogq xmm15, xmm8, xmm21, 210
    vpternlogq xmm8, xmm21, xmm14, 210
    vpternlogq xmm21, xmm14, xmm25, 210
    vpternlogq xmm14, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm1
    vmovdqa64 xmm26, xmm19
    vpternlogq xmm1, xmm19, xmm7, 210
    vpternlogq xmm19, xmm7, xmm20, 210
    vpternlogq xmm7, xmm20, xmm13, 210
    vpternlogq xmm20, xmm13, xmm25, 210
    vpternlogq xmm13, xmm25, xmm26, 210
    vmovq xmm30, QWORD PTR [rdx + 144]
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm25, xmm0, xmm4
    vpternlogq xmm25, xmm3, xmm2, 150
    vpxorq xmm25, xmm25, xmm1
    vpxorq xmm26, xmm18, xmm17
    vpternlogq xmm26, xmm16, xmm15, 150
    vpxorq xmm26, xmm26, xmm19
    vpxorq xmm27, xmm6, xmm5
    vpternlogq xmm27, xmm9, xmm8, 150
    vpxorq xmm27, xmm27, xmm7
    vpxorq xmm28, xmm24, xmm23
    vpternlogq xmm28, xmm22, xmm21, 150
    vpxorq xmm28, xmm28, xmm20
    vpxorq xmm29, xmm12, xmm11
    vpternlogq xmm29, xmm10, xmm14, 150
    vpxorq xmm29, xmm29, xmm13
    vprolq xmm30, xmm26, 1
    vpxorq xmm30, xmm30, xmm29
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm4, xmm4, xmm30
    vpxorq xmm3, xmm3, xmm30
    vpxorq xmm2, xmm2, xmm30
    vpxorq xmm1, xmm1, xmm30
    vprolq xmm30, xmm27, 1
    vpxorq xmm30, xmm30, xmm25
    vpxorq xmm18, xmm18, xmm30
    vpxorq xmm17, xmm17, xmm30
    vpxorq xmm16, xmm16, xmm30
    vpxorq xmm15, xmm15, xmm30
    vpxorq xmm19, xmm19, xmm30
    vprolq xmm30, xmm28, 1
    vpxorq xmm30, xmm30, xmm26
    vpxorq xmm6, xmm6, xmm30
    vpxorq xmm5, xmm5, xmm30
    vpxorq xmm9, xmm9, xmm30
    vpxorq xmm8, xmm8, xmm30
    vpxorq xmm7, xmm7, xmm30
    vprolq xmm30, xmm29, 1
    vpxorq xmm30, xmm30, xmm27
    vpxorq xmm24, xmm24, xmm30
    vpxorq xmm23, xmm23, xmm30
    vpxorq xmm22, xmm22, xmm30
    vpxorq xmm21, xmm21, xmm30
    vpxorq xmm20, xmm20, xmm30
    vprolq xmm30, xmm25, 1
    vpxorq xmm30, xmm30, xmm28
    vpxorq xmm12, xmm12, xmm30
    vpxorq xmm11, xmm11, xmm30
    vpxorq xmm10, xmm10, xmm30
    vpxorq xmm14, xmm14, xmm30
    vpxorq xmm13, xmm13, xmm30
    vprolq xmm18, xmm18, 1
    vprolq xmm6, xmm6, 62
    vprolq xmm24, xmm24, 28
    vprolq xmm12, xmm12, 27
    vprolq xmm4, xmm4, 36
    vprolq xmm17, xmm17, 44
    vprolq xmm5, xmm5, 6
    vprolq xmm23, xmm23, 55
    vprolq xmm11, xmm11, 20
    vprolq xmm3, xmm3, 3
    vprolq xmm16, xmm16, 10
    vprolq xmm9, xmm9, 43
    vprolq xmm22, xmm22, 25
    vprolq xmm10, xmm10, 39
    vprolq xmm2, xmm2, 41
    vprolq xmm15, xmm15, 45
    vprolq xmm8, xmm8, 15
    vprolq xmm21, xmm21, 21
    vprolq xmm14, xmm14, 8
    vprolq xmm1, xmm1, 18
    vprolq xmm19, xmm19, 2
    vprolq xmm7, xmm7, 61
    vprolq xmm20, xmm20, 56
    vprolq xmm13, xmm13, 14
    vmovdqa64 xmm25, xmm0
    vmovdqa64 xmm26, xmm17
    vpternlogq xmm0, xmm17, xmm9, 210
    vpternlogq xmm17, xmm9, xmm21, 210
    vpternlogq xmm9, xmm21, xmm13, 210
    vpternlogq xmm21, xmm13, xmm25, 210
    vpternlogq xmm13, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm24
    vmovdqa64 xmm26, xmm11
    vpternlogq xmm24, xmm11, xmm3, 210
    vpternlogq xmm11, xmm3, xmm15, 210
    vpternlogq xmm3, xmm15, xmm7, 210
    vpternlogq xmm15, xmm7, xmm25, 210
    vpternlogq xmm7, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm18
    vmovdqa64 xmm26, xmm5
    vpternlogq xmm18, xmm5, xmm22, 210
    vpternlogq xmm5, xmm22, xmm14, 210
    vpternlogq xmm22, xmm14, xmm1, 210
    vpternlogq xmm14, xmm1, xmm25, 210
    vpternlogq xmm1, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm12
    vmovdqa64 xmm26, xmm4
    vpternlogq xmm12, xmm4, xmm16, 210
    vpternlogq xmm4, xmm16, xmm8, 210
    vpternlogq xmm16, xmm8, xmm20, 210
    vpternlogq xmm8, xmm20, xmm25, 210
    vpternlogq xmm20, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm6
    vmovdqa64 xmm26, xmm23
    vpternlogq xmm6, xmm23, xmm10, 210
    vpternlogq xmm23, xmm10, xmm2, 210
    vpternlogq xmm10, xmm2, xmm19, 210
    vpternlogq xmm2, xmm19, xmm25, 210
    vpternlogq xmm19, xmm25, xmm26, 210
    vmovq xmm30, QWORD PTR [rdx + 152]
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm25, xmm0, xmm24
    vpternlogq xmm25, xmm18, xmm12, 150
    vpxorq xmm25, xmm25, xmm6
    vpxorq xmm26, xmm17, xmm11
    vpternlogq xmm26, xmm5, xmm4, 150
    vpxorq xmm26, xmm26, xmm23
    vpxorq xmm27, xmm9, xmm3
    vpternlogq xmm27, xmm22, xmm16, 150
    vpxorq xmm27, xmm27, xmm10
    vpxorq xmm28, xmm21, xmm15
    vpternlogq xmm28, xmm14, xmm8, 150
    vpxorq xmm28, xmm28, xmm2
    vpxorq xmm29, xmm13, xmm7
    vpternlogq xmm29, xmm1, xmm20, 150
    vpxorq xmm29, xmm29, xmm19
    vprolq xmm30, xmm26, 1
    vpxorq xmm30, xmm30, xmm29
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm24, xmm24, xmm30
    vpxorq xmm18, xmm18, xmm30
    vpxorq xmm12, xmm12, xmm30
    vpxorq xmm6, xmm6, xmm30
    vprolq xmm30, xmm27, 1
    vpxorq xmm30, xmm30, xmm25
    vpxorq xmm17, xmm17, xmm30
    vpxorq xmm11, xmm11, xmm30
    vpxorq xmm5, xmm5, xmm30
    vpxorq xmm4, xmm4, xmm30
    vpxorq xmm23, xmm23, xmm30
    vprolq xmm30, xmm28, 1
    vpxorq xmm30, xmm30, xmm26
    vpxorq xmm9, xmm9, xmm30
    vpxorq xmm3, xmm3, xmm30
    vpxorq xmm22, xmm22, xmm30
    vpxorq xmm16, xmm16, xmm30
    vpxorq xmm10, xmm10, xmm30
    vprolq xmm30, xmm29, 1
    vpxorq xmm30, xmm30, xmm27
    vpxorq xmm21, xmm21, xmm30
    vpxorq xmm15, xmm15, xmm30
    vpxorq xmm14, xmm14, xmm30
    vpxorq xmm8, xmm8, xmm30
    vpxorq xmm2, xmm2, xmm30
    vprolq xmm30, xmm25, 1
    vpxorq xmm30, xmm30, xmm28
    vpxorq xmm13, xmm13, xmm30
    vpxorq xmm7, xmm7, xmm30
    vpxorq xmm1, xmm1, xmm30
    vpxorq xmm20, xmm20, xmm30
    vpxorq xmm19, xmm19, xmm30
    vprolq xmm17, xmm17, 1
    vprolq xmm9, xmm9, 62
    vprolq xmm21, xmm21, 28
    vprolq xmm13, xmm13, 27
    vprolq xmm24, xmm24, 36
    vprolq xmm11, xmm11, 44
    vprolq xmm3, xmm3, 6
    vprolq xmm15, xmm15, 55
    vprolq xmm7, xmm7, 20
    vprolq xmm18, xmm18, 3
    vprolq xmm5, xmm5, 10
    vprolq xmm22, xmm22, 43
    vprolq xmm14, xmm14, 25
    vprolq xmm1, xmm1, 39
    vprolq xmm12, xmm12, 41
    vprolq xmm4, xmm4, 45
    vprolq xmm16, xmm16, 15
    vprolq xmm8, xmm8, 21
    vprolq xmm20, xmm20, 8
    vprolq xmm6, xmm6, 18
    vprolq xmm23, xmm23, 2
    vprolq xmm10, xmm10, 61
    vprolq xmm2, xmm2, 56
    vprolq xmm19, xmm19, 14
    vmovdqa64 xmm25, xmm0
    vmovdqa64 xmm26, xmm11
    vpternlogq xmm0, xmm11, xmm22, 210
    vpternlogq xmm11, xmm22, xmm8, 210
    vpternlogq xmm22, xmm8, xmm19, 210
    vpternlogq xmm8, xmm19, xmm25, 210
    vpternlogq xmm19, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm21
    vmovdqa64 xmm26, xmm7
    vpternlogq xmm21, xmm7, xmm18, 210
    vpternlogq xmm7, xmm18, xmm4, 210
    vpternlogq xmm18, xmm4, xmm10, 210
    vpternlogq xmm4, xmm10, xmm25, 210
    vpternlogq xmm10, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm17
    vmovdqa64 xmm26, xmm3
    vpternlogq xmm17, xmm3, xmm14, 210
    vpternlogq xmm3, xmm14, xmm20, 210
    vpternlogq xmm14, xmm20, xmm6, 210
    vpternlogq xmm20, xmm6, xmm25, 210
    vpternlogq xmm6, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm13
    vmovdqa64 xmm26, xmm24
    vpternlogq xmm13, xmm24, xmm5, 210
    vpternlogq xmm24, xmm5, xmm16, 210
    vpternlogq xmm5, xmm16, xmm2, 210
    vpternlogq xmm16, xmm2, xmm25, 210
    vpternlogq xmm2, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm9
    vmovdqa64 xmm26, xmm15
    vpternlogq xmm9, xmm15, xmm1, 210
    vpternlogq xmm15, xmm1, xmm12, 210
    vpternlogq xmm1, xmm12, xmm23, 210
    vpternlogq xmm12, xmm23, xmm25, 210
    vpternlogq xmm23, xmm25, xmm26, 210
    vmovq xmm30, QWORD PTR [rdx + 160]
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm25, xmm0, xmm21
    vpternlogq xmm25, xmm17, xmm13, 150
    vpxorq xmm25, xmm25, xmm9
    vpxorq xmm26, xmm11, xmm7
    vpternlogq xmm26, xmm3, xmm24, 150
    vpxorq xmm26, xmm26, xmm15
    vpxorq xmm27, xmm22, xmm18
    vpternlogq xmm27, xmm14, xmm5, 150
    vpxorq xmm27, xmm27, xmm1
    vpxorq xmm28, xmm8, xmm4
    vpternlogq xmm28, xmm20, xmm16, 150
    vpxorq xmm28, xmm28, xmm12
    vpxorq xmm29, xmm19, xmm10
    vpternlogq xmm29, xmm6, xmm2, 150
    vpxorq xmm29, xmm29, xmm23
    vprolq xmm30, xmm26, 1
    vpxorq xmm30, xmm30, xmm29
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm21, xmm21, xmm30
    vpxorq xmm17, xmm17, xmm30
    vpxorq xmm13, xmm13, xmm30
    vpxorq xmm9, xmm9, xmm30
    vprolq xmm30, xmm27, 1
    vpxorq xmm30, xmm30, xmm25
    vpxorq xmm11, xmm11, xmm30
    vpxorq xmm7, xmm7, xmm30
    vpxorq xmm3, xmm3, xmm30
    vpxorq xmm24, xmm24, xmm30
    vpxorq xmm15, xmm15, xmm30
    vprolq xmm30, xmm28, 1
    vpxorq xmm30, xmm30, xmm26
    vpxorq xmm22, xmm22, xmm30
    vpxorq xmm18, xmm18, xmm30
    vpxorq xmm14, xmm14, xmm30
    vpxorq xmm5, xmm5, xmm30
    vpxorq xmm1, xmm1, xmm30
    vprolq xmm30, xmm29, 1
    vpxorq xmm30, xmm30, xmm27
    vpxorq xmm8, xmm8, xmm30
    vpxorq xmm4, xmm4, xmm30
    vpxorq xmm20, xmm20, xmm30
    vpxorq xmm16, xmm16, xmm30
    vpxorq xmm12, xmm12, xmm30
    vprolq xmm30, xmm25, 1
    vpxorq xmm30, xmm30, xmm28
    vpxorq xmm19, xmm19, xmm30
    vpxorq xmm10, xmm10, xmm30
    vpxorq xmm6, xmm6, xmm30
    vpxorq xmm2, xmm2, xmm30
    vpxorq xmm23, xmm23, xmm30
    vprolq xmm11, xmm11, 1
    vprolq xmm22, xmm22, 62
    vprolq xmm8, xmm8, 28
    vprolq xmm19, xmm19, 27
    vprolq xmm21, xmm21, 36
    vprolq xmm7, xmm7, 44
    vprolq xmm18, xmm18, 6
    vprolq xmm4, xmm4, 55
    vprolq xmm10, xmm10, 20
    vprolq xmm17, xmm17, 3
    vprolq xmm3, xmm3, 10
    vprolq xmm14, xmm14, 43
    vprolq xmm20, xmm20, 25
    vprolq xmm6, xmm6, 39
    vprolq xmm13, xmm13, 41
    vprolq xmm24, xmm24, 45
    vprolq xmm5, xmm5, 15
    vprolq xmm16, xmm16, 21
    vprolq xmm2, xmm2, 8
    vprolq xmm9, xmm9, 18
    vprolq xmm15, xmm15, 2
    vprolq xmm1, xmm1, 61
    vprolq xmm12, xmm12, 56
    vprolq xmm23, xmm23, 14
    vmovdqa64 xmm25, xmm0
    vmovdqa64 xmm26, xmm7
    vpternlogq xmm0, xmm7, xmm14, 210
    vpternlogq xmm7, xmm14, xmm16, 210
    vpternlogq xmm14, xmm16, xmm23, 210
    vpternlogq xmm16, xmm23, xmm25, 210
    vpternlogq xmm23, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm8
    vmovdqa64 xmm26, xmm10
    vpternlogq xmm8, xmm10, xmm17, 210
    vpternlogq xmm10, xmm17, xmm24, 210
    vpternlogq xmm17, xmm24, xmm1, 210
    vpternlogq xmm24, xmm1, xmm25, 210
    vpternlogq xmm1, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm11
    vmovdqa64 xmm26, xmm18
    vpternlogq xmm11, xmm18, xmm20, 210
    vpternlogq xmm18, xmm20, xmm2, 210
    vpternlogq xmm20, xmm2, xmm9, 210
    vpternlogq xmm2, xmm9, xmm25, 210
    vpternlogq xmm9, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm19
    vmovdqa64 xmm26, xmm21
    vpternlogq xmm19, xmm21, xmm3, 210
    vpternlogq xmm21, xmm3, xmm5, 210
    vpternlogq xmm3, xmm5, xmm12, 210
    vpternlogq xmm5, xmm12, xmm25, 210
    vpternlogq xmm12, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm22
    vmovdqa64 xmm26, xmm4
    vpternlogq xmm22, xmm4, xmm6, 210
    vpternlogq xmm4, xmm6, xmm13, 210
    vpternlogq xmm6, xmm13, xmm15, 210
    vpternlogq xmm13, xmm15, xmm25, 210
    vpternlogq xmm15, xmm25, xmm26, 210
    vmovq xmm30, QWORD PTR [rdx + 168]
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm25, xmm0, xmm8
    vpternlogq xmm25, xmm11, xmm19, 150
    vpxorq xmm25, xmm25, xmm22
    vpxorq xmm26, xmm7, xmm10
    vpternlogq xmm26, xmm18, xmm21, 150
    vpxorq xmm26, xmm26, xmm4
    vpxorq xmm27, xmm14, xmm17
    vpternlogq xmm27, xmm20, xmm3, 150
    vpxorq xmm27, xmm27, xmm6
    vpxorq xmm28, xmm16, xmm24
    vpternlogq xmm28, xmm2, xmm5, 150
    vpxorq xmm28, xmm28, xmm13
    vpxorq xmm29, xmm23, xmm1
    vpternlogq xmm29, xmm9, xmm12, 150
    vpxorq xmm29, xmm29, xmm15
    vprolq xmm30, xmm26, 1
    vpxorq xmm30, xmm30, xmm29
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm8, xmm8, xmm30
    vpxorq xmm11, xmm11, xmm30
    vpxorq xmm19, xmm19, xmm30
    vpxorq xmm22, xmm22, xmm30
    vprolq xmm30, xmm27, 1
    vpxorq xmm30, xmm30, xmm25
    vpxorq xmm7, xmm7, xmm30
    vpxorq xmm10, xmm10, xmm30
    vpxorq xmm18, xmm18, xmm30
    vpxorq xmm21, xmm21, xmm30
    vpxorq xmm4, xmm4, xmm30
    vprolq xmm30, xmm28, 1
    vpxorq xmm30, xmm30, xmm26
    vpxorq xmm14, xmm14, xmm30
    vpxorq xmm17, xmm17, xmm30
    vpxorq xmm20, xmm20, xmm30
    vpxorq xmm3, xmm3, xmm30
    vpxorq xmm6, xmm6, xmm30
    vprolq xmm30, xmm29, 1
    vpxorq xmm30, xmm30, xmm27
    vpxorq xmm16, xmm16, xmm30
    vpxorq xmm24, xmm24, xmm30
    vpxorq xmm2, xmm2, xmm30
    vpxorq xmm5, xmm5, xmm30
    vpxorq xmm13, xmm13, xmm30
    vprolq xmm30, xmm25, 1
    vpxorq xmm30, xmm30, xmm28
    vpxorq xmm23, xmm23, xmm30
    vpxorq xmm1, xmm1, xmm30
    vpxorq xmm9, xmm9, xmm30
    vpxorq xmm12, xmm12, xmm30
    vpxorq xmm15, xmm15, xmm30
    vprolq xmm7, xmm7, 1
    vprolq xmm14, xmm14, 62
    vprolq xmm16, xmm16, 28
    vprolq xmm23, xmm23, 27
    vprolq xmm8, xmm8, 36
    vprolq xmm10, xmm10, 44
    vprolq xmm17, xmm17, 6
    vprolq xmm24, xmm24, 55
    vprolq xmm1, xmm1, 20
    vprolq xmm11, xmm11, 3
    vprolq xmm18, xmm18, 10
    vprolq xmm20, xmm20, 43
    vprolq xmm2, xmm2, 25
    vprolq xmm9, xmm9, 39
    vprolq xmm19, xmm19, 41
    vprolq xmm21, xmm21, 45
    vprolq xmm3, xmm3, 15
    vprolq xmm5, xmm5, 21
    vprolq xmm12, xmm12, 8
    vprolq xmm22, xmm22, 18
    vprolq xmm4, xmm4, 2
    vprolq xmm6, xmm6, 61
    vprolq xmm13, xmm13, 56
    vprolq xmm15, xmm15, 14
    vmovdqa64 xmm25, xmm0
    vmovdqa64 xmm26, xmm10
    vpternlogq xmm0, xmm10, xmm20, 210
    vpternlogq xmm10, xmm20, xmm5, 210
    vpternlogq xmm20, xmm5, xmm15, 210
    vpternlogq xmm5, xmm15, xmm25, 210
    vpternlogq xmm15, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm16
    vmovdqa64 xmm26, xmm1
    vpternlogq xmm16, xmm1, xmm11, 210
    vpternlogq xmm1, xmm11, xmm21, 210
    vpternlogq xmm11, xmm21, xmm6, 210
    vpternlogq xmm21, xmm6, xmm25, 210
    vpternlogq xmm6, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm7
    vmovdqa64 xmm26, xmm17
    vpternlogq xmm7, xmm17, xmm2, 210
    vpternlogq xmm17, xmm2, xmm12, 210
    vpternlogq xmm2, xmm12, xmm22, 210
    vpternlogq xmm12, xmm22, xmm25, 210
    vpternlogq xmm22, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm23
    vmovdqa64 xmm26, xmm8
    vpternlogq xmm23, xmm8, xmm18, 210
    vpternlogq xmm8, xmm18, xmm3, 210
    vpternlogq xmm18, xmm3, xmm13, 210
    vpternlogq xmm3, xmm13, xmm25, 210
    vpternlogq xmm13, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm14
    vmovdqa64 xmm26, xmm24
    vpternlogq xmm14, xmm24, xmm9, 210
    vpternlogq xmm24, xmm9, xmm19, 210
    vpternlogq xmm9, xmm19, xmm4, 210
    vpternlogq xmm19, xmm4, xmm25, 210
    vpternlogq xmm4, xmm25, xmm26, 210
    vmovq xmm30, QWORD PTR [rdx + 176]
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm25, xmm0, xmm16
    vpternlogq xmm25, xmm7, xmm23, 150
    vpxorq xmm25, xmm25, xmm14
    vpxorq xmm26, xmm10, xmm1
    vpternlogq xmm26, xmm17, xmm8, 150
    vpxorq xmm26, xmm26, xmm24
    vpxorq xmm27, xmm20, xmm11
    vpternlogq xmm27, xmm2, xmm18, 150
    vpxorq xmm27, xmm27, xmm9
    vpxorq xmm28, xmm5, xmm21
    vpternlogq xmm28, xmm12, xmm3, 150
    vpxorq xmm28, xmm28, xmm19
    vpxorq xmm29, xmm15, xmm6
    vpternlogq xmm29, xmm22, xmm13, 150
    vpxorq xmm29, xmm29, xmm4
    vprolq xmm30, xmm26, 1
    vpxorq xmm30, xmm30, xmm29
    vpxorq xmm0, xmm0, xmm30
    vpxorq xmm16, xmm16, xmm30
    vpxorq xmm7, xmm7, xmm30
    vpxorq xmm23, xmm23, xmm30
    vpxorq xmm14, xmm14, xmm30
    vprolq xmm30, xmm27, 1
    vpxorq xmm30, xmm30, xmm25
    vpxorq xmm10, xmm10, xmm30
    vpxorq xmm1, xmm1, xmm30
    vpxorq xmm17, xmm17, xmm30
    vpxorq xmm8, xmm8, xmm30
    vpxorq xmm24, xmm24, xmm30
    vprolq xmm30, xmm28, 1
    vpxorq xmm30, xmm30, xmm26
    vpxorq xmm20, xmm20, xmm30
    vpxorq xmm11, xmm11, xmm30
    vpxorq xmm2, xmm2, xmm30
    vpxorq xmm18, xmm18, xmm30
    vpxorq xmm9, xmm9, xmm30
    vprolq xmm30, xmm29, 1
    vpxorq xmm30, xmm30, xmm27
    vpxorq xmm5, xmm5, xmm30
    vpxorq xmm21, xmm21, xmm30
    vpxorq xmm12, xmm12, xmm30
    vpxorq xmm3, xmm3, xmm30
    vpxorq xmm19, xmm19, xmm30
    vprolq xmm30, xmm25, 1
    vpxorq xmm30, xmm30, xmm28
    vpxorq xmm15, xmm15, xmm30
    vpxorq xmm6, xmm6, xmm30
    vpxorq xmm22, xmm22, xmm30
    vpxorq xmm13, xmm13, xmm30
    vpxorq xmm4, xmm4, xmm30
    vprolq xmm10, xmm10, 1
    vprolq xmm20, xmm20, 62
    vprolq xmm5, xmm5, 28
    vprolq xmm15, xmm15, 27
    vprolq xmm16, xmm16, 36
    vprolq xmm1, xmm1, 44
    vprolq xmm11, xmm11, 6
    vprolq xmm21, xmm21, 55
    vprolq xmm6, xmm6, 20
    vprolq xmm7, xmm7, 3
    vprolq xmm17, xmm17, 10
    vprolq xmm2, xmm2, 43
    vprolq xmm12, xmm12, 25
    vprolq xmm22, xmm22, 39
    vprolq xmm23, xmm23, 41
    vprolq xmm8, xmm8, 45
    vprolq xmm18, xmm18, 15
    vprolq xmm3, xmm3, 21
    vprolq xmm13, xmm13, 8
    vprolq xmm14, xmm14, 18
    vprolq xmm24, xmm24, 2
    vprolq xmm9, xmm9, 61
    vprolq xmm19, xmm19, 56
    vprolq xmm4, xmm4, 14
    vmovdqa64 xmm25, xmm0
    vmovdqa64 xmm26, xmm1
    vpternlogq xmm0, xmm1, xmm2, 210
    vpternlogq xmm1, xmm2, xmm3, 210
    vpternlogq xmm2, xmm3, xmm4, 210
    vpternlogq xmm3, xmm4, xmm25, 210
    vpternlogq xmm4, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm5
    vmovdqa64 xmm26, xmm6
    vpternlogq xmm5, xmm6, xmm7, 210
    vpternlogq xmm6, xmm7, xmm8, 210
    vpternlogq xmm7, xmm8, xmm9, 210
    vpternlogq xmm8, xmm9, xmm25, 210
    vpternlogq xmm9, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm10
    vmovdqa64 xmm26, xmm11
    vpternlogq xmm10, xmm11, xmm12, 210
    vpternlogq xmm11, xmm12, xmm13, 210
    vpternlogq xmm12, xmm13, xmm14, 210
    vpternlogq xmm13, xmm14, xmm25, 210
    vpternlogq xmm14, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm15
    vmovdqa64 xmm26, xmm16
    vpternlogq xmm15, xmm16, xmm17, 210
    vpternlogq xmm16, xmm17, xmm18, 210
    vpternlogq xmm17, xmm18, xmm19, 210
    vpternlogq xmm18, xmm19, xmm25, 210
    vpternlogq xmm19, xmm25, xmm26, 210
    vmovdqa64 xmm25, xmm20
    vmovdqa64 xmm26, xmm21
    vpternlogq xmm20, xmm21, xmm22, 210
    vpternlogq xmm21, xmm22, xmm23, 210
    vpternlogq xmm22, xmm23, xmm24, 210
    vpternlogq xmm23, xmm24, xmm25, 210
    vpternlogq xmm24, xmm25, xmm26, 210
    vmovq xmm30, QWORD PTR [rdx + 184]
    vpxorq xmm0, xmm0, xmm30
    vmovq QWORD PTR [rcx], xmm0
    vmovq QWORD PTR [rcx + 8], xmm1
    vmovq QWORD PTR [rcx + 16], xmm2
    vmovq QWORD PTR [rcx + 24], xmm3
    vmovq QWORD PTR [rcx + 32], xmm4
    vmovq QWORD PTR [rcx + 40], xmm5
    vmovq QWORD PTR [rcx + 48], xmm6
    vmovq QWORD PTR [rcx + 56], xmm7
    vmovq QWORD PTR [rcx + 64], xmm8
    vmovq QWORD PTR [rcx + 72], xmm9
    vmovq QWORD PTR [rcx + 80], xmm10
    vmovq QWORD PTR [rcx + 88], xmm11
    vmovq QWORD PTR [rcx + 96], xmm12
    vmovq QWORD PTR [rcx + 104], xmm13
    vmovq QWORD PTR [rcx + 112], xmm14
    vmovq QWORD PTR [rcx + 120], xmm15
    vmovq QWORD PTR [rcx + 128], xmm16
    vmovq QWORD PTR [rcx + 136], xmm17
    vmovq QWORD PTR [rcx + 144], xmm18
    vmovq QWORD PTR [rcx + 152], xmm19
    vmovq QWORD PTR [rcx + 160], xmm20
    vmovq QWORD PTR [rcx + 168], xmm21
    vmovq QWORD PTR [rcx + 176], xmm22
    vmovq QWORD PTR [rcx + 184], xmm23
    vmovq QWORD PTR [rcx + 192], xmm24
    vpxord xmm0, xmm0, xmm0
    vpxord xmm1, xmm1, xmm1
    vpxord xmm2, xmm2, xmm2
    vpxord xmm3, xmm3, xmm3
    vpxord xmm4, xmm4, xmm4
    vpxord xmm5, xmm5, xmm5
    vpxord xmm6, xmm6, xmm6
    vpxord xmm7, xmm7, xmm7
    vpxord xmm8, xmm8, xmm8
    vpxord xmm9, xmm9, xmm9
    vpxord xmm10, xmm10, xmm10
    vpxord xmm11, xmm11, xmm11
    vpxord xmm12, xmm12, xmm12
    vpxord xmm13, xmm13, xmm13
    vpxord xmm14, xmm14, xmm14
    vpxord xmm15, xmm15, xmm15
    vpxord xmm16, xmm16, xmm16
    vpxord xmm17, xmm17, xmm17
    vpxord xmm18, xmm18, xmm18
    vpxord xmm19, xmm19, xmm19
    vpxord xmm20, xmm20, xmm20
    vpxord xmm21, xmm21, xmm21
    vpxord xmm22, xmm22, xmm22
    vpxord xmm23, xmm23, xmm23
    vpxord xmm24, xmm24, xmm24
    vpxord xmm25, xmm25, xmm25
    vpxord xmm26, xmm26, xmm26
    vpxord xmm27, xmm27, xmm27
    vpxord xmm28, xmm28, xmm28
    vpxord xmm29, xmm29, xmm29
    vpxord xmm30, xmm30, xmm30
    vmovdqu xmm6, XMMWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov QWORD PTR [rsp + 8], 0
    vmovdqu xmm7, XMMWORD PTR [rsp + 16]
    mov QWORD PTR [rsp + 16], 0
    mov QWORD PTR [rsp + 24], 0
    vmovdqu xmm8, XMMWORD PTR [rsp + 32]
    mov QWORD PTR [rsp + 32], 0
    mov QWORD PTR [rsp + 40], 0
    vmovdqu xmm9, XMMWORD PTR [rsp + 48]
    mov QWORD PTR [rsp + 48], 0
    mov QWORD PTR [rsp + 56], 0
    vmovdqu xmm10, XMMWORD PTR [rsp + 64]
    mov QWORD PTR [rsp + 64], 0
    mov QWORD PTR [rsp + 72], 0
    vmovdqu xmm11, XMMWORD PTR [rsp + 80]
    mov QWORD PTR [rsp + 80], 0
    mov QWORD PTR [rsp + 88], 0
    vmovdqu xmm12, XMMWORD PTR [rsp + 96]
    mov QWORD PTR [rsp + 96], 0
    mov QWORD PTR [rsp + 104], 0
    vmovdqu xmm13, XMMWORD PTR [rsp + 112]
    mov QWORD PTR [rsp + 112], 0
    mov QWORD PTR [rsp + 120], 0
    vmovdqu xmm14, XMMWORD PTR [rsp + 128]
    mov QWORD PTR [rsp + 128], 0
    mov QWORD PTR [rsp + 136], 0
    vmovdqu xmm15, XMMWORD PTR [rsp + 144]
    mov QWORD PTR [rsp + 144], 0
    mov QWORD PTR [rsp + 152], 0
    add rsp, 168
    xor rcx, rcx
    xor rdx, rdx
    vzeroupper
    ret
ohqc_keccak_f1600_avx512 ENDP

PUBLIC ohqc_keccak_f1600_avx2
ALIGN 16
ohqc_keccak_f1600_avx2 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 24
    mov QWORD PTR [rsp + 0], rdi
    mov QWORD PTR [rsp + 8], rsi
    mov rdi, rcx
    mov rsi, rdx
    mov r8, 24
ohqc_keccak_f1600_avx2_loop:
    mov r9, QWORD PTR [rdi]
    xor r9, QWORD PTR [rdi + 40]
    xor r9, QWORD PTR [rdi + 80]
    xor r9, QWORD PTR [rdi + 120]
    xor r9, QWORD PTR [rdi + 160]
    mov r10, QWORD PTR [rdi + 8]
    xor r10, QWORD PTR [rdi + 48]
    xor r10, QWORD PTR [rdi + 88]
    xor r10, QWORD PTR [rdi + 128]
    xor r10, QWORD PTR [rdi + 168]
    mov r11, QWORD PTR [rdi + 16]
    xor r11, QWORD PTR [rdi + 56]
    xor r11, QWORD PTR [rdi + 96]
    xor r11, QWORD PTR [rdi + 136]
    xor r11, QWORD PTR [rdi + 176]
    mov rax, QWORD PTR [rdi + 24]
    xor rax, QWORD PTR [rdi + 64]
    xor rax, QWORD PTR [rdi + 104]
    xor rax, QWORD PTR [rdi + 144]
    xor rax, QWORD PTR [rdi + 184]
    mov rcx, QWORD PTR [rdi + 32]
    xor rcx, QWORD PTR [rdi + 72]
    xor rcx, QWORD PTR [rdi + 112]
    xor rcx, QWORD PTR [rdi + 152]
    xor rcx, QWORD PTR [rdi + 192]
    mov rdx, r10
    rol rdx, 1
    xor rdx, rcx
    xor QWORD PTR [rdi], rdx
    xor QWORD PTR [rdi + 40], rdx
    xor QWORD PTR [rdi + 80], rdx
    xor QWORD PTR [rdi + 120], rdx
    xor QWORD PTR [rdi + 160], rdx
    mov rdx, r11
    rol rdx, 1
    xor rdx, r9
    xor QWORD PTR [rdi + 8], rdx
    xor QWORD PTR [rdi + 48], rdx
    xor QWORD PTR [rdi + 88], rdx
    xor QWORD PTR [rdi + 128], rdx
    xor QWORD PTR [rdi + 168], rdx
    mov rdx, rax
    rol rdx, 1
    xor rdx, r10
    xor QWORD PTR [rdi + 16], rdx
    xor QWORD PTR [rdi + 56], rdx
    xor QWORD PTR [rdi + 96], rdx
    xor QWORD PTR [rdi + 136], rdx
    xor QWORD PTR [rdi + 176], rdx
    mov rdx, rcx
    rol rdx, 1
    xor rdx, r11
    xor QWORD PTR [rdi + 24], rdx
    xor QWORD PTR [rdi + 64], rdx
    xor QWORD PTR [rdi + 104], rdx
    xor QWORD PTR [rdi + 144], rdx
    xor QWORD PTR [rdi + 184], rdx
    mov rdx, r9
    rol rdx, 1
    xor rdx, rax
    xor QWORD PTR [rdi + 32], rdx
    xor QWORD PTR [rdi + 72], rdx
    xor QWORD PTR [rdi + 112], rdx
    xor QWORD PTR [rdi + 152], rdx
    xor QWORD PTR [rdi + 192], rdx
    mov r9, QWORD PTR [rdi + 8]
    rol r9, 1
    mov r10, QWORD PTR [rdi + 48]
    rol r10, 44
    mov QWORD PTR [rdi + 8], r10
    mov r10, QWORD PTR [rdi + 72]
    rol r10, 20
    mov QWORD PTR [rdi + 48], r10
    mov r10, QWORD PTR [rdi + 176]
    rol r10, 61
    mov QWORD PTR [rdi + 72], r10
    mov r10, QWORD PTR [rdi + 112]
    rol r10, 39
    mov QWORD PTR [rdi + 176], r10
    mov r10, QWORD PTR [rdi + 160]
    rol r10, 18
    mov QWORD PTR [rdi + 112], r10
    mov r10, QWORD PTR [rdi + 16]
    rol r10, 62
    mov QWORD PTR [rdi + 160], r10
    mov r10, QWORD PTR [rdi + 96]
    rol r10, 43
    mov QWORD PTR [rdi + 16], r10
    mov r10, QWORD PTR [rdi + 104]
    rol r10, 25
    mov QWORD PTR [rdi + 96], r10
    mov r10, QWORD PTR [rdi + 152]
    rol r10, 8
    mov QWORD PTR [rdi + 104], r10
    mov r10, QWORD PTR [rdi + 184]
    rol r10, 56
    mov QWORD PTR [rdi + 152], r10
    mov r10, QWORD PTR [rdi + 120]
    rol r10, 41
    mov QWORD PTR [rdi + 184], r10
    mov r10, QWORD PTR [rdi + 32]
    rol r10, 27
    mov QWORD PTR [rdi + 120], r10
    mov r10, QWORD PTR [rdi + 192]
    rol r10, 14
    mov QWORD PTR [rdi + 32], r10
    mov r10, QWORD PTR [rdi + 168]
    rol r10, 2
    mov QWORD PTR [rdi + 192], r10
    mov r10, QWORD PTR [rdi + 64]
    rol r10, 55
    mov QWORD PTR [rdi + 168], r10
    mov r10, QWORD PTR [rdi + 128]
    rol r10, 45
    mov QWORD PTR [rdi + 64], r10
    mov r10, QWORD PTR [rdi + 40]
    rol r10, 36
    mov QWORD PTR [rdi + 128], r10
    mov r10, QWORD PTR [rdi + 24]
    rol r10, 28
    mov QWORD PTR [rdi + 40], r10
    mov r10, QWORD PTR [rdi + 144]
    rol r10, 21
    mov QWORD PTR [rdi + 24], r10
    mov r10, QWORD PTR [rdi + 136]
    rol r10, 15
    mov QWORD PTR [rdi + 144], r10
    mov r10, QWORD PTR [rdi + 88]
    rol r10, 10
    mov QWORD PTR [rdi + 136], r10
    mov r10, QWORD PTR [rdi + 56]
    rol r10, 6
    mov QWORD PTR [rdi + 88], r10
    mov r10, QWORD PTR [rdi + 80]
    rol r10, 3
    mov QWORD PTR [rdi + 56], r10
    mov QWORD PTR [rdi + 80], r9
    mov r9, QWORD PTR [rdi]
    mov r10, QWORD PTR [rdi + 8]
    mov r11, QWORD PTR [rdi + 16]
    mov rax, QWORD PTR [rdi + 24]
    mov rcx, QWORD PTR [rdi + 32]
    andn rdx, r10, r11
    xor rdx, r9
    mov QWORD PTR [rdi], rdx
    andn rdx, r11, rax
    xor rdx, r10
    mov QWORD PTR [rdi + 8], rdx
    andn rdx, rax, rcx
    xor rdx, r11
    mov QWORD PTR [rdi + 16], rdx
    andn rdx, rcx, r9
    xor rdx, rax
    mov QWORD PTR [rdi + 24], rdx
    andn rdx, r9, r10
    xor rdx, rcx
    mov QWORD PTR [rdi + 32], rdx
    mov r9, QWORD PTR [rdi + 40]
    mov r10, QWORD PTR [rdi + 48]
    mov r11, QWORD PTR [rdi + 56]
    mov rax, QWORD PTR [rdi + 64]
    mov rcx, QWORD PTR [rdi + 72]
    andn rdx, r10, r11
    xor rdx, r9
    mov QWORD PTR [rdi + 40], rdx
    andn rdx, r11, rax
    xor rdx, r10
    mov QWORD PTR [rdi + 48], rdx
    andn rdx, rax, rcx
    xor rdx, r11
    mov QWORD PTR [rdi + 56], rdx
    andn rdx, rcx, r9
    xor rdx, rax
    mov QWORD PTR [rdi + 64], rdx
    andn rdx, r9, r10
    xor rdx, rcx
    mov QWORD PTR [rdi + 72], rdx
    mov r9, QWORD PTR [rdi + 80]
    mov r10, QWORD PTR [rdi + 88]
    mov r11, QWORD PTR [rdi + 96]
    mov rax, QWORD PTR [rdi + 104]
    mov rcx, QWORD PTR [rdi + 112]
    andn rdx, r10, r11
    xor rdx, r9
    mov QWORD PTR [rdi + 80], rdx
    andn rdx, r11, rax
    xor rdx, r10
    mov QWORD PTR [rdi + 88], rdx
    andn rdx, rax, rcx
    xor rdx, r11
    mov QWORD PTR [rdi + 96], rdx
    andn rdx, rcx, r9
    xor rdx, rax
    mov QWORD PTR [rdi + 104], rdx
    andn rdx, r9, r10
    xor rdx, rcx
    mov QWORD PTR [rdi + 112], rdx
    mov r9, QWORD PTR [rdi + 120]
    mov r10, QWORD PTR [rdi + 128]
    mov r11, QWORD PTR [rdi + 136]
    mov rax, QWORD PTR [rdi + 144]
    mov rcx, QWORD PTR [rdi + 152]
    andn rdx, r10, r11
    xor rdx, r9
    mov QWORD PTR [rdi + 120], rdx
    andn rdx, r11, rax
    xor rdx, r10
    mov QWORD PTR [rdi + 128], rdx
    andn rdx, rax, rcx
    xor rdx, r11
    mov QWORD PTR [rdi + 136], rdx
    andn rdx, rcx, r9
    xor rdx, rax
    mov QWORD PTR [rdi + 144], rdx
    andn rdx, r9, r10
    xor rdx, rcx
    mov QWORD PTR [rdi + 152], rdx
    mov r9, QWORD PTR [rdi + 160]
    mov r10, QWORD PTR [rdi + 168]
    mov r11, QWORD PTR [rdi + 176]
    mov rax, QWORD PTR [rdi + 184]
    mov rcx, QWORD PTR [rdi + 192]
    andn rdx, r10, r11
    xor rdx, r9
    mov QWORD PTR [rdi + 160], rdx
    andn rdx, r11, rax
    xor rdx, r10
    mov QWORD PTR [rdi + 168], rdx
    andn rdx, rax, rcx
    xor rdx, r11
    mov QWORD PTR [rdi + 176], rdx
    andn rdx, rcx, r9
    xor rdx, rax
    mov QWORD PTR [rdi + 184], rdx
    andn rdx, r9, r10
    xor rdx, rcx
    mov QWORD PTR [rdi + 192], rdx
    mov rax, QWORD PTR [rsi]
    xor QWORD PTR [rdi], rax
    add rsi, 8
    dec r8
    jnz ohqc_keccak_f1600_avx2_loop
    mov rdi, QWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov rsi, QWORD PTR [rsp + 8]
    mov QWORD PTR [rsp + 8], 0
    add rsp, 24
    xor r10, r10
    xor r11, r11
    xor r8, r8
    xor r9, r9
    xor rax, rax
    xor rcx, rcx
    xor rdx, rdx
    ret
ohqc_keccak_f1600_avx2 ENDP

PUBLIC ohqc_keccak_f1600_gpr_amd64
ALIGN 16
ohqc_keccak_f1600_gpr_amd64 PROC
    db 0F3h, 00Fh, 01Eh, 0FAh ; endbr64
    sub rsp, 24
    mov QWORD PTR [rsp + 0], rdi
    mov QWORD PTR [rsp + 8], rsi
    mov rdi, rcx
    mov rsi, rdx
    mov r8, 24
ohqc_keccak_f1600_gpr_amd64_loop:
    mov r9, QWORD PTR [rdi]
    xor r9, QWORD PTR [rdi + 40]
    xor r9, QWORD PTR [rdi + 80]
    xor r9, QWORD PTR [rdi + 120]
    xor r9, QWORD PTR [rdi + 160]
    mov r10, QWORD PTR [rdi + 8]
    xor r10, QWORD PTR [rdi + 48]
    xor r10, QWORD PTR [rdi + 88]
    xor r10, QWORD PTR [rdi + 128]
    xor r10, QWORD PTR [rdi + 168]
    mov r11, QWORD PTR [rdi + 16]
    xor r11, QWORD PTR [rdi + 56]
    xor r11, QWORD PTR [rdi + 96]
    xor r11, QWORD PTR [rdi + 136]
    xor r11, QWORD PTR [rdi + 176]
    mov rax, QWORD PTR [rdi + 24]
    xor rax, QWORD PTR [rdi + 64]
    xor rax, QWORD PTR [rdi + 104]
    xor rax, QWORD PTR [rdi + 144]
    xor rax, QWORD PTR [rdi + 184]
    mov rcx, QWORD PTR [rdi + 32]
    xor rcx, QWORD PTR [rdi + 72]
    xor rcx, QWORD PTR [rdi + 112]
    xor rcx, QWORD PTR [rdi + 152]
    xor rcx, QWORD PTR [rdi + 192]
    mov rdx, r10
    rol rdx, 1
    xor rdx, rcx
    xor QWORD PTR [rdi], rdx
    xor QWORD PTR [rdi + 40], rdx
    xor QWORD PTR [rdi + 80], rdx
    xor QWORD PTR [rdi + 120], rdx
    xor QWORD PTR [rdi + 160], rdx
    mov rdx, r11
    rol rdx, 1
    xor rdx, r9
    xor QWORD PTR [rdi + 8], rdx
    xor QWORD PTR [rdi + 48], rdx
    xor QWORD PTR [rdi + 88], rdx
    xor QWORD PTR [rdi + 128], rdx
    xor QWORD PTR [rdi + 168], rdx
    mov rdx, rax
    rol rdx, 1
    xor rdx, r10
    xor QWORD PTR [rdi + 16], rdx
    xor QWORD PTR [rdi + 56], rdx
    xor QWORD PTR [rdi + 96], rdx
    xor QWORD PTR [rdi + 136], rdx
    xor QWORD PTR [rdi + 176], rdx
    mov rdx, rcx
    rol rdx, 1
    xor rdx, r11
    xor QWORD PTR [rdi + 24], rdx
    xor QWORD PTR [rdi + 64], rdx
    xor QWORD PTR [rdi + 104], rdx
    xor QWORD PTR [rdi + 144], rdx
    xor QWORD PTR [rdi + 184], rdx
    mov rdx, r9
    rol rdx, 1
    xor rdx, rax
    xor QWORD PTR [rdi + 32], rdx
    xor QWORD PTR [rdi + 72], rdx
    xor QWORD PTR [rdi + 112], rdx
    xor QWORD PTR [rdi + 152], rdx
    xor QWORD PTR [rdi + 192], rdx
    mov r9, QWORD PTR [rdi + 8]
    rol r9, 1
    mov r10, QWORD PTR [rdi + 48]
    rol r10, 44
    mov QWORD PTR [rdi + 8], r10
    mov r10, QWORD PTR [rdi + 72]
    rol r10, 20
    mov QWORD PTR [rdi + 48], r10
    mov r10, QWORD PTR [rdi + 176]
    rol r10, 61
    mov QWORD PTR [rdi + 72], r10
    mov r10, QWORD PTR [rdi + 112]
    rol r10, 39
    mov QWORD PTR [rdi + 176], r10
    mov r10, QWORD PTR [rdi + 160]
    rol r10, 18
    mov QWORD PTR [rdi + 112], r10
    mov r10, QWORD PTR [rdi + 16]
    rol r10, 62
    mov QWORD PTR [rdi + 160], r10
    mov r10, QWORD PTR [rdi + 96]
    rol r10, 43
    mov QWORD PTR [rdi + 16], r10
    mov r10, QWORD PTR [rdi + 104]
    rol r10, 25
    mov QWORD PTR [rdi + 96], r10
    mov r10, QWORD PTR [rdi + 152]
    rol r10, 8
    mov QWORD PTR [rdi + 104], r10
    mov r10, QWORD PTR [rdi + 184]
    rol r10, 56
    mov QWORD PTR [rdi + 152], r10
    mov r10, QWORD PTR [rdi + 120]
    rol r10, 41
    mov QWORD PTR [rdi + 184], r10
    mov r10, QWORD PTR [rdi + 32]
    rol r10, 27
    mov QWORD PTR [rdi + 120], r10
    mov r10, QWORD PTR [rdi + 192]
    rol r10, 14
    mov QWORD PTR [rdi + 32], r10
    mov r10, QWORD PTR [rdi + 168]
    rol r10, 2
    mov QWORD PTR [rdi + 192], r10
    mov r10, QWORD PTR [rdi + 64]
    rol r10, 55
    mov QWORD PTR [rdi + 168], r10
    mov r10, QWORD PTR [rdi + 128]
    rol r10, 45
    mov QWORD PTR [rdi + 64], r10
    mov r10, QWORD PTR [rdi + 40]
    rol r10, 36
    mov QWORD PTR [rdi + 128], r10
    mov r10, QWORD PTR [rdi + 24]
    rol r10, 28
    mov QWORD PTR [rdi + 40], r10
    mov r10, QWORD PTR [rdi + 144]
    rol r10, 21
    mov QWORD PTR [rdi + 24], r10
    mov r10, QWORD PTR [rdi + 136]
    rol r10, 15
    mov QWORD PTR [rdi + 144], r10
    mov r10, QWORD PTR [rdi + 88]
    rol r10, 10
    mov QWORD PTR [rdi + 136], r10
    mov r10, QWORD PTR [rdi + 56]
    rol r10, 6
    mov QWORD PTR [rdi + 88], r10
    mov r10, QWORD PTR [rdi + 80]
    rol r10, 3
    mov QWORD PTR [rdi + 56], r10
    mov QWORD PTR [rdi + 80], r9
    mov r9, QWORD PTR [rdi]
    mov r10, QWORD PTR [rdi + 8]
    mov r11, QWORD PTR [rdi + 16]
    mov rax, QWORD PTR [rdi + 24]
    mov rcx, QWORD PTR [rdi + 32]
    mov rdx, r10
    not rdx
    and rdx, r11
    xor rdx, r9
    mov QWORD PTR [rdi], rdx
    mov rdx, r11
    not rdx
    and rdx, rax
    xor rdx, r10
    mov QWORD PTR [rdi + 8], rdx
    mov rdx, rax
    not rdx
    and rdx, rcx
    xor rdx, r11
    mov QWORD PTR [rdi + 16], rdx
    mov rdx, rcx
    not rdx
    and rdx, r9
    xor rdx, rax
    mov QWORD PTR [rdi + 24], rdx
    mov rdx, r9
    not rdx
    and rdx, r10
    xor rdx, rcx
    mov QWORD PTR [rdi + 32], rdx
    mov r9, QWORD PTR [rdi + 40]
    mov r10, QWORD PTR [rdi + 48]
    mov r11, QWORD PTR [rdi + 56]
    mov rax, QWORD PTR [rdi + 64]
    mov rcx, QWORD PTR [rdi + 72]
    mov rdx, r10
    not rdx
    and rdx, r11
    xor rdx, r9
    mov QWORD PTR [rdi + 40], rdx
    mov rdx, r11
    not rdx
    and rdx, rax
    xor rdx, r10
    mov QWORD PTR [rdi + 48], rdx
    mov rdx, rax
    not rdx
    and rdx, rcx
    xor rdx, r11
    mov QWORD PTR [rdi + 56], rdx
    mov rdx, rcx
    not rdx
    and rdx, r9
    xor rdx, rax
    mov QWORD PTR [rdi + 64], rdx
    mov rdx, r9
    not rdx
    and rdx, r10
    xor rdx, rcx
    mov QWORD PTR [rdi + 72], rdx
    mov r9, QWORD PTR [rdi + 80]
    mov r10, QWORD PTR [rdi + 88]
    mov r11, QWORD PTR [rdi + 96]
    mov rax, QWORD PTR [rdi + 104]
    mov rcx, QWORD PTR [rdi + 112]
    mov rdx, r10
    not rdx
    and rdx, r11
    xor rdx, r9
    mov QWORD PTR [rdi + 80], rdx
    mov rdx, r11
    not rdx
    and rdx, rax
    xor rdx, r10
    mov QWORD PTR [rdi + 88], rdx
    mov rdx, rax
    not rdx
    and rdx, rcx
    xor rdx, r11
    mov QWORD PTR [rdi + 96], rdx
    mov rdx, rcx
    not rdx
    and rdx, r9
    xor rdx, rax
    mov QWORD PTR [rdi + 104], rdx
    mov rdx, r9
    not rdx
    and rdx, r10
    xor rdx, rcx
    mov QWORD PTR [rdi + 112], rdx
    mov r9, QWORD PTR [rdi + 120]
    mov r10, QWORD PTR [rdi + 128]
    mov r11, QWORD PTR [rdi + 136]
    mov rax, QWORD PTR [rdi + 144]
    mov rcx, QWORD PTR [rdi + 152]
    mov rdx, r10
    not rdx
    and rdx, r11
    xor rdx, r9
    mov QWORD PTR [rdi + 120], rdx
    mov rdx, r11
    not rdx
    and rdx, rax
    xor rdx, r10
    mov QWORD PTR [rdi + 128], rdx
    mov rdx, rax
    not rdx
    and rdx, rcx
    xor rdx, r11
    mov QWORD PTR [rdi + 136], rdx
    mov rdx, rcx
    not rdx
    and rdx, r9
    xor rdx, rax
    mov QWORD PTR [rdi + 144], rdx
    mov rdx, r9
    not rdx
    and rdx, r10
    xor rdx, rcx
    mov QWORD PTR [rdi + 152], rdx
    mov r9, QWORD PTR [rdi + 160]
    mov r10, QWORD PTR [rdi + 168]
    mov r11, QWORD PTR [rdi + 176]
    mov rax, QWORD PTR [rdi + 184]
    mov rcx, QWORD PTR [rdi + 192]
    mov rdx, r10
    not rdx
    and rdx, r11
    xor rdx, r9
    mov QWORD PTR [rdi + 160], rdx
    mov rdx, r11
    not rdx
    and rdx, rax
    xor rdx, r10
    mov QWORD PTR [rdi + 168], rdx
    mov rdx, rax
    not rdx
    and rdx, rcx
    xor rdx, r11
    mov QWORD PTR [rdi + 176], rdx
    mov rdx, rcx
    not rdx
    and rdx, r9
    xor rdx, rax
    mov QWORD PTR [rdi + 184], rdx
    mov rdx, r9
    not rdx
    and rdx, r10
    xor rdx, rcx
    mov QWORD PTR [rdi + 192], rdx
    mov rax, QWORD PTR [rsi]
    xor QWORD PTR [rdi], rax
    add rsi, 8
    dec r8
    jnz ohqc_keccak_f1600_gpr_amd64_loop
    mov rdi, QWORD PTR [rsp + 0]
    mov QWORD PTR [rsp + 0], 0
    mov rsi, QWORD PTR [rsp + 8]
    mov QWORD PTR [rsp + 8], 0
    add rsp, 24
    xor r10, r10
    xor r11, r11
    xor r8, r8
    xor r9, r9
    xor rax, rax
    xor rcx, rcx
    xor rdx, rdx
    ret
ohqc_keccak_f1600_gpr_amd64 ENDP

END
