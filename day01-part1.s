        .include "macros.inc"


        .set    ID, 0
        .set    CNT, 4
        .set    SIZEOF, 8
        .set    COUNT, 1000



        .section .rodata

input:  .incbin "inputs/day01"
        .byte   0
fmt_ans:.asciz "Answer part %d: %d\n"


        .text
        
        .globl _start
        func_begin _start
_start:
        li      t0, SIZEOF * COUNT
        sub     sp, sp, t0
        li      t0, COUNT
        clr     t1
        mv      t2, sp
loop_fill:
        sw      t1, ID(t2)
        sw      x0, CNT(t2)
        dec     t0
        inc     t1
        inc     t2, SIZEOF
        bnez    t0, loop_fill

        la      a0, input
loop_parse:
        call    parse_integer
        mul8    a1
        add     a1, a1, sp
        lw      t0, CNT(a1)
        inc     t0
        sw      t0, CNT(a1)
        inc     a0
        lb      t0, (a0)
        bnez    t0, loop_parse

        mv      a0, sp
        li      a1, COUNT
        li      a2, SIZEOF
        la      a3, compar_cnt
        call    quicksort

        mv      a0, sp
        call    mul_three_ids
        mv      a2, a0
        li      a1, 1
        la      a0, fmt_ans
        call    printf

        # search for first element with null count
        mv      a0, sp
loop_search:
        lw      t0, CNT(a0)
        beqz    t0, loop_search_end
        inc     a0, SIZEOF
        j       loop_search
loop_search_end:
        dec     a0, 3 * SIZEOF
        call    mul_three_ids

        mv      a2, a0
        li      a1, 2
        la      a0, fmt_ans
        call    printf
        
        exit 0
        func_end _start


        func_begin compar_cnt       
compar_cnt:
        lw      t0, CNT(a0)
        lw      t1, CNT(a1)
        sub     a0, t1, t0
        ret
        func_end compar_cnt       


        func_begin mul_three_ids
mul_three_ids:
        li      t0, 3
        li      a2, 1
loop_mul:
        lw      t2, ID(a0)
        mul     a2, a2, t2
        dec     t0
        inc     a0, SIZEOF
        bnez    t0, loop_mul
        mv      a0, a2
        ret
        func_end mul_three_ids


