        .include "macros.inc"



        .section .rodata

input:  .incbin "inputs/day02"
        .byte   0
colors: .ascii  "roygbv"
        .set    ncolors, . - colors
fmt:    .asciz "%d\n"


        .text

        .globl _start
        func_begin _start
_start:
        clr     s0
        li      s1, '\n'
        la      s2, input
        clr     s3
        li      s4, ncolors
loop:
        lb      a1, (s2)
        beq     a1, s1, loop_end
        inc     s2
        mv      a0, s0
        call    move
        add     s3, s3, a0
        add     s0, s0, a0
        rem     s0, s0, s4
        j       loop
loop_end:

        mv      a1, s3
        la      a0, fmt
        call    printf
        exit    0
        func_end _start


        # a0: position
        # a1: instruction
        func_begin move
move:
        clr     t0
        la      t1, colors
        li      t2, ncolors
loop_move:
        inc     t0
        inc     a0
        rem     a0, a0, t2
        add     t3, t1, a0
        lb      t4, (t3)
        bne     t4, a1, loop_move
        
        mv      a0, t0
        ret
        func_end move

