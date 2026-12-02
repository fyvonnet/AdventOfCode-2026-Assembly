        .include "macros.inc"



        .section .rodata
input:  .incbin "inputs/day02"
        .byte   0
colors: .ascii  "roygbv"
        .set    ncolors, . - colors
fmt_int: .asciz "%d\n"



        .bss
foo:    .zero   ncolors * 2
counters:
        .zero   ncolors * 4



        .text

        .globl _start
        func_begin _start
_start:
        li      t0, ncolors
        clr     t1
        la      t2, foo
        la      t3, colors
loop_cat:
        lb      t4, (t3)
        sb      t4, 0(t2)
        sb      t1, 1(t2)
        dec     t0
        inc     t1
        inc     t2, 2
        inc     t3
        bnez    t0, loop_cat

        la      a0, foo
        li      a1, ncolors
        li      a2, 2
        la      a3, compar_colors
        call    quicksort

        la      s0, input
        la      s2, counters
        dec     sp, 16
loop_input:
        lb      t0, (s0)
        inc     s0
        sb      t0, 0(sp)
        la      a0, foo
        li      a1, ncolors
        li      a2, 2
        la      a3, compar_colors
        mv      a4, sp
        call    binsearch
        beqz    a0, loop_input_end
        lb      t0, 1(a0)
        mul4    t0
        add     a0, t0, s2
        lw      t0, (a0)
        inc     t0
        sw      t0, (a0)
        j       loop_input
loop_input_end:

        clr     s0      # position
        clr     s2      # moves counter
        li      s3, ncolors
        la      s4, counters
loop:
        li      t0, ncolors
loop_search:
        add     t1, s0, t0
        rem     t1, t1, s3
        slli    t2, t1, 2
        add     t2, t2, s4
        lw      t3, (t2)
        bnez    t3, loop_search_end
        dec     t0
        bnez    t0, loop_search
        j       loop_end
loop_search_end:
        mv      s0, t1
        add     s2, s2, t0
        lw      t3, (t2)
        dec     t3
        sw      t3, (t2)
        j       loop
loop_end:
        
        la      a0, fmt_int
        mv      a1, s2
        call    printf
        exit    0
        func_end _start


        func_begin compar_colors
compar_colors:
        lb      t0, 0(a0)
        lb      t1, 0(a1)
        sub     a0, t0, t1
        ret
        func_end compar_colors

