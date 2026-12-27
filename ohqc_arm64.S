/*
 * Copyright (c) 2026 Andrey Kuvshinov
 *
 * Dual-licensed under Apache-2.0 OR MIT.
 * See LICENSE-APACHE and LICENSE-MIT for details.
 */

#if !defined(OHQC_PUREC_ONLY) && !defined(OHQC_FORCE_PORTABLE) && \
    (defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64))
#include "asm_abi.h"

#if !defined(__APPLE__)
.arch armv8-a+crypto
#endif
.text

OHQC_FUNC_START(ohqc_clmul_batch2x2_arm64)
    eor v16.16b, v16.16b, v16.16b
    cbz x3, .Lclmul_arm64_done
.Lclmul_arm64_loop:
    ld1 { v0.16b }, [x1], #16
    ld1 { v1.16b }, [x2], #16
    pmull v2.1q, v0.1d, v1.1d
    pmull2 v3.1q, v0.2d, v1.2d
    ext v4.16b, v0.16b, v16.16b, #8
    eor v4.16b, v4.16b, v0.16b
    ext v5.16b, v1.16b, v16.16b, #8
    eor v5.16b, v5.16b, v1.16b
    pmull v4.1q, v4.1d, v5.1d
    eor v4.16b, v4.16b, v2.16b
    eor v4.16b, v4.16b, v3.16b
    ext v5.16b, v16.16b, v4.16b, #8
    eor v2.16b, v2.16b, v5.16b
    ext v4.16b, v4.16b, v16.16b, #8
    eor v3.16b, v3.16b, v4.16b
    st1 { v2.16b, v3.16b }, [x0], #32
    subs x3, x3, #1
    b.ne .Lclmul_arm64_loop
.Lclmul_arm64_done:
    eor v0.16b, v0.16b, v0.16b
    eor v1.16b, v1.16b, v1.16b
    eor v2.16b, v2.16b, v2.16b
    eor v3.16b, v3.16b, v3.16b
    eor v4.16b, v4.16b, v4.16b
    eor v5.16b, v5.16b, v5.16b
    eor v16.16b, v16.16b, v16.16b
    mov x0, xzr
    mov x1, xzr
    mov x2, xzr
    mov x3, xzr
    ret
OHQC_FUNC_END(ohqc_clmul_batch2x2_arm64)

OHQC_FUNC_START(ohqc_poly_xor_arm64)
.Lpoly_xor_arm64_loop8:
    cmp x2, #8
    b.lo .Lpoly_xor_arm64_loop2
    ld1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x1], #64
    ld1 { v4.16b, v5.16b, v6.16b, v7.16b }, [x0]
    eor v4.16b, v4.16b, v0.16b
    eor v5.16b, v5.16b, v1.16b
    eor v6.16b, v6.16b, v2.16b
    eor v7.16b, v7.16b, v3.16b
    st1 { v4.16b, v5.16b, v6.16b, v7.16b }, [x0], #64
    sub x2, x2, #8
    b .Lpoly_xor_arm64_loop8
.Lpoly_xor_arm64_loop2:
    cmp x2, #2
    b.lo .Lpoly_xor_arm64_tail
    ld1 { v0.16b }, [x1], #16
    ld1 { v1.16b }, [x0]
    eor v1.16b, v1.16b, v0.16b
    st1 { v1.16b }, [x0], #16
    sub x2, x2, #2
    b .Lpoly_xor_arm64_loop2
.Lpoly_xor_arm64_tail:
    cbz x2, .Lpoly_xor_arm64_done
    ldr x3, [x1]
    ldr x4, [x0]
    eor x4, x4, x3
    str x4, [x0]
.Lpoly_xor_arm64_done:
    eor v0.16b, v0.16b, v0.16b
    eor v1.16b, v1.16b, v1.16b
    eor v2.16b, v2.16b, v2.16b
    eor v3.16b, v3.16b, v3.16b
    eor v4.16b, v4.16b, v4.16b
    eor v5.16b, v5.16b, v5.16b
    eor v6.16b, v6.16b, v6.16b
    eor v7.16b, v7.16b, v7.16b
    mov x0, xzr
    mov x1, xzr
    mov x2, xzr
    mov x3, xzr
    mov x4, xzr
    ret
OHQC_FUNC_END(ohqc_poly_xor_arm64)

