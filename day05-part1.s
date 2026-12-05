        .include "macros.inc"


        .set    BTN_ADDR,       0
        .set    BTN_PAR1,       8
        .set    BTN_PAR2,       12
        .set    SIZEOF_BTN,     16
        .set    MAX_BTN,        16

        .set    GLOB_BTNS,      0
        .set    GLOB_SET,       8
        .set    GLOB_NBTNS,     16

        .set    CHUNKS_COUNT,   512
        .set    CHUNKS_SIZE,    40
        .set    POOL_SIZE,      CHUNKS_COUNT * CHUNKS_SIZE


        .section .rodata
input:  .incbin "inputs/day05"
        .byte 0
fmt_int:.asciz "%d\n"



        .text

        .globl _start
        func_begin _start
_start:
        dec     sp, 32
        mv      gp, sp

        li      a0, POOL_SIZE
        call    heap_alloc

        li      a1, CHUNKS_COUNT
        li      a2, CHUNKS_SIZE
        call    pool_init

        mv      a1, a0
        la      a0, compar_int
        call    redblacktree_init
        sd      a0, GLOB_SET(gp)

        la      s10, input
        clr     s0
        dec     sp, SIZEOF_BTN * MAX_BTN
        mv      s1, sp
        sd      s1, GLOB_BTNS(gp)

        li      s2, 1

        # create NOP button
        la      t0, func_nop
        sd      t0, BTN_ADDR(s1)
        sw      x0, BTN_PAR1(s1)
        sw      x0, BTN_PAR2(s1)
        inc     s1, SIZEOF_BTN

loop_parse:
        sw      x0, BTN_PAR1(s1)
        sw      x0, BTN_PAR2(s1)
        lb      t1, 1(s10)
        li      t0, '*'
        bne     t1, t0, not_mult
        la      t0, func_mult
        lb      t1, 2(s10)
        dec     t1, '0'
        sd      t0, BTN_ADDR(s1)
        sw      t1, BTN_PAR1(s1)
        j       loop_parse_next
not_mult:
        li      t0, '/'
        bne     t1, t0, not_div
        la      t0, func_div
        lb      t1, 2(s10)
        dec     t1, '0'
        sd      t0, BTN_ADDR(s1)
        sw      t1, BTN_PAR1(s1)
        j       loop_parse_next
not_div:
        li      t0, 'o'
        bne     t1, t0, not_oct
        la      t0, func_oct
        sd      t0, BTN_ADDR(s1)
        j       loop_parse_next
not_oct:
        li      t0, 'b'
        bne     t1, t0, not_bksp
        la      t0, func_bksp
        sd      t0, BTN_ADDR(s1)
        j       loop_parse_next
not_bksp:
        lb      t1, 2(s10)
        li      t0, '-'
        bne     t1, t0, not_change
        la      t0, func_change
        lb      t1, 1(s10)
        dec     t1, '0'
        lb      t2, 4(s10)
        dec     t2, '0'
        sd      t0, BTN_ADDR(s1)
        sw      t1, BTN_PAR1(s1)
        sw      t2, BTN_PAR2(s1)
        j       loop_parse_next
not_change:
        la      t0, func_digit
        lb      t1, 1(s10)
        dec     t1, '0'
        sd      t0, BTN_ADDR(s1)
        sw      t1, BTN_PAR1(s1)
        #j       loop_parse_next
loop_parse_next:
        mv      a0, s10
        la      a1, ']'
        call    move_to_next_char
        mv      s10, a0

        inc     s1, SIZEOF_BTN
        inc     s2

        lb      t0, 1(s10)
        li      t1, '\n'
        inc     s10, 2
        bne     t0, t1, loop_parse
loop_parse_end:
        sw      s2, GLOB_NBTNS(gp)

        clr     a0
        li      a1, 3
        call    recurse

        dec     sp, 16
        sw      zero, (sp)

        ld      a0, GLOB_SET(gp)
        la      a1, sum
        mv      a2, sp
        call    redblacktree_inorder

        la      a0, fmt_int
        lw      a1, (sp)
        call    printf

        exit
        func_end _start



        func_begin sum
sum:
        lw      t0, (a1)
        add     t0, t0, a0
        sw      t0, (a1)
        ret
        func_end sum



        func_begin print
