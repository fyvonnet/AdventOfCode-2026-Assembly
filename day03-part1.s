        .include "macros.inc"

        .set    TREE, '#'
        .set    GROUND, '.'


        .data
input:  .incbin "inputs/day03"
        .byte   0


        .section .rodata
fmt_int:.asciz "%d\n"


        .text

        .globl _start
        func_begin _start
_start:
        la      a0, input
        call    line_length
        mv      s2, a0

        la      t0, input
        la      t1, input
        li      t2, '\n'
loop_input:
        lb      t3, (t0)
        inc     t0
        beq     t3, t2, skip_nl
        sb      t3, (t1)
        inc     t1
        beq     t3, x0, loop_input_end
skip_nl:
        j       loop_input
loop_input_end:

        clr     s4      # squares count
        clr     s1
loop_rows:
        clr     s0
loop_columns:
        mv      a0, s0
        mv      a1, s1
        mv      a2, s2
        call    is_tree
        bnez    a0, skip_soil
        mv      s10, s0
        mv      s11, s1
loop_square:
        inc     s10
        bge     s10, s2, loop_square_end
        inc     s11
        bge     s11, s2, loop_square_end
        mv      a0, s10
        mv      a1, s11
        mv      a2, s2
        call    is_tree
        bnez    a0, loop_square
        mv      a0, s0
        mv      a1, s11
        mv      a2, s2
        call    is_tree
        bnez    a0, loop_square
        mv      a0, s10
        mv      a1, s1
        mv      a2, s2
        call    is_tree
        bnez    a0, loop_square
        inc     s4
        j       loop_square
loop_square_end:
        nop
skip_soil:
        inc     s0
        blt     s0, s2, loop_columns
        inc     s1
        blt     s1, s2, loop_rows

        la      a0, fmt_int
        mv      a1, s4
        call    printf
        
        exit

        func_end _start


        # a0: column
        # a1: row
        # a2: side
        func_begin is_tree
is_tree:
        la      a3, input
        mul     a1, a1, a2
        add     a1, a1, a0
        add     a3, a3, a1
        li      t0, TREE
        lb      t1, (a3)
        sub     a0, t0, t1
        ret
        func_end is_tree
