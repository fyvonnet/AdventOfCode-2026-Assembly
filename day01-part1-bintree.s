        .include "macros.inc"


        .set    ID, 0
        .set    CNT, 4
        .set    SIZEOF, 8
        .set    COUNT, 1000



        .set    CHUNKS_COUNT,     1002
        .set    CHUNKS_SIZE,      40
        .set    POOL_SIZE,      CHUNKS_COUNT * CHUNKS_SIZE



        .section .rodata

input:  .incbin "inputs/day01"
        .byte   0
fmt_ans:.asciz "Answer part %d: %d\n"


        .text
        
        .globl _start
        func_begin _start
_start:
        la      a0, __heap_bottom
        la      a1, __heap_size
        call    arena_init

        la      a0, __heap_bottom
        li      a1, POOL_SIZE
        call    arena_alloc
        mv      s0, a0

        mv      a0, s0
        li      a1, CHUNKS_COUNT
        li      a2, CHUNKS_SIZE
        call    pool_init

        la      a0, compar_id
        mv      a1, s0
        call    redblacktree_init
        mv      s1, a0

        la      a0, input
loop_parse:
        call    parse_integer
        mv      s2, a0
        mv      s3, a1
        mv      a0, s0
        call    pool_alloc
        sw      s3, ID(a0)
        sw      x0, CNT(a0)
        mv      a1, a0
        mv      a0, s1
        call    redblacktree_insert_or_free
        lw      t0, CNT(a0)
        inc     t0
        sw      t0, CNT(a0)
        addi    a0, s2, 1
        lb      t0, (a0)
        bnez    t0, loop_parse

        mv      a0, s1
        call    redblacktree_count_nodes
        mv      s2, a0

        li      t0, 8
        mul     a1, s2, t0
        la      a0, __heap_bottom
        call    arena_alloc
        mv      s3, a0

        dec     sp, 16
        sd      s3, (sp)
        mv      a0, s1
        la      a1, copy_node
        mv      a2, sp
        call    redblacktree_inorder

        mv      a0, s3
        mv      a1, s2
        li      a2, SIZEOF
        la      a3, compar_cnt
        call    quicksort

        mv      a0, s3
        li      a1, 1
        call    mul_three_ids

        dec     s2, 3
        li      t0, SIZEOF
        mul     s2, s2, t0
        add     a0, s3, s2
        li      a1, 2
        call    mul_three_ids
        
        exit    0
        func_end _start


        func_begin compar_id
compar_id:
        lw      t0, ID(a0)
        lw      t1, ID(a1)
        sub     a0, t0, t1
        ret
        func_end compar_id


        func_begin compar_cnt       
compar_cnt:
        lw      t0, CNT(a0)
        lw      t1, CNT(a1)
        sub     a0, t1, t0
        ret
        func_end compar_cnt       


        func_begin mul_three_ids
mul_three_ids:
        dec     sp, 16
        sd      ra, (sp)

        li      t0, 3
        li      a2, 1
loop_mul:
        lw      t2, ID(a0)
        mul     a2, a2, t2
        dec     t0
        inc     a0, SIZEOF
        bnez    t0, loop_mul
        mv      a0, a2
        la      a0, fmt_ans
        call    printf

        ld      ra, (sp)
        inc     sp, 16
        ret
        func_end mul_three_ids


        func_begin copy_node
copy_node:
        lw      t0, ID(a0)
        lw      t1, CNT(a0)
        ld      t2, (a1)
        sw      t0, ID(t2)
        sw      t1, CNT(t2)
        inc     t2, SIZEOF
        sd      t2, (a1)
        ret
        func_end copy_node