print:
        dec     sp, 2 * 8
        sd      ra, 0 * 8(sp)

        mv      a1, a0
        la      a0, fmt_int
        call    printf

        ld      ra, 0 * 8(sp)
        inc     sp, 2 * 8
        ret
        func_end print
 

        
        func_begin compar_int
compar_int:
        sub     a0, a0, a1
        ret
        func_end compar_int



        # a0: value
        # a1: countdown
        func_begin recurse
recurse:
        dec     sp, 4 * 8
        sd      s0, 0 * 8(sp)
        sd      s1, 1 * 8(sp)
        sd      s2, 2 * 8(sp)
        sd      ra, 3 * 8(sp)

        mv      s0, a0
        mv      s1, a1

        bnez    s1, recurse_not_zero
        ld      a0, GLOB_SET(gp)
        mv      a1, s0
        call    redblacktree_insert
        j       recurse_ret

recurse_not_zero:
        lw      s2, GLOB_NBTNS(gp)
loop_calls:
        dec     s2
        slli    t0, s2, 4
        ld      t1, GLOB_BTNS(gp)
        add     t1, t1, t0
        mv      a0, s0
        lw      a1, BTN_PAR1(t1)
        lw      a2, BTN_PAR2(t1)
        ld      t0, BTN_ADDR(t1)
        jalr    ra, t0, 0
        addi    a1, s1, -1
        call    recurse
        bnez    s2, loop_calls

recurse_ret:
        ld      s0, 0 * 8(sp)
        ld      s1, 1 * 8(sp)
        ld      s2, 2 * 8(sp)
        ld      ra, 3 * 8(sp)
        inc     sp, 4 * 8
        ret
        func_end recurse



        # a0: value
        # a1: new digit
        func_begin func_digit
func_digit:
        li      t0, 10
        mul     a0, a0, t0
        add     a0, a0, a1
        ret
        func_end func_digit



        # a0: value
        # a1: multiplier
        func_begin func_mult
func_mult:
        mul     a0, a0, a1
        ret
        func_end func_mult



        # a0: value
        # a1: divisor
        func_begin func_div
func_div:
        div     a0, a0, a1
        ret
        func_end func_div



        # a0: value
        func_begin func_bksp
func_bksp:
        li      t0, 10
        div     a0, a0, t0
        ret
        func_end func_bksp



        func_begin func_nop
func_nop:
        ret
        func_end func_nop



        # a0: number
        # a1: dest pointer
        # a2: base
        func_begin decompose
decompose:
        beqz    a0, decompose_ret
        rem     t0, a0, a2
        sb      t0, (a1)
        inc     a1
        div     a0, a0, a2
        j       decompose
decompose_ret:
        addi    a0, a1, -1
        ret
        func_end decompose



        # a0: number
        # a1: digit to replace
        # a2: replacement digit
        func_begin func_change
func_change:
        bnez    a0, do_change
        bnez    a1, do_change
        mv      a0, a2
        ret
do_change:
        dec     sp, 6 * 8
        sd      ra, 3 * 8(sp)
        sd      s1, 4 * 8(sp)
        sd      s2, 5 * 8(sp)

        mv      s1, a1
        mv      s2, a2

        mv      a1, sp
        li      a2, 10
        call    decompose

        clr     t0
        li      t1, 10
loop_func_change:
        blt     a0, sp, func_change_ret
        mul     t0, t0, t1
        lb      t2, (a0)
        bne     t2, s1, skip_replace
        mv      t2, s2
skip_replace:
        add     t0, t0, t2
        dec     a0
        j       loop_func_change

func_change_ret:
        mv      a0, t0
        ld      ra, 3 * 8(sp)
        ld      s1, 4 * 8(sp)
        ld      s2, 5 * 8(sp)
        inc     sp, 6 * 8
        ret
        func_end func_change



        func_begin func_oct
func_oct:
        dec     sp, 4 * 8
        sd      ra, 3 * 8(sp)
        
        mv      a1, sp
        li      a2, 8
        call    decompose
        clr     t0
        li      a2, 10
loop_conv:
        blt     a0, sp, loop_conv_end
        lb      t1, (a0)
        mul     t0, t0, a2
        add     t0, t0, t1
        dec     a0
        j       loop_conv
loop_conv_end:
        mv      a0, t0
        ld      ra, 3 * 8(sp)
        inc     sp, 4 * 8
        ret
        func_end func_oct