OHQC_FUNC_START(ohqc_origami_permute512_arm64)
    ldp x2, x3, [x0, #0]
    ldp x4, x5, [x0, #16]
    ldp x6, x7, [x0, #32]
    ldp x8, x9, [x0, #48]
    mov x10, #16
.Lorigami_arm64_loop:
    ldr x11, [x1, #0]
    eor x2, x2, x11
    mul x12, x2, x2
    ldr x11, [x1, #64]
    orr x12, x12, x11
    add x2, x2, x12
    rbit x2, x2
    ldr x11, [x1, #128]
    ldr x12, [x1, #192]
    sub x12, x12, x2
    cmp x2, x11
    csel x2, x12, x2, lo
    ldr x11, [x1, #8]
    eor x3, x3, x11
    mul x12, x3, x3
    ldr x11, [x1, #72]
    orr x12, x12, x11
    add x3, x3, x12
    rbit x3, x3
    ror x3, x3, #53
    ldr x11, [x1, #136]
    ldr x12, [x1, #200]
    sub x12, x12, x3
    cmp x3, x11
    csel x3, x12, x3, lo
    ldr x11, [x1, #16]
    eor x4, x4, x11
    mul x12, x4, x4
    ldr x11, [x1, #80]
    orr x12, x12, x11
    add x4, x4, x12
    rbit x4, x4
    ror x4, x4, #41
    ldr x11, [x1, #144]
    ldr x12, [x1, #208]
    sub x12, x12, x4
    cmp x4, x11
    csel x4, x12, x4, lo
    ldr x11, [x1, #24]
    eor x5, x5, x11
    mul x12, x5, x5
    ldr x11, [x1, #88]
    orr x12, x12, x11
    add x5, x5, x12
    rbit x5, x5
    ror x5, x5, #27
    ldr x11, [x1, #152]
    ldr x12, [x1, #216]
    sub x12, x12, x5
    cmp x5, x11
    csel x5, x12, x5, lo
    ldr x11, [x1, #32]
    eor x6, x6, x11
    mul x12, x6, x6
    ldr x11, [x1, #96]
    orr x12, x12, x11
    add x6, x6, x12
    rbit x6, x6
    ror x6, x6, #57
    ldr x11, [x1, #160]
    ldr x12, [x1, #224]
    sub x12, x12, x6
    cmp x6, x11
    csel x6, x12, x6, lo
    ldr x11, [x1, #40]
    eor x7, x7, x11
    mul x12, x7, x7
    ldr x11, [x1, #104]
    orr x12, x12, x11
    add x7, x7, x12
    rbit x7, x7
    ror x7, x7, #45
    ldr x11, [x1, #168]
    ldr x12, [x1, #232]
    sub x12, x12, x7
    cmp x7, x11
    csel x7, x12, x7, lo
    ldr x11, [x1, #48]
    eor x8, x8, x11
    mul x12, x8, x8
    ldr x11, [x1, #112]
    orr x12, x12, x11
    add x8, x8, x12
    rbit x8, x8
    ror x8, x8, #33
    ldr x11, [x1, #176]
    ldr x12, [x1, #240]
    sub x12, x12, x8
    cmp x8, x11
    csel x8, x12, x8, lo
    ldr x11, [x1, #56]
    eor x9, x9, x11
    mul x12, x9, x9
    ldr x11, [x1, #120]
    orr x12, x12, x11
    add x9, x9, x12
    rbit x9, x9
    ror x9, x9, #21
    ldr x11, [x1, #184]
    ldr x12, [x1, #248]
    sub x12, x12, x9
    cmp x9, x11
    csel x9, x12, x9, lo
    ldr x11, [x1, #256]
    add x12, x2, x3
    cmp x12, x11
    csel x13, x3, x2, lo
    csel x3, x2, x3, lo
    add x2, x13, x3
    eor x3, x2, x3, ror #51
    add x12, x4, x5
    cmp x12, x11
    csel x13, x5, x4, lo
    csel x5, x4, x5, lo
    add x4, x13, x5
    eor x5, x4, x5, ror #35
    add x12, x6, x7
    cmp x12, x11
    csel x13, x7, x6, lo
    csel x7, x6, x7, lo
    add x6, x13, x7
    eor x7, x6, x7, ror #23
    add x12, x8, x9
    cmp x12, x11
    csel x13, x9, x8, lo
    csel x9, x8, x9, lo
    add x8, x13, x9
    eor x9, x8, x9, ror #11
    add x2, x2, x4
    eor x4, x2, x4, ror #47
    add x3, x3, x5
    eor x5, x3, x5, ror #33
    add x6, x6, x8
    eor x8, x6, x8, ror #17
    add x7, x7, x9
    eor x9, x7, x9, ror #5
    add x2, x2, x6
    eor x6, x2, x6, ror #45
    add x3, x3, x7
    eor x7, x3, x7, ror #27
    add x4, x4, x8
    eor x8, x4, x8, ror #21
    add x5, x5, x9
    eor x9, x5, x9, ror #3
    add x1, x1, #320
    subs x10, x10, #1
    b.ne .Lorigami_arm64_loop
    stp x2, x3, [x0, #0]
    stp x4, x5, [x0, #16]
    stp x6, x7, [x0, #32]
    stp x8, x9, [x0, #48]
    mov x0, xzr
    mov x1, xzr
    mov x2, xzr
    mov x3, xzr
    mov x4, xzr
    mov x5, xzr
    mov x6, xzr
    mov x7, xzr
    mov x8, xzr
    mov x9, xzr
    mov x10, xzr
    mov x11, xzr
    mov x12, xzr
    mov x13, xzr
    ret
OHQC_FUNC_END(ohqc_origami_permute512_arm64)

OHQC_FUNC_START(ohqc_origami_absorb_arm64)
    cbz x2, .Labsorb_arm64_done
    ldp x4, x5, [x0, #0]
    ldp x6, x7, [x0, #16]
    ldp x8, x9, [x0, #32]
    ldp x10, x11, [x0, #48]
.Labsorb_arm64_blk:
    ldp x14, x15, [x1], #16
    eor x4, x4, x14
    eor x5, x5, x15
    ldp x14, x15, [x1], #16
    eor x6, x6, x14
    eor x7, x7, x15
    mov x12, x3
    mov x13, #16
.Labsorb_arm64_rnd:
    ldr x14, [x12, #0]
    eor x4, x4, x14
    mul x15, x4, x4
    ldr x14, [x12, #64]
    orr x15, x15, x14
    add x4, x4, x15
    rbit x4, x4
    ldr x14, [x12, #128]
    ldr x15, [x12, #192]
    sub x15, x15, x4
    cmp x4, x14
    csel x4, x15, x4, lo
    ldr x14, [x12, #8]
    eor x5, x5, x14
    mul x15, x5, x5
    ldr x14, [x12, #72]
    orr x15, x15, x14
    add x5, x5, x15
    rbit x5, x5
    ror x5, x5, #53
    ldr x14, [x12, #136]
    ldr x15, [x12, #200]
    sub x15, x15, x5
    cmp x5, x14
    csel x5, x15, x5, lo
    ldr x14, [x12, #16]
    eor x6, x6, x14
    mul x15, x6, x6
    ldr x14, [x12, #80]
    orr x15, x15, x14
    add x6, x6, x15
    rbit x6, x6
    ror x6, x6, #41
    ldr x14, [x12, #144]
    ldr x15, [x12, #208]
    sub x15, x15, x6
    cmp x6, x14
    csel x6, x15, x6, lo
    ldr x14, [x12, #24]
    eor x7, x7, x14
    mul x15, x7, x7
    ldr x14, [x12, #88]
    orr x15, x15, x14
    add x7, x7, x15
    rbit x7, x7
    ror x7, x7, #27
    ldr x14, [x12, #152]
    ldr x15, [x12, #216]
    sub x15, x15, x7
    cmp x7, x14
    csel x7, x15, x7, lo
    ldr x14, [x12, #32]
    eor x8, x8, x14
    mul x15, x8, x8
    ldr x14, [x12, #96]
    orr x15, x15, x14
    add x8, x8, x15
    rbit x8, x8
    ror x8, x8, #57
    ldr x14, [x12, #160]
    ldr x15, [x12, #224]
    sub x15, x15, x8
    cmp x8, x14
    csel x8, x15, x8, lo
    ldr x14, [x12, #40]
    eor x9, x9, x14
    mul x15, x9, x9
    ldr x14, [x12, #104]
    orr x15, x15, x14
    add x9, x9, x15
    rbit x9, x9
    ror x9, x9, #45
    ldr x14, [x12, #168]
    ldr x15, [x12, #232]
    sub x15, x15, x9
    cmp x9, x14
    csel x9, x15, x9, lo
    ldr x14, [x12, #48]
    eor x10, x10, x14
    mul x15, x10, x10
    ldr x14, [x12, #112]
    orr x15, x15, x14
    add x10, x10, x15
    rbit x10, x10
    ror x10, x10, #33
    ldr x14, [x12, #176]
    ldr x15, [x12, #240]
    sub x15, x15, x10
    cmp x10, x14
    csel x10, x15, x10, lo
    ldr x14, [x12, #56]
    eor x11, x11, x14
    mul x15, x11, x11
    ldr x14, [x12, #120]
    orr x15, x15, x14
    add x11, x11, x15
    rbit x11, x11
    ror x11, x11, #21
    ldr x14, [x12, #184]
    ldr x15, [x12, #248]
    sub x15, x15, x11
    cmp x11, x14
    csel x11, x15, x11, lo
    ldr x14, [x12, #256]
    add x15, x4, x5
    cmp x15, x14
    csel x5, x4, x5, lo
    mov x4, x15
    eor x5, x4, x5, ror #51
    add x15, x6, x7
    cmp x15, x14
    csel x7, x6, x7, lo
    mov x6, x15
    eor x7, x6, x7, ror #35
    add x15, x8, x9
    cmp x15, x14
    csel x9, x8, x9, lo
    mov x8, x15
    eor x9, x8, x9, ror #23
    add x15, x10, x11
    cmp x15, x14
    csel x11, x10, x11, lo
    mov x10, x15
    eor x11, x10, x11, ror #11
    add x4, x4, x6
    eor x6, x4, x6, ror #47
    add x5, x5, x7
    eor x7, x5, x7, ror #33
    add x8, x8, x10
    eor x10, x8, x10, ror #17
    add x9, x9, x11
    eor x11, x9, x11, ror #5
    add x4, x4, x8
    eor x8, x4, x8, ror #45
    add x5, x5, x9
    eor x9, x5, x9, ror #27
    add x6, x6, x10
    eor x10, x6, x10, ror #21
    add x7, x7, x11
    eor x11, x7, x11, ror #3
    add x12, x12, #320
    subs x13, x13, #1
    b.ne .Labsorb_arm64_rnd
    subs x2, x2, #1
    b.ne .Labsorb_arm64_blk
    stp x4, x5, [x0, #0]
    stp x6, x7, [x0, #16]
    stp x8, x9, [x0, #32]
    stp x10, x11, [x0, #48]
.Labsorb_arm64_done:
    mov x0, xzr
    mov x1, xzr
    mov x2, xzr
    mov x3, xzr
    mov x4, xzr
    mov x5, xzr
    mov x6, xzr
    mov x7, xzr
    mov x8, xzr
    mov x9, xzr
    mov x10, xzr
    mov x11, xzr
    mov x12, xzr
    mov x13, xzr
    mov x14, xzr
    mov x15, xzr
    ret
OHQC_FUNC_END(ohqc_origami_absorb_arm64)

OHQC_FUNC_START(ohqc_origami_counter_xor_arm64)
    cbz x3, .Lctr_arm64_done
.Lctr_arm64_blk:
    ldp x5, x6, [x0, #0]
    ldp x7, x8, [x0, #16]
    ldp x9, x10, [x0, #32]
    ldp x11, x12, [x0, #48]
    eor x9, x9, x2
    rbit x15, x2
    eor x10, x10, x15
    add x2, x2, #1
    mov x13, x4
    mov x14, #16
.Lctr_arm64_rnd:
    ldr x15, [x13, #0]
    eor x5, x5, x15
    mul x16, x5, x5
    ldr x15, [x13, #64]
    orr x16, x16, x15
    add x5, x5, x16
    rbit x5, x5
    ldr x15, [x13, #128]
    ldr x16, [x13, #192]
    sub x16, x16, x5
    cmp x5, x15
    csel x5, x16, x5, lo
    ldr x15, [x13, #8]
    eor x6, x6, x15
    mul x16, x6, x6
    ldr x15, [x13, #72]
    orr x16, x16, x15
    add x6, x6, x16
    rbit x6, x6
    ror x6, x6, #53
    ldr x15, [x13, #136]
    ldr x16, [x13, #200]
    sub x16, x16, x6
    cmp x6, x15
    csel x6, x16, x6, lo
    ldr x15, [x13, #16]
    eor x7, x7, x15
    mul x16, x7, x7
    ldr x15, [x13, #80]
    orr x16, x16, x15
    add x7, x7, x16
    rbit x7, x7
    ror x7, x7, #41
    ldr x15, [x13, #144]
    ldr x16, [x13, #208]
    sub x16, x16, x7
    cmp x7, x15
    csel x7, x16, x7, lo
    ldr x15, [x13, #24]
    eor x8, x8, x15
    mul x16, x8, x8
    ldr x15, [x13, #88]
    orr x16, x16, x15
    add x8, x8, x16
    rbit x8, x8
    ror x8, x8, #27
    ldr x15, [x13, #152]
    ldr x16, [x13, #216]
    sub x16, x16, x8
    cmp x8, x15
    csel x8, x16, x8, lo
    ldr x15, [x13, #32]
    eor x9, x9, x15
    mul x16, x9, x9
    ldr x15, [x13, #96]
    orr x16, x16, x15
    add x9, x9, x16
    rbit x9, x9
    ror x9, x9, #57
    ldr x15, [x13, #160]
    ldr x16, [x13, #224]
    sub x16, x16, x9
    cmp x9, x15
    csel x9, x16, x9, lo
    ldr x15, [x13, #40]
    eor x10, x10, x15
    mul x16, x10, x10
    ldr x15, [x13, #104]
    orr x16, x16, x15
    add x10, x10, x16
    rbit x10, x10
    ror x10, x10, #45
    ldr x15, [x13, #168]
    ldr x16, [x13, #232]
    sub x16, x16, x10
    cmp x10, x15
    csel x10, x16, x10, lo
    ldr x15, [x13, #48]
    eor x11, x11, x15
    mul x16, x11, x11
    ldr x15, [x13, #112]
    orr x16, x16, x15
    add x11, x11, x16
    rbit x11, x11
    ror x11, x11, #33
    ldr x15, [x13, #176]
    ldr x16, [x13, #240]
    sub x16, x16, x11
    cmp x11, x15
    csel x11, x16, x11, lo
    ldr x15, [x13, #56]
    eor x12, x12, x15
    mul x16, x12, x12
    ldr x15, [x13, #120]
    orr x16, x16, x15
    add x12, x12, x16
    rbit x12, x12
    ror x12, x12, #21
    ldr x15, [x13, #184]
    ldr x16, [x13, #248]
    sub x16, x16, x12
    cmp x12, x15
    csel x12, x16, x12, lo
    ldr x15, [x13, #256]
    add x16, x5, x6
    cmp x16, x15
    csel x6, x5, x6, lo
    mov x5, x16
    eor x6, x5, x6, ror #51
    add x16, x7, x8
    cmp x16, x15
    csel x8, x7, x8, lo
    mov x7, x16
    eor x8, x7, x8, ror #35
    add x16, x9, x10
    cmp x16, x15
    csel x10, x9, x10, lo
    mov x9, x16
    eor x10, x9, x10, ror #23
    add x16, x11, x12
    cmp x16, x15
    csel x12, x11, x12, lo
    mov x11, x16
    eor x12, x11, x12, ror #11
    add x5, x5, x7
    eor x7, x5, x7, ror #47
    add x6, x6, x8
    eor x8, x6, x8, ror #33
    add x9, x9, x11
    eor x11, x9, x11, ror #17
    add x10, x10, x12
    eor x12, x10, x12, ror #5
    add x5, x5, x9
    eor x9, x5, x9, ror #45
    add x6, x6, x10
    eor x10, x6, x10, ror #27
    add x7, x7, x11
    eor x11, x7, x11, ror #21
    add x8, x8, x12
    eor x12, x8, x12, ror #3
    add x13, x13, #320
    subs x14, x14, #1
    b.ne .Lctr_arm64_rnd
    ldp x15, x16, [x1, #0]
    eor x15, x15, x5
    eor x16, x16, x6
    stp x15, x16, [x1, #0]
    ldp x15, x16, [x1, #16]
    eor x15, x15, x7
    eor x16, x16, x8
    stp x15, x16, [x1, #16]
    add x1, x1, #32
    subs x3, x3, #1
    b.ne .Lctr_arm64_blk
.Lctr_arm64_done:
    mov x0, xzr
    mov x1, xzr
    mov x2, xzr
    mov x3, xzr
    mov x4, xzr
    mov x5, xzr
    mov x6, xzr
    mov x7, xzr
    mov x8, xzr
    mov x9, xzr
    mov x10, xzr
    mov x11, xzr
    mov x12, xzr
    mov x13, xzr
    mov x14, xzr
    mov x15, xzr
    mov x16, xzr
    ret
OHQC_FUNC_END(ohqc_origami_counter_xor_arm64)

OHQC_FUNC_START(ohqc_scatter_support_arm64)
    ld1 { v2.16b, v3.16b, v4.16b }, [x5]
    cbz x1, .Lscat_arm64_done
.Lscat_arm64_w_loop:
    eor v0.16b, v0.16b, v0.16b
    eor v1.16b, v1.16b, v1.16b
    cbz x4, .Lscat_arm64_store
    mov x6, x2
    mov x7, x3
    mov x8, x4
.Lscat_arm64_k_loop:
    ld1r { v5.4s }, [x6], #4
    ushll v5.2d, v5.2s, #0
    ld1r { v6.2d }, [x7], #8
    cmeq v16.2d, v5.2d, v2.2d
    cmeq v17.2d, v5.2d, v3.2d
    and v16.16b, v16.16b, v6.16b
    and v17.16b, v17.16b, v6.16b
    orr v0.16b, v0.16b, v16.16b
    orr v1.16b, v1.16b, v17.16b
    subs x8, x8, #1
    b.ne .Lscat_arm64_k_loop
.Lscat_arm64_store:
    st1 { v0.16b, v1.16b }, [x0], #32
    add v2.2d, v2.2d, v4.2d
    add v3.2d, v3.2d, v4.2d
    subs x1, x1, #1
    b.ne .Lscat_arm64_w_loop
.Lscat_arm64_done:
    eor v0.16b, v0.16b, v0.16b
    eor v1.16b, v1.16b, v1.16b
    eor v2.16b, v2.16b, v2.16b
    eor v3.16b, v3.16b, v3.16b
    eor v4.16b, v4.16b, v4.16b
    eor v5.16b, v5.16b, v5.16b
    eor v6.16b, v6.16b, v6.16b
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    mov x0, xzr
    mov x1, xzr
    mov x2, xzr
    mov x3, xzr
    mov x4, xzr
    mov x5, xzr
    mov x6, xzr
    mov x7, xzr
    mov x8, xzr
    ret
OHQC_FUNC_END(ohqc_scatter_support_arm64)

OHQC_FUNC_START(ohqc_scatter_butterfly_arm64)
    cmp x1, #0
    b.le .Lbf_arm64_done
    cmp x4, #3
    b.lt .Lbf_arm64_done
    cmp x5, #0
    b.le .Lbf_arm64_done

    eor v26.16b, v26.16b, v26.16b
    eor v27.16b, v27.16b, v27.16b

    mov x6, #1
    lsl x6, x6, x4
    add x7, x5, #3
    lsr x7, x7, #2
    lsl x7, x7, #2

    sub x4, x4, #1
.Lbf_arm64_stage_loop:
    cmp x4, #2
    b.lt .Lbf_arm64_stage1
    mov x8, #1
    lsl x8, x8, x4
    lsl x9, x8, #1
    mov x17, #1
    lsl x17, x17, #31
    orr x17, x17, x8
    dup v24.4s, w8
    dup v25.4s, w17

    cmp x8, x5
    csel x10, x7, x8, ge
    lsr x10, x10, #2

    mov x11, #0
.Lbf_arm64_base_loop:
    add x12, x3, x11, lsl #2
    add x13, x12, x8, lsl #2
    add x14, x2, x11, lsl #3
    add x15, x14, x8, lsl #3
    mov x16, x10
    cmp x16, #0
    b.le .Lbf_arm64_next_base

.Lbf_arm64_vec4_loop:
    ld1 { v0.4s }, [x12]
    ld1 { v1.4s }, [x13]
    cmtst v2.4s, v0.4s, v24.4s
    and v3.16b, v1.16b, v25.16b
    cmeq v3.4s, v3.4s, v26.4s
    orr v2.16b, v2.16b, v3.16b
    eor v4.16b, v0.16b, v1.16b
    and v4.16b, v4.16b, v2.16b
    eor v0.16b, v0.16b, v4.16b
    eor v1.16b, v1.16b, v4.16b
    st1 { v0.4s }, [x12], #16
    st1 { v1.4s }, [x13], #16

    zip1 v16.4s, v2.4s, v2.4s
    zip2 v17.4s, v2.4s, v2.4s
    ld1 { v18.2d, v19.2d }, [x14]
    ld1 { v20.2d, v21.2d }, [x15]
    eor v22.16b, v18.16b, v20.16b
    eor v23.16b, v19.16b, v21.16b
    and v22.16b, v22.16b, v16.16b
    and v23.16b, v23.16b, v17.16b
    eor v18.16b, v18.16b, v22.16b
    eor v20.16b, v20.16b, v22.16b
    eor v19.16b, v19.16b, v23.16b
    eor v21.16b, v21.16b, v23.16b
    st1 { v18.2d, v19.2d }, [x14], #32
    st1 { v20.2d, v21.2d }, [x15], #32

    subs x16, x16, #1
    b.ne .Lbf_arm64_vec4_loop

.Lbf_arm64_next_base:
    add x11, x11, x9
    cmp x11, x6
    b.lo .Lbf_arm64_base_loop
    sub x4, x4, #1
    b .Lbf_arm64_stage_loop

.Lbf_arm64_stage1:
    mov x8, #2
    mov x17, #1
    lsl x17, x17, #31
    orr x17, x17, x8
    dup v24.4s, w8
    dup v25.4s, w17
    mov x12, x3
    mov x14, x2
    lsr x16, x6, #2

.Lbf_arm64_s1_loop:
    ld1 { v0.4s }, [x12]
    ext v1.16b, v0.16b, v0.16b, #8
    cmtst v2.4s, v0.4s, v24.4s
    and v3.16b, v1.16b, v25.16b
    cmeq v3.4s, v3.4s, v26.4s
    orr v2.16b, v2.16b, v3.16b
    zip1 v2.2d, v2.2d, v2.2d
    eor v4.16b, v0.16b, v1.16b
    and v4.16b, v4.16b, v2.16b
    eor v0.16b, v0.16b, v4.16b
    st1 { v0.4s }, [x12], #16

    zip1 v16.4s, v2.4s, v2.4s
    ld1 { v18.2d, v19.2d }, [x14]
    eor v20.16b, v18.16b, v19.16b
    and v20.16b, v20.16b, v16.16b
    eor v18.16b, v18.16b, v20.16b
    eor v19.16b, v19.16b, v20.16b
    st1 { v18.2d, v19.2d }, [x14], #32

    subs x16, x16, #1
    b.ne .Lbf_arm64_s1_loop

    mov x8, #1
    mov x17, #1
    lsl x17, x17, #31
    orr x17, x17, x8
    dup v24.4s, w8
    dup v25.4s, w17
    mov x12, x3
    mov x14, x2
    lsr x16, x6, #3

.Lbf_arm64_s0_loop:
    ld1 { v4.4s, v5.4s }, [x12]
    st1 { v26.4s, v27.4s }, [x12], #32
    uzp1 v0.4s, v4.4s, v5.4s
    uzp2 v1.4s, v4.4s, v5.4s
    cmtst v2.4s, v0.4s, v24.4s
    and v3.16b, v1.16b, v25.16b
    cmeq v3.4s, v3.4s, v26.4s
    orr v2.16b, v2.16b, v3.16b
    zip1 v16.4s, v2.4s, v2.4s
    zip2 v17.4s, v2.4s, v2.4s

    ld1 { v20.2d, v21.2d }, [x14]
    uzp1 v18.2d, v20.2d, v21.2d
    uzp2 v19.2d, v20.2d, v21.2d
    eor v22.16b, v18.16b, v19.16b
    and v22.16b, v22.16b, v16.16b
    eor v18.16b, v18.16b, v22.16b
    eor v19.16b, v19.16b, v22.16b
    zip1 v20.2d, v18.2d, v19.2d
    zip2 v21.2d, v18.2d, v19.2d
    st1 { v20.2d, v21.2d }, [x14], #32

    ld1 { v20.2d, v21.2d }, [x14]
    uzp1 v18.2d, v20.2d, v21.2d
    uzp2 v19.2d, v20.2d, v21.2d
    eor v22.16b, v18.16b, v19.16b
    and v22.16b, v22.16b, v17.16b
    eor v18.16b, v18.16b, v22.16b
    eor v19.16b, v19.16b, v22.16b
    zip1 v20.2d, v18.2d, v19.2d
    zip2 v21.2d, v18.2d, v19.2d
    st1 { v20.2d, v21.2d }, [x14], #32

    subs x16, x16, #1
    b.ne .Lbf_arm64_s0_loop

    mov x14, x2
    mov x15, x0
    mov x16, x1
.Lbf_arm64_copy8:
    cmp x16, #8
    b.lo .Lbf_arm64_copy2
    ld1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x14], #64
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x15], #64
    sub x16, x16, #8
    b .Lbf_arm64_copy8
.Lbf_arm64_copy2:
    cmp x16, #2
    b.lo .Lbf_arm64_copy1
    ld1 { v0.16b }, [x14], #16
    st1 { v0.16b }, [x15], #16
    sub x16, x16, #2
    b .Lbf_arm64_copy2
.Lbf_arm64_copy1:
    cbz x16, .Lbf_arm64_wipe_mask
    ldr x17, [x14]
    str x17, [x15]

.Lbf_arm64_wipe_mask:
    mov x14, x2
    lsr x16, x6, #3
.Lbf_arm64_wipe_mask_loop:
    st1 { v26.16b, v27.16b }, [x14], #32
    st1 { v26.16b, v27.16b }, [x14], #32
    subs x16, x16, #1
    b.ne .Lbf_arm64_wipe_mask_loop

.Lbf_arm64_done:
    eor v0.16b, v0.16b, v0.16b
    eor v1.16b, v1.16b, v1.16b
    eor v2.16b, v2.16b, v2.16b
    eor v3.16b, v3.16b, v3.16b
    eor v4.16b, v4.16b, v4.16b
    eor v5.16b, v5.16b, v5.16b
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    eor v18.16b, v18.16b, v18.16b
    eor v19.16b, v19.16b, v19.16b
    eor v20.16b, v20.16b, v20.16b
    eor v21.16b, v21.16b, v21.16b
    eor v22.16b, v22.16b, v22.16b
    eor v23.16b, v23.16b, v23.16b
    eor v24.16b, v24.16b, v24.16b
    eor v25.16b, v25.16b, v25.16b
    eor v26.16b, v26.16b, v26.16b
    eor v27.16b, v27.16b, v27.16b
    mov x0, xzr
    mov x1, xzr
    mov x2, xzr
    mov x3, xzr
    mov x4, xzr
    mov x5, xzr
    mov x6, xzr
    mov x7, xzr
    mov x8, xzr
    mov x9, xzr
    mov x10, xzr
    mov x11, xzr
    mov x12, xzr
    mov x13, xzr
    mov x14, xzr
    mov x15, xzr
    mov x16, xzr
    mov x17, xzr
    ret
OHQC_FUNC_END(ohqc_scatter_butterfly_arm64)

OHQC_FUNC_START(ohqc_gf256_mul_acc_neon)
    dup v2.16b, w2
    ld1 { v16.16b, v17.16b, v18.16b, v19.16b }, [x4]
    add x5, x4, #64
    ld1 { v6.16b, v7.16b }, [x5]
    and v0.16b, v2.16b, v16.16b
    cmlt v4.16b, v2.16b, #0
    and v4.16b, v4.16b, v6.16b
    shl v2.16b, v2.16b, #1
    eor v2.16b, v2.16b, v4.16b
    and v4.16b, v2.16b, v17.16b
    eor v0.16b, v0.16b, v4.16b
    cmlt v4.16b, v2.16b, #0
    and v4.16b, v4.16b, v6.16b
    shl v2.16b, v2.16b, #1
    eor v2.16b, v2.16b, v4.16b
    and v4.16b, v2.16b, v18.16b
    eor v0.16b, v0.16b, v4.16b
    cmlt v4.16b, v2.16b, #0
    and v4.16b, v4.16b, v6.16b
    shl v2.16b, v2.16b, #1
    eor v2.16b, v2.16b, v4.16b
    and v4.16b, v2.16b, v19.16b
    eor v0.16b, v0.16b, v4.16b
    cmlt v4.16b, v2.16b, #0
    and v4.16b, v4.16b, v6.16b
    shl v2.16b, v2.16b, #1
    eor v2.16b, v2.16b, v4.16b
    and v1.16b, v2.16b, v16.16b
    cmlt v4.16b, v2.16b, #0
    and v4.16b, v4.16b, v6.16b
    shl v2.16b, v2.16b, #1
    eor v2.16b, v2.16b, v4.16b
    and v4.16b, v2.16b, v17.16b
    eor v1.16b, v1.16b, v4.16b
    cmlt v4.16b, v2.16b, #0
    and v4.16b, v4.16b, v6.16b
    shl v2.16b, v2.16b, #1
    eor v2.16b, v2.16b, v4.16b
    and v4.16b, v2.16b, v18.16b
    eor v1.16b, v1.16b, v4.16b
    cmlt v4.16b, v2.16b, #0
    and v4.16b, v4.16b, v6.16b
    shl v2.16b, v2.16b, #1
    eor v2.16b, v2.16b, v4.16b
    and v4.16b, v2.16b, v19.16b
    eor v1.16b, v1.16b, v4.16b
    cbz x3, .Lgf256_neon_done
.Lgf256_neon_loop:
    ld1 { v3.16b }, [x1], #16
    and v4.16b, v3.16b, v7.16b
    ushr v3.16b, v3.16b, #4
    tbl v4.16b, { v0.16b }, v4.16b
    tbl v3.16b, { v1.16b }, v3.16b
    eor v4.16b, v4.16b, v3.16b
    ld1 { v5.16b }, [x0]
    eor v5.16b, v5.16b, v4.16b
    st1 { v5.16b }, [x0], #16
    subs x3, x3, #1
    b.ne .Lgf256_neon_loop
.Lgf256_neon_done:
    eor v0.16b, v0.16b, v0.16b
    eor v1.16b, v1.16b, v1.16b
    eor v2.16b, v2.16b, v2.16b
    eor v3.16b, v3.16b, v3.16b
    eor v4.16b, v4.16b, v4.16b
    eor v5.16b, v5.16b, v5.16b
    eor v6.16b, v6.16b, v6.16b
    eor v7.16b, v7.16b, v7.16b
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    eor v18.16b, v18.16b, v18.16b
    eor v19.16b, v19.16b, v19.16b
    mov x0, xzr
    mov x1, xzr
    mov x2, xzr
    mov x3, xzr
    mov x4, xzr
    mov x5, xzr
    ret
OHQC_FUNC_END(ohqc_gf256_mul_acc_neon)

OHQC_FUNC_START(ohqc_gf256_rs_encode_neon)
    ld1 { v16.16b, v17.16b, v18.16b, v19.16b }, [x4]
    add x5, x4, #64
    ld1 { v20.16b, v21.16b }, [x5]
    ld1 { v4.16b, v5.16b, v6.16b, v7.16b }, [x3]
    ushr v24.16b, v4.16b, #4
    and v4.16b, v4.16b, v21.16b
    ushr v25.16b, v5.16b, #4
    and v5.16b, v5.16b, v21.16b
    ushr v26.16b, v6.16b, #4
    and v6.16b, v6.16b, v21.16b
    ushr v27.16b, v7.16b, #4
    and v7.16b, v7.16b, v21.16b
    eor v0.16b, v0.16b, v0.16b
    eor v1.16b, v1.16b, v1.16b
    eor v2.16b, v2.16b, v2.16b
    eor v3.16b, v3.16b, v3.16b
    eor v31.16b, v31.16b, v31.16b
    add x5, x1, x2
    cbz x2, .Lrs_enc_neon_store
.Lrs_enc_neon_loop:
    sub x5, x5, #1
    ld1r { v22.16b }, [x5]
    dup v23.16b, v3.b[15]
    eor v22.16b, v22.16b, v23.16b
    ext v3.16b, v2.16b, v3.16b, #15
    ext v2.16b, v1.16b, v2.16b, #15
    ext v1.16b, v0.16b, v1.16b, #15
    ext v0.16b, v31.16b, v0.16b, #15
    and v28.16b, v22.16b, v16.16b
    cmlt v23.16b, v22.16b, #0
    and v23.16b, v23.16b, v20.16b
    shl v22.16b, v22.16b, #1
    eor v22.16b, v22.16b, v23.16b
    and v23.16b, v22.16b, v17.16b
    eor v28.16b, v28.16b, v23.16b
    cmlt v23.16b, v22.16b, #0
    and v23.16b, v23.16b, v20.16b
    shl v22.16b, v22.16b, #1
    eor v22.16b, v22.16b, v23.16b
    and v23.16b, v22.16b, v18.16b
    eor v28.16b, v28.16b, v23.16b
    cmlt v23.16b, v22.16b, #0
    and v23.16b, v23.16b, v20.16b
    shl v22.16b, v22.16b, #1
    eor v22.16b, v22.16b, v23.16b
    and v23.16b, v22.16b, v19.16b
    eor v28.16b, v28.16b, v23.16b
    mov v29.16b, v28.16b
    cmlt v23.16b, v29.16b, #0
    and v23.16b, v23.16b, v20.16b
    shl v29.16b, v29.16b, #1
    eor v29.16b, v29.16b, v23.16b
    cmlt v23.16b, v29.16b, #0
    and v23.16b, v23.16b, v20.16b
    shl v29.16b, v29.16b, #1
    eor v29.16b, v29.16b, v23.16b
    cmlt v23.16b, v29.16b, #0
    and v23.16b, v23.16b, v20.16b
    shl v29.16b, v29.16b, #1
    eor v29.16b, v29.16b, v23.16b
    cmlt v23.16b, v29.16b, #0
    and v23.16b, v23.16b, v20.16b
    shl v29.16b, v29.16b, #1
    eor v29.16b, v29.16b, v23.16b
    tbl v23.16b, { v28.16b }, v4.16b
    tbl v30.16b, { v29.16b }, v24.16b
    eor v23.16b, v23.16b, v30.16b
    eor v0.16b, v0.16b, v23.16b
    tbl v23.16b, { v28.16b }, v5.16b
    tbl v30.16b, { v29.16b }, v25.16b
    eor v23.16b, v23.16b, v30.16b
    eor v1.16b, v1.16b, v23.16b
    tbl v23.16b, { v28.16b }, v6.16b
    tbl v30.16b, { v29.16b }, v26.16b
    eor v23.16b, v23.16b, v30.16b
    eor v2.16b, v2.16b, v23.16b
    tbl v23.16b, { v28.16b }, v7.16b
    tbl v30.16b, { v29.16b }, v27.16b
    eor v23.16b, v23.16b, v30.16b
    eor v3.16b, v3.16b, v23.16b
    subs x2, x2, #1
    b.ne .Lrs_enc_neon_loop
.Lrs_enc_neon_store:
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x0]
    eor v0.16b, v0.16b, v0.16b
    eor v1.16b, v1.16b, v1.16b
    eor v2.16b, v2.16b, v2.16b
    eor v3.16b, v3.16b, v3.16b
    eor v4.16b, v4.16b, v4.16b
    eor v5.16b, v5.16b, v5.16b
    eor v6.16b, v6.16b, v6.16b
    eor v7.16b, v7.16b, v7.16b
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    eor v18.16b, v18.16b, v18.16b
    eor v19.16b, v19.16b, v19.16b
    eor v20.16b, v20.16b, v20.16b
    eor v21.16b, v21.16b, v21.16b
    eor v22.16b, v22.16b, v22.16b
    eor v23.16b, v23.16b, v23.16b
    eor v24.16b, v24.16b, v24.16b
    eor v25.16b, v25.16b, v25.16b
    eor v26.16b, v26.16b, v26.16b
    eor v27.16b, v27.16b, v27.16b
    eor v28.16b, v28.16b, v28.16b
    eor v29.16b, v29.16b, v29.16b
    eor v30.16b, v30.16b, v30.16b
    eor v31.16b, v31.16b, v31.16b
    mov x0, xzr
    mov x1, xzr
    mov x2, xzr
    mov x3, xzr
    mov x4, xzr
    mov x5, xzr
    ret
OHQC_FUNC_END(ohqc_gf256_rs_encode_neon)

OHQC_FUNC_START(ohqc_rm17_xor_popcnt_arm64)
    eor v0.16b, v0.16b, v0.16b
    cbz x3, .Lrm17_arm64_store
    cbz x4, .Lrm17_arm64_store
    ld1 { v16.16b, v17.16b, v18.16b, v19.16b }, [x5]
.Lrm17_arm64_sym_loop:
    ld1r { v2.16b }, [x1], #1
    and v3.16b, v2.16b, v16.16b
    tbl v4.16b, { v18.16b }, v3.16b
    ushr v3.16b, v2.16b, #3
    and v3.16b, v3.16b, v17.16b
    tbl v5.16b, { v19.16b }, v3.16b
    cmlt v2.16b, v2.16b, #0
    eor v4.16b, v4.16b, v5.16b
    eor v2.16b, v2.16b, v4.16b
    eor v1.16b, v1.16b, v1.16b
    mov x6, x4
.Lrm17_arm64_rep_loop:
    ld1 { v3.16b }, [x2], #16
    eor v3.16b, v3.16b, v2.16b
    cnt v3.16b, v3.16b
    uadalp v1.8h, v3.16b
    subs x6, x6, #1
    b.ne .Lrm17_arm64_rep_loop
    uadalp v0.4s, v1.8h
    subs x3, x3, #1
    b.ne .Lrm17_arm64_sym_loop
.Lrm17_arm64_store:
    addv s0, v0.4s
    st1 { v0.s }[0], [x0]
    eor v0.16b, v0.16b, v0.16b
    eor v1.16b, v1.16b, v1.16b
    eor v2.16b, v2.16b, v2.16b
    eor v3.16b, v3.16b, v3.16b
    eor v4.16b, v4.16b, v4.16b
    eor v5.16b, v5.16b, v5.16b
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    eor v18.16b, v18.16b, v18.16b
    eor v19.16b, v19.16b, v19.16b
    mov x0, xzr
    mov x1, xzr
    mov x2, xzr
    mov x3, xzr
    mov x4, xzr
    mov x5, xzr
    mov x6, xzr
    ret
OHQC_FUNC_END(ohqc_rm17_xor_popcnt_arm64)

OHQC_FUNC_START(ohqc_fht128_decode_arm64)
    cbz x3, .Lfht_arm64_done
.Lfht_arm64_sym_loop:
    ldp x8, x9, [x2]
    and x9, x9, #1
    lsl x9, x9, #7
    orr x9, x9, #1
    and x10, x8, #6
    orr x9, x9, x10
    lsr x10, x8, #1
    and x10, x10, #8
    orr x9, x9, x10
    lsr x10, x8, #4
    and x10, x10, #16
    orr x9, x9, x10
    lsr x10, x8, #11
    and x10, x10, #32
    orr x9, x9, x10
    lsr x10, x8, #26
    and x10, x10, #64
    orr x9, x9, x10
    and x8, x8, #1
    neg x10, x8
    and x10, x10, #0xFF
    eor x9, x9, x10
    ld1 { v24.16b, v25.16b, v26.16b, v27.16b }, [x5]
    add x6, x5, #64
    ld1 { v28.16b }, [x6]
    eor v0.16b, v0.16b, v0.16b
    eor v1.16b, v1.16b, v1.16b
    eor v2.16b, v2.16b, v2.16b
    eor v3.16b, v3.16b, v3.16b
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    eor v18.16b, v18.16b, v18.16b
    eor v19.16b, v19.16b, v19.16b
    mov x7, x4
.Lfht_arm64_mdup_loop:
    ld1 { v29.16b }, [x2], #16
    ext v30.16b, v29.16b, v29.16b, #8
    tbl v31.16b, { v29.16b }, v24.16b
    cmtst v31.16b, v31.16b, v28.16b
    add v0.16b, v0.16b, v31.16b
    tbl v31.16b, { v30.16b }, v24.16b
    cmtst v31.16b, v31.16b, v28.16b
    add v16.16b, v16.16b, v31.16b
    tbl v31.16b, { v29.16b }, v25.16b
    cmtst v31.16b, v31.16b, v28.16b
    add v1.16b, v1.16b, v31.16b
    tbl v31.16b, { v30.16b }, v25.16b
    cmtst v31.16b, v31.16b, v28.16b
    add v17.16b, v17.16b, v31.16b
    tbl v31.16b, { v29.16b }, v26.16b
    cmtst v31.16b, v31.16b, v28.16b
    add v2.16b, v2.16b, v31.16b
    tbl v31.16b, { v30.16b }, v26.16b
    cmtst v31.16b, v31.16b, v28.16b
    add v18.16b, v18.16b, v31.16b
    tbl v31.16b, { v29.16b }, v27.16b
    cmtst v31.16b, v31.16b, v28.16b
    add v3.16b, v3.16b, v31.16b
    tbl v31.16b, { v30.16b }, v27.16b
    cmtst v31.16b, v31.16b, v28.16b
    add v19.16b, v19.16b, v31.16b
    subs x7, x7, #1
    b.ne .Lfht_arm64_mdup_loop
    dup v28.16b, w4
    add v0.16b, v0.16b, v0.16b
    add v0.16b, v0.16b, v28.16b
    add v1.16b, v1.16b, v1.16b
    add v1.16b, v1.16b, v28.16b
    add v2.16b, v2.16b, v2.16b
    add v2.16b, v2.16b, v28.16b
    add v3.16b, v3.16b, v3.16b
    add v3.16b, v3.16b, v28.16b
    add v16.16b, v16.16b, v16.16b
    add v16.16b, v16.16b, v28.16b
    add v17.16b, v17.16b, v17.16b
    add v17.16b, v17.16b, v28.16b
    add v18.16b, v18.16b, v18.16b
    add v18.16b, v18.16b, v28.16b
    add v19.16b, v19.16b, v19.16b
    add v19.16b, v19.16b, v28.16b
    sshll2 v7.8h, v3.16b, #0
    sshll v6.8h, v3.8b, #0
    sshll2 v5.8h, v2.16b, #0
    sshll v4.8h, v2.8b, #0
    sshll2 v3.8h, v1.16b, #0
    sshll v2.8h, v1.8b, #0
    sshll2 v1.8h, v0.16b, #0
    sshll v0.8h, v0.8b, #0
    sshll2 v23.8h, v19.16b, #0
    sshll v22.8h, v19.8b, #0
    sshll2 v21.8h, v18.16b, #0
    sshll v20.8h, v18.8b, #0
    sshll2 v19.8h, v17.16b, #0
    sshll v18.8h, v17.8b, #0
    sshll2 v17.8h, v16.16b, #0
    sshll v16.8h, v16.8b, #0
    add x6, x5, #80
    ld1 { v28.8h, v29.8h, v30.8h }, [x6]
    trn2 v25.8h, v0.8h, v0.8h
    trn1 v0.8h, v0.8h, v0.8h
    mla v0.8h, v25.8h, v28.8h
    trn2 v25.4s, v0.4s, v0.4s
    trn1 v0.4s, v0.4s, v0.4s
    mla v0.8h, v25.8h, v29.8h
    trn2 v25.2d, v0.2d, v0.2d
    trn1 v0.2d, v0.2d, v0.2d
    mla v0.8h, v25.8h, v30.8h
    trn2 v25.8h, v1.8h, v1.8h
    trn1 v1.8h, v1.8h, v1.8h
    mla v1.8h, v25.8h, v28.8h
    trn2 v25.4s, v1.4s, v1.4s
    trn1 v1.4s, v1.4s, v1.4s
    mla v1.8h, v25.8h, v29.8h
    trn2 v25.2d, v1.2d, v1.2d
    trn1 v1.2d, v1.2d, v1.2d
    mla v1.8h, v25.8h, v30.8h
    trn2 v25.8h, v2.8h, v2.8h
    trn1 v2.8h, v2.8h, v2.8h
    mla v2.8h, v25.8h, v28.8h
    trn2 v25.4s, v2.4s, v2.4s
    trn1 v2.4s, v2.4s, v2.4s
    mla v2.8h, v25.8h, v29.8h
    trn2 v25.2d, v2.2d, v2.2d
    trn1 v2.2d, v2.2d, v2.2d
    mla v2.8h, v25.8h, v30.8h
    trn2 v25.8h, v3.8h, v3.8h
    trn1 v3.8h, v3.8h, v3.8h
    mla v3.8h, v25.8h, v28.8h
    trn2 v25.4s, v3.4s, v3.4s
    trn1 v3.4s, v3.4s, v3.4s
    mla v3.8h, v25.8h, v29.8h
    trn2 v25.2d, v3.2d, v3.2d
    trn1 v3.2d, v3.2d, v3.2d
    mla v3.8h, v25.8h, v30.8h
    trn2 v25.8h, v4.8h, v4.8h
    trn1 v4.8h, v4.8h, v4.8h
    mla v4.8h, v25.8h, v28.8h
    trn2 v25.4s, v4.4s, v4.4s
    trn1 v4.4s, v4.4s, v4.4s
    mla v4.8h, v25.8h, v29.8h
    trn2 v25.2d, v4.2d, v4.2d
    trn1 v4.2d, v4.2d, v4.2d
    mla v4.8h, v25.8h, v30.8h
    trn2 v25.8h, v5.8h, v5.8h
    trn1 v5.8h, v5.8h, v5.8h
    mla v5.8h, v25.8h, v28.8h
    trn2 v25.4s, v5.4s, v5.4s
    trn1 v5.4s, v5.4s, v5.4s
    mla v5.8h, v25.8h, v29.8h
    trn2 v25.2d, v5.2d, v5.2d
    trn1 v5.2d, v5.2d, v5.2d
    mla v5.8h, v25.8h, v30.8h
    trn2 v25.8h, v6.8h, v6.8h
    trn1 v6.8h, v6.8h, v6.8h
    mla v6.8h, v25.8h, v28.8h
    trn2 v25.4s, v6.4s, v6.4s
    trn1 v6.4s, v6.4s, v6.4s
    mla v6.8h, v25.8h, v29.8h
    trn2 v25.2d, v6.2d, v6.2d
    trn1 v6.2d, v6.2d, v6.2d
    mla v6.8h, v25.8h, v30.8h
    trn2 v25.8h, v7.8h, v7.8h
    trn1 v7.8h, v7.8h, v7.8h
    mla v7.8h, v25.8h, v28.8h
    trn2 v25.4s, v7.4s, v7.4s
    trn1 v7.4s, v7.4s, v7.4s
    mla v7.8h, v25.8h, v29.8h
    trn2 v25.2d, v7.2d, v7.2d
    trn1 v7.2d, v7.2d, v7.2d
    mla v7.8h, v25.8h, v30.8h
    trn2 v25.8h, v16.8h, v16.8h
    trn1 v16.8h, v16.8h, v16.8h
    mla v16.8h, v25.8h, v28.8h
    trn2 v25.4s, v16.4s, v16.4s
    trn1 v16.4s, v16.4s, v16.4s
    mla v16.8h, v25.8h, v29.8h
    trn2 v25.2d, v16.2d, v16.2d
    trn1 v16.2d, v16.2d, v16.2d
    mla v16.8h, v25.8h, v30.8h
    trn2 v25.8h, v17.8h, v17.8h
    trn1 v17.8h, v17.8h, v17.8h
    mla v17.8h, v25.8h, v28.8h
    trn2 v25.4s, v17.4s, v17.4s
    trn1 v17.4s, v17.4s, v17.4s
    mla v17.8h, v25.8h, v29.8h
    trn2 v25.2d, v17.2d, v17.2d
    trn1 v17.2d, v17.2d, v17.2d
    mla v17.8h, v25.8h, v30.8h
    trn2 v25.8h, v18.8h, v18.8h
    trn1 v18.8h, v18.8h, v18.8h
    mla v18.8h, v25.8h, v28.8h
    trn2 v25.4s, v18.4s, v18.4s
    trn1 v18.4s, v18.4s, v18.4s
    mla v18.8h, v25.8h, v29.8h
    trn2 v25.2d, v18.2d, v18.2d
    trn1 v18.2d, v18.2d, v18.2d
    mla v18.8h, v25.8h, v30.8h
    trn2 v25.8h, v19.8h, v19.8h
    trn1 v19.8h, v19.8h, v19.8h
    mla v19.8h, v25.8h, v28.8h
    trn2 v25.4s, v19.4s, v19.4s
    trn1 v19.4s, v19.4s, v19.4s
    mla v19.8h, v25.8h, v29.8h
    trn2 v25.2d, v19.2d, v19.2d
    trn1 v19.2d, v19.2d, v19.2d
    mla v19.8h, v25.8h, v30.8h
    trn2 v25.8h, v20.8h, v20.8h
    trn1 v20.8h, v20.8h, v20.8h
    mla v20.8h, v25.8h, v28.8h
    trn2 v25.4s, v20.4s, v20.4s
    trn1 v20.4s, v20.4s, v20.4s
    mla v20.8h, v25.8h, v29.8h
    trn2 v25.2d, v20.2d, v20.2d
    trn1 v20.2d, v20.2d, v20.2d
    mla v20.8h, v25.8h, v30.8h
    trn2 v25.8h, v21.8h, v21.8h
    trn1 v21.8h, v21.8h, v21.8h
    mla v21.8h, v25.8h, v28.8h
    trn2 v25.4s, v21.4s, v21.4s
    trn1 v21.4s, v21.4s, v21.4s
    mla v21.8h, v25.8h, v29.8h
    trn2 v25.2d, v21.2d, v21.2d
    trn1 v21.2d, v21.2d, v21.2d
    mla v21.8h, v25.8h, v30.8h
    trn2 v25.8h, v22.8h, v22.8h
    trn1 v22.8h, v22.8h, v22.8h
    mla v22.8h, v25.8h, v28.8h
    trn2 v25.4s, v22.4s, v22.4s
    trn1 v22.4s, v22.4s, v22.4s
    mla v22.8h, v25.8h, v29.8h
    trn2 v25.2d, v22.2d, v22.2d
    trn1 v22.2d, v22.2d, v22.2d
    mla v22.8h, v25.8h, v30.8h
    trn2 v25.8h, v23.8h, v23.8h
    trn1 v23.8h, v23.8h, v23.8h
    mla v23.8h, v25.8h, v28.8h
    trn2 v25.4s, v23.4s, v23.4s
    trn1 v23.4s, v23.4s, v23.4s
    mla v23.8h, v25.8h, v29.8h
    trn2 v25.2d, v23.2d, v23.2d
    trn1 v23.2d, v23.2d, v23.2d
    mla v23.8h, v25.8h, v30.8h
    add v24.8h, v0.8h, v1.8h
    sub v1.8h, v0.8h, v1.8h
    mov v0.16b, v24.16b
    add v24.8h, v2.8h, v3.8h
    sub v3.8h, v2.8h, v3.8h
    mov v2.16b, v24.16b
    add v24.8h, v4.8h, v5.8h
    sub v5.8h, v4.8h, v5.8h
    mov v4.16b, v24.16b
    add v24.8h, v6.8h, v7.8h
    sub v7.8h, v6.8h, v7.8h
    mov v6.16b, v24.16b
    add v24.8h, v16.8h, v17.8h
    sub v17.8h, v16.8h, v17.8h
    mov v16.16b, v24.16b
    add v24.8h, v18.8h, v19.8h
    sub v19.8h, v18.8h, v19.8h
    mov v18.16b, v24.16b
    add v24.8h, v20.8h, v21.8h
    sub v21.8h, v20.8h, v21.8h
    mov v20.16b, v24.16b
    add v24.8h, v22.8h, v23.8h
    sub v23.8h, v22.8h, v23.8h
    mov v22.16b, v24.16b
    add v24.8h, v0.8h, v2.8h
    sub v2.8h, v0.8h, v2.8h
    mov v0.16b, v24.16b
    add v24.8h, v1.8h, v3.8h
    sub v3.8h, v1.8h, v3.8h
    mov v1.16b, v24.16b
    add v24.8h, v4.8h, v6.8h
    sub v6.8h, v4.8h, v6.8h
    mov v4.16b, v24.16b
    add v24.8h, v5.8h, v7.8h
    sub v7.8h, v5.8h, v7.8h
    mov v5.16b, v24.16b
    add v24.8h, v16.8h, v18.8h
    sub v18.8h, v16.8h, v18.8h
    mov v16.16b, v24.16b
    add v24.8h, v17.8h, v19.8h
    sub v19.8h, v17.8h, v19.8h
    mov v17.16b, v24.16b
    add v24.8h, v20.8h, v22.8h
    sub v22.8h, v20.8h, v22.8h
    mov v20.16b, v24.16b
    add v24.8h, v21.8h, v23.8h
    sub v23.8h, v21.8h, v23.8h
    mov v21.16b, v24.16b
    add v24.8h, v0.8h, v4.8h
    sub v4.8h, v0.8h, v4.8h
    mov v0.16b, v24.16b
    add v24.8h, v1.8h, v5.8h
    sub v5.8h, v1.8h, v5.8h
    mov v1.16b, v24.16b
    add v24.8h, v2.8h, v6.8h
    sub v6.8h, v2.8h, v6.8h
    mov v2.16b, v24.16b
    add v24.8h, v3.8h, v7.8h
    sub v7.8h, v3.8h, v7.8h
    mov v3.16b, v24.16b
    add v24.8h, v16.8h, v20.8h
    sub v20.8h, v16.8h, v20.8h
    mov v16.16b, v24.16b
    add v24.8h, v17.8h, v21.8h
    sub v21.8h, v17.8h, v21.8h
    mov v17.16b, v24.16b
    add v24.8h, v18.8h, v22.8h
    sub v22.8h, v18.8h, v22.8h
    mov v18.16b, v24.16b
    add v24.8h, v19.8h, v23.8h
    sub v23.8h, v19.8h, v23.8h
    mov v19.16b, v24.16b
    add v24.8h, v0.8h, v16.8h
    sub v16.8h, v0.8h, v16.8h
    mov v0.16b, v24.16b
    add v24.8h, v1.8h, v17.8h
    sub v17.8h, v1.8h, v17.8h
    mov v1.16b, v24.16b
    add v24.8h, v2.8h, v18.8h
    sub v18.8h, v2.8h, v18.8h
    mov v2.16b, v24.16b
    add v24.8h, v3.8h, v19.8h
    sub v19.8h, v3.8h, v19.8h
    mov v3.16b, v24.16b
    add v24.8h, v4.8h, v20.8h
    sub v20.8h, v4.8h, v20.8h
    mov v4.16b, v24.16b
    add v24.8h, v5.8h, v21.8h
    sub v21.8h, v5.8h, v21.8h
    mov v5.16b, v24.16b
    add v24.8h, v6.8h, v22.8h
    sub v22.8h, v6.8h, v22.8h
    mov v6.16b, v24.16b
    add v24.8h, v7.8h, v23.8h
    sub v23.8h, v7.8h, v23.8h
    mov v7.16b, v24.16b
    eor v31.16b, v31.16b, v31.16b
    eor v30.16b, v30.16b, v30.16b
    dup v28.4s, w8
    dup v29.4s, w9
    add x6, x5, #128
    sxtl v24.4s, v0.4h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl2 v24.4s, v0.8h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl v24.4s, v1.4h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl2 v24.4s, v1.8h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl v24.4s, v2.4h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl2 v24.4s, v2.8h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl v24.4s, v3.4h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl2 v24.4s, v3.8h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl v24.4s, v4.4h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl2 v24.4s, v4.8h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl v24.4s, v5.4h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl2 v24.4s, v5.8h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl v24.4s, v6.4h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl2 v24.4s, v6.8h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl v24.4s, v7.4h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl2 v24.4s, v7.8h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl v24.4s, v16.4h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl2 v24.4s, v16.8h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl v24.4s, v17.4h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl2 v24.4s, v17.8h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl v24.4s, v18.4h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl2 v24.4s, v18.8h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl v24.4s, v19.4h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl2 v24.4s, v19.8h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl v24.4s, v20.4h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl2 v24.4s, v20.8h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl v24.4s, v21.4h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl2 v24.4s, v21.8h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl v24.4s, v22.4h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl2 v24.4s, v22.8h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl v24.4s, v23.4h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    sxtl2 v24.4s, v23.8h
    abs v25.4s, v24.4s
    shl v25.4s, v25.4s, #8
    sub v24.4s, v24.4s, v28.4s
    ushr v24.4s, v24.4s, #31
    orr v25.16b, v25.16b, v24.16b
    ld1 { v26.16b }, [x6], #16
    orr v25.16b, v25.16b, v26.16b
    eor v25.16b, v25.16b, v29.16b
    umin v27.4s, v31.4s, v25.4s
    umax v31.4s, v31.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    ext v24.16b, v31.16b, v31.16b, #8
    ext v25.16b, v30.16b, v30.16b, #8
    umin v27.4s, v31.4s, v24.4s
    umax v31.4s, v31.4s, v24.4s
    umax v30.4s, v30.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    rev64 v24.4s, v31.4s
    rev64 v25.4s, v30.4s
    umin v27.4s, v31.4s, v24.4s
    umax v31.4s, v31.4s, v24.4s
    umax v30.4s, v30.4s, v25.4s
    umax v30.4s, v30.4s, v27.4s
    cbz x1, .Lfht_arm64_skip_margin
    ushr v24.4s, v31.4s, #8
    ushr v25.4s, v30.4s, #8
    sub v24.4s, v24.4s, v25.4s
    xtn v24.4h, v24.4s
    st1 { v24.h }[0], [x1], #2
.Lfht_arm64_skip_margin:
    eor v31.16b, v31.16b, v29.16b
    mvn v30.16b, v31.16b
    ushr v30.16b, v30.16b, #1
    shl v31.16b, v31.16b, #7
    orr v30.16b, v30.16b, v31.16b
    st1 { v30.b }[0], [x0], #1
    subs x3, x3, #1
    b.ne .Lfht_arm64_sym_loop
.Lfht_arm64_done:
    eor v0.16b, v0.16b, v0.16b
    eor v1.16b, v1.16b, v1.16b
    eor v2.16b, v2.16b, v2.16b
    eor v3.16b, v3.16b, v3.16b
    eor v4.16b, v4.16b, v4.16b
    eor v5.16b, v5.16b, v5.16b
    eor v6.16b, v6.16b, v6.16b
    eor v7.16b, v7.16b, v7.16b
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    eor v18.16b, v18.16b, v18.16b
    eor v19.16b, v19.16b, v19.16b
    eor v20.16b, v20.16b, v20.16b
    eor v21.16b, v21.16b, v21.16b
    eor v22.16b, v22.16b, v22.16b
    eor v23.16b, v23.16b, v23.16b
    eor v24.16b, v24.16b, v24.16b
    eor v25.16b, v25.16b, v25.16b
    eor v26.16b, v26.16b, v26.16b
    eor v27.16b, v27.16b, v27.16b
    eor v28.16b, v28.16b, v28.16b
    eor v29.16b, v29.16b, v29.16b
    eor v30.16b, v30.16b, v30.16b
    eor v31.16b, v31.16b, v31.16b
    mov x0, xzr
    mov x1, xzr
    mov x2, xzr
    mov x3, xzr
    mov x4, xzr
    mov x5, xzr
    mov x6, xzr
    mov x7, xzr
    mov x8, xzr
    mov x9, xzr
    mov x10, xzr
    ret
OHQC_FUNC_END(ohqc_fht128_decode_arm64)

OHQC_FUNC_START(ohqc_keccak_f1600_arm64)
    mov x2, #24
.Lkeccak_arm64_loop:
    ldr x3, [x0, #0]
    ldr x8, [x0, #40]
    eor x3, x3, x8
    ldr x8, [x0, #80]
    eor x3, x3, x8
    ldr x8, [x0, #120]
    eor x3, x3, x8
    ldr x8, [x0, #160]
    eor x3, x3, x8
    ldr x4, [x0, #8]
    ldr x8, [x0, #48]
    eor x4, x4, x8
    ldr x8, [x0, #88]
    eor x4, x4, x8
    ldr x8, [x0, #128]
    eor x4, x4, x8
    ldr x8, [x0, #168]
    eor x4, x4, x8
    ldr x5, [x0, #16]
    ldr x8, [x0, #56]
    eor x5, x5, x8
    ldr x8, [x0, #96]
    eor x5, x5, x8
    ldr x8, [x0, #136]
    eor x5, x5, x8
    ldr x8, [x0, #176]
    eor x5, x5, x8
    ldr x6, [x0, #24]
    ldr x8, [x0, #64]
    eor x6, x6, x8
    ldr x8, [x0, #104]
    eor x6, x6, x8
    ldr x8, [x0, #144]
    eor x6, x6, x8
    ldr x8, [x0, #184]
    eor x6, x6, x8
    ldr x7, [x0, #32]
    ldr x8, [x0, #72]
    eor x7, x7, x8
    ldr x8, [x0, #112]
    eor x7, x7, x8
    ldr x8, [x0, #152]
    eor x7, x7, x8
    ldr x8, [x0, #192]
    eor x7, x7, x8
    eor x8, x7, x4, ror #63
    ldr x13, [x0, #0]
    eor x13, x13, x8
    str x13, [x0, #0]
    ldr x13, [x0, #40]
    eor x13, x13, x8
    str x13, [x0, #40]
    ldr x13, [x0, #80]
    eor x13, x13, x8
    str x13, [x0, #80]
    ldr x13, [x0, #120]
    eor x13, x13, x8
    str x13, [x0, #120]
    ldr x13, [x0, #160]
    eor x13, x13, x8
    str x13, [x0, #160]
    eor x9, x3, x5, ror #63
    ldr x13, [x0, #8]
    eor x13, x13, x9
    str x13, [x0, #8]
    ldr x13, [x0, #48]
    eor x13, x13, x9
    str x13, [x0, #48]
    ldr x13, [x0, #88]
    eor x13, x13, x9
    str x13, [x0, #88]
    ldr x13, [x0, #128]
    eor x13, x13, x9
    str x13, [x0, #128]
    ldr x13, [x0, #168]
    eor x13, x13, x9
    str x13, [x0, #168]
    eor x10, x4, x6, ror #63
    ldr x13, [x0, #16]
    eor x13, x13, x10
    str x13, [x0, #16]
    ldr x13, [x0, #56]
    eor x13, x13, x10
    str x13, [x0, #56]
    ldr x13, [x0, #96]
    eor x13, x13, x10
    str x13, [x0, #96]
    ldr x13, [x0, #136]
    eor x13, x13, x10
    str x13, [x0, #136]
    ldr x13, [x0, #176]
    eor x13, x13, x10
    str x13, [x0, #176]
    eor x11, x5, x7, ror #63
    ldr x13, [x0, #24]
    eor x13, x13, x11
    str x13, [x0, #24]
    ldr x13, [x0, #64]
    eor x13, x13, x11
    str x13, [x0, #64]
    ldr x13, [x0, #104]
    eor x13, x13, x11
    str x13, [x0, #104]
    ldr x13, [x0, #144]
    eor x13, x13, x11
    str x13, [x0, #144]
    ldr x13, [x0, #184]
    eor x13, x13, x11
    str x13, [x0, #184]
    eor x12, x6, x3, ror #63
    ldr x13, [x0, #32]
    eor x13, x13, x12
    str x13, [x0, #32]
    ldr x13, [x0, #72]
    eor x13, x13, x12
    str x13, [x0, #72]
    ldr x13, [x0, #112]
    eor x13, x13, x12
    str x13, [x0, #112]
    ldr x13, [x0, #152]
    eor x13, x13, x12
    str x13, [x0, #152]
    ldr x13, [x0, #192]
    eor x13, x13, x12
    str x13, [x0, #192]
    ldr x3, [x0, #8]
    ror x3, x3, #63
    ldr x4, [x0, #48]
    ror x4, x4, #20
    str x4, [x0, #8]
    ldr x4, [x0, #72]
    ror x4, x4, #44
    str x4, [x0, #48]
    ldr x4, [x0, #176]
    ror x4, x4, #3
    str x4, [x0, #72]
    ldr x4, [x0, #112]
    ror x4, x4, #25
    str x4, [x0, #176]
    ldr x4, [x0, #160]
    ror x4, x4, #46
    str x4, [x0, #112]
    ldr x4, [x0, #16]
    ror x4, x4, #2
    str x4, [x0, #160]
    ldr x4, [x0, #96]
    ror x4, x4, #21
    str x4, [x0, #16]
    ldr x4, [x0, #104]
    ror x4, x4, #39
    str x4, [x0, #96]
    ldr x4, [x0, #152]
    ror x4, x4, #56
    str x4, [x0, #104]
    ldr x4, [x0, #184]
    ror x4, x4, #8
    str x4, [x0, #152]
    ldr x4, [x0, #120]
    ror x4, x4, #23
    str x4, [x0, #184]
    ldr x4, [x0, #32]
    ror x4, x4, #37
    str x4, [x0, #120]
    ldr x4, [x0, #192]
    ror x4, x4, #50
    str x4, [x0, #32]
    ldr x4, [x0, #168]
    ror x4, x4, #62
    str x4, [x0, #192]
    ldr x4, [x0, #64]
    ror x4, x4, #9
    str x4, [x0, #168]
    ldr x4, [x0, #128]
    ror x4, x4, #19
    str x4, [x0, #64]
    ldr x4, [x0, #40]
    ror x4, x4, #28
    str x4, [x0, #128]
    ldr x4, [x0, #24]
    ror x4, x4, #36
    str x4, [x0, #40]
    ldr x4, [x0, #144]
    ror x4, x4, #43
    str x4, [x0, #24]
    ldr x4, [x0, #136]
    ror x4, x4, #49
    str x4, [x0, #144]
    ldr x4, [x0, #88]
    ror x4, x4, #54
    str x4, [x0, #136]
    ldr x4, [x0, #56]
    ror x4, x4, #58
    str x4, [x0, #88]
    ldr x4, [x0, #80]
    ror x4, x4, #61
    str x4, [x0, #56]
    str x3, [x0, #80]
    ldp x3, x4, [x0, #0]
    ldp x5, x6, [x0, #16]
    ldr x7, [x0, #32]
    bic x8, x5, x4
    eor x8, x3, x8
    bic x9, x6, x5
    eor x9, x4, x9
    bic x10, x7, x6
    eor x10, x5, x10
    bic x11, x3, x7
    eor x11, x6, x11
    bic x12, x4, x3
    eor x12, x7, x12
    stp x8, x9, [x0, #0]
    stp x10, x11, [x0, #16]
    str x12, [x0, #32]
    ldp x3, x4, [x0, #40]
    ldp x5, x6, [x0, #56]
    ldr x7, [x0, #72]
    bic x8, x5, x4
    eor x8, x3, x8
    bic x9, x6, x5
    eor x9, x4, x9
    bic x10, x7, x6
    eor x10, x5, x10
    bic x11, x3, x7
    eor x11, x6, x11
    bic x12, x4, x3
    eor x12, x7, x12
    stp x8, x9, [x0, #40]
    stp x10, x11, [x0, #56]
    str x12, [x0, #72]
    ldp x3, x4, [x0, #80]
    ldp x5, x6, [x0, #96]
    ldr x7, [x0, #112]
    bic x8, x5, x4
    eor x8, x3, x8
    bic x9, x6, x5
    eor x9, x4, x9
    bic x10, x7, x6
    eor x10, x5, x10
    bic x11, x3, x7
    eor x11, x6, x11
    bic x12, x4, x3
    eor x12, x7, x12
    stp x8, x9, [x0, #80]
    stp x10, x11, [x0, #96]
    str x12, [x0, #112]
    ldp x3, x4, [x0, #120]
    ldp x5, x6, [x0, #136]
    ldr x7, [x0, #152]
    bic x8, x5, x4
    eor x8, x3, x8
    bic x9, x6, x5
    eor x9, x4, x9
    bic x10, x7, x6
    eor x10, x5, x10
    bic x11, x3, x7
    eor x11, x6, x11
    bic x12, x4, x3
    eor x12, x7, x12
    stp x8, x9, [x0, #120]
    stp x10, x11, [x0, #136]
    str x12, [x0, #152]
    ldp x3, x4, [x0, #160]
    ldp x5, x6, [x0, #176]
    ldr x7, [x0, #192]
    bic x8, x5, x4
    eor x8, x3, x8
    bic x9, x6, x5
    eor x9, x4, x9
    bic x10, x7, x6
    eor x10, x5, x10
    bic x11, x3, x7
    eor x11, x6, x11
    bic x12, x4, x3
    eor x12, x7, x12
    stp x8, x9, [x0, #160]
    stp x10, x11, [x0, #176]
    str x12, [x0, #192]
    ldr x3, [x1], #8
    ldr x4, [x0, #0]
    eor x4, x4, x3
    str x4, [x0, #0]
    subs x2, x2, #1
    b.ne .Lkeccak_arm64_loop
    mov x0, xzr
    mov x1, xzr
    mov x2, xzr
    mov x3, xzr
    mov x4, xzr
    mov x5, xzr
    mov x6, xzr
    mov x7, xzr
    mov x8, xzr
    mov x9, xzr
    mov x10, xzr
    mov x11, xzr
    mov x12, xzr
    mov x13, xzr
    ret
OHQC_FUNC_END(ohqc_keccak_f1600_arm64)

#endif /* __aarch64__ || __arm64__ || _M_ARM64 */

#if defined(__ELF__)
#if defined(__aarch64__)
.pushsection .note.gnu.property, "a"
.p2align 3
.long 4
.long 16
.long 5
.asciz "GNU"
.long 0xc0000000
.long 4
.long 3
.long 0
.popsection
#endif
.section .note.GNU-stack,"",%progbits
#endif
