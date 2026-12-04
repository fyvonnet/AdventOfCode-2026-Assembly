        .include "macros.inc"

        .set    TREE, '#'
        .set    GROUND, '.'

        .set    COORD_C,        0
        .set    COORD_R,        4
        .set    SIZEOF_COORD,   8
        
        .set    MAX_TREES,      1500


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

        # remove newlines from input 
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

        li      t0, MAX_TREES * SIZEOF_COORD
        sub     sp, sp, t0

        # list all tree's coordinates
        la      t0, input
        mv      t1, sp
        clr     t2
        li      t3, TREE
loop_coords:
        lb      t4, (t0)
        beqz    t4, loop_coords_end
        bne     t4, t3, loop_coords_notree
        rem     t5, t2, s2
        div     t6, t2, s2
        sw      t5, COORD_C(t1)
        sw      t6, COORD_R(t1)
        inc     t1, SIZEOF_COORD
loop_coords_notree:
        inc     t0
        inc     t2
        j       loop_coords
loop_coords_end:
        li      t0, -1
        sw      t0, COORD_C(t1)
        sw      t0, COORD_R(t1)

        # every pair of points is a possible square side
        clr     s7              # valid sides counts
        mv      s0, sp
loop_outer:
        lw      s3, COORD_C(s0) # C1
        lw      s4, COORD_R(s0) # R1
        bltz    s4, loop_outer_end
        addi    s1, s0, SIZEOF_COORD
loop_inner:
        lw      t0, COORD_C(s1) # C2
        lw      t1, COORD_R(s1) # R2
        bltz    t1, loop_outer_next
        # distances between points 1 and 2:
        sub     t2, s3, t0      # a = C1 - C2
        sub     t3, s4, t1      # b = R1 - R2
        # coordinates for points 3 and 4
        add     a0, s3, t3      # C3 = C1 + b
        sub     a1, s4, t2      # R3 = R1 - a
        add     s5, t0, t3      # C4 = C2 + b
        sub     s6, t1, t2      # R4 = R2 - a
        # find if points 3 and 4 are valid
        mv      a2, s2
        call    is_tree
        bnez    a0, loop_inner_next
        mv      a0, s5
        mv      a1, s6
        mv      a2, s2
        call    is_tree
        bnez    a0, loop_inner_next
        inc     s7              # one more valid side
loop_inner_next:
        inc     s1, SIZEOF_COORD
        j       loop_inner
loop_outer_next:
        inc     s0, SIZEOF_COORD
        j       loop_outer
loop_outer_end:

        la      a0, fmt_int
        srli    a1, s7, 1       # divide count by 2
        call    printf
        
        exit
        func_end _start



        # a0: column
        # a1: row
        # a2: side length
        func_begin is_tree
is_tree:
        set     t6
        bltz    a0, is_tree_ret
        bltz    a1, is_tree_ret
        bge     a0, s2, is_tree_ret
        bge     a1, s2, is_tree_ret
        la      a3, input
        mul     a1, a1, a2
        add     a1, a1, a0
        add     a3, a3, a1
        lb      t1, (a3)
        li      t0, TREE
        sub     t6, t0, t1
is_tree_ret:
        mv      a0, t6
        ret
        func_end is_tree

