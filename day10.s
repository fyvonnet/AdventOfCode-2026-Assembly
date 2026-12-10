        .include "macros.inc"


        .set    MAX_WIDTH,      100
        .set    MAX_HEIGHT,     50

        .set    GLOB_GRID,      0
        .set    GLOB_POOL,      8
        .set    GLOB_WIDTH,     16
        .set    GLOB_HEIGHT,    20
        .set    GLOB_POOLCNT,   24

        .set    CRYSTAL,        '#'
        .set    PATH,           '.'
        .set    ROBOT,          '@'
        .set    SHELTER,        'S'
        .set    VISITED,        0b10000000
        .set    SYM_MASK,       0b01111111

        .set    CHUNKS_COUNT,   32
        .set    CHUNKS_SIZE,    40

        .set    ROB_COORD_X,    0
        .set    ROB_COORD_Y,    4
        .set    ROB_STEPS,      8
        .set    SIZEOF_ROB,     12



        .section .rodata
input:  .incbin "inputs/day10"
        .byte   0
fmt_int:.asciz  "%d\n"
xmoves: .word    0, -1,  0,  1
ymoves: .word   -1,  0,  1,  0



        .text


        func_begin_glob _start
_start:
        dec     sp, 32
        mv      gp, sp

        la      a0, MAX_WIDTH * MAX_HEIGHT
        call    heap_alloc
        sd      a0, GLOB_GRID(gp)

        la      a0, CHUNKS_SIZE * CHUNKS_COUNT
        call    heap_alloc
        sd      a0, GLOB_POOL(gp)

        la      s0, input
        li      s7, 1
        dec     sp, 16 * 16
loop_main:
        mv      a0, s0
        call    line_length
        sw      a0, GLOB_WIDTH(gp)
        
        ld      s1, GLOB_GRID(gp)
        lw      s2, GLOB_WIDTH(gp)
        clr     s3
        li      s4, CRYSTAL
loop_copy_grid:
        inc     s3
        mv      a0, s1
        mv      a1, s0
        mv      a2, s2
        call    memcpy
        add     s0, s0, s2
        inc     s0
        add     s1, s1, s2
        lb      t0, (s0)
        beq     t0, s4, loop_copy_grid
        sb      x0, (s1)
        sw      s3, GLOB_HEIGHT(gp)

        clr     s1
        clr     s2
        lw      s3, GLOB_WIDTH(gp)
        mv      s4, sp
        li      s5, ROBOT
        clr     s6
loop_find_robots:
        mv      a0, s2
        li      a1, 1   # all robots are on row 1
        call    get_square_addr
        lb      t0, (a0)
        bne     t0, s5, loop_find_robots_next
        sw      s2, (s4)
        inc     s4, 4
        inc     s1
loop_find_robots_next:
        inc     s2
        blt     s2, s3, loop_find_robots

        mv      s2, sp
loop_robots:
        lw      a0, (s2)
        call    solve_robot
        add     s6, s6, a0

        dec     s1
        inc     s2, 4
        bnez    s1, loop_robots
        
        mul     s7, s7, s6
        lb      t0, (s0)
        inc     s0
        bnez    t0, loop_main

        mv      a1, s7
        la      a0, fmt_int
        call    printf

        exit
        func_end _start



        # a0: X
        func_begin solve_robot
solve_robot:
        dec     sp, 6 * 8
        sd      s0, 0 * 8(sp)
        sd      s1, 1 * 8(sp)
        sd      s2, 2 * 8(sp)
        sd      s3, 3 * 8(sp)
        sd      ra, 4 * 8(sp)
        dec     sp, 32

        mv      s0, a0
        la      s1, 1   # robots start at row 1
        clr     s2

        ld      a0, GLOB_POOL(gp)
        li      a1, CHUNKS_COUNT
        li      a2, CHUNKS_SIZE
        call    pool_init

        ld      a0, GLOB_POOL(gp)
        call    deque_create
        mv      s3, a0

        ld      a0, GLOB_POOL(gp)
        call    pool_alloc
        sw      s0, ROB_COORD_X(a0)
        sw      s1, ROB_COORD_Y(a0)
        sw      s2, ROB_STEPS(a0)

        mv      a1, a0
        mv      a0, s3
        call    deque_push_tail

loop_solve_robot:
        mv      a0, s3
        call    deque_pop_head
        bnez    a0, loop_solve_robot_ok
        # should not exhaust the queue without reaching the shelter
        exit    2
loop_solve_robot_ok:
        lw      s0, ROB_COORD_X(a0)
        lw      s1, ROB_COORD_Y(a0)
        lw      s2, ROB_STEPS(a0)

        mv      a1, a0
        ld      a0, GLOB_POOL(gp)
        call    pool_free

        mv      a0, s0
        mv      a1, s1
        call    get_square_addr
        lb      t0, (a0)
        andi    t0, t0, SYM_MASK
        li      t1, SHELTER
        beq     t0, t1, solve_robot_ret
        inc     s2

        mv      a0, s0
        mv      a1, s1
        mv      a2, sp
        call    get_neighb_coords
        mv      s4, sp
        li      s5, 4
loop_enqueue:
        lw      a0,  0(s4)
        lw      a1, 16(s4)
        call    get_square_addr
        lb      t0, (a0)
        andi    t6, t0, VISITED
        bnez    t6, loop_enqueue_next
        li      t1, CRYSTAL
        beq     t0, t1, loop_enqueue_next
        ori     t0, t0, VISITED
        sb      t0, (a0)
        ld      a0, GLOB_POOL(gp)
        call    pool_alloc
        lw      s0,  0(s4)
        lw      s1, 16(s4)
        sw      s0, ROB_COORD_X(a0)
        sw      s1, ROB_COORD_Y(a0)
        sw      s2, ROB_STEPS(a0)
        mv      a1, a0
        mv      a0, s3
        call    deque_push_tail
loop_enqueue_next:
        inc     s4, 4
        dec     s5
        bnez    s5, loop_enqueue
        j       loop_solve_robot
solve_robot_ret:
        mv      a0, s2
        inc     sp, 32
        ld      s0, 0 * 8(sp)
        ld      s1, 1 * 8(sp)
        ld      s2, 2 * 8(sp)
        ld      s3, 3 * 8(sp)
        ld      ra, 4 * 8(sp)
        inc     sp, 6 * 8
        ret
        func_end solve_robot



        # a0: X
        # a1: Y
        func_begin get_square_addr
get_square_addr:
        lw      t0, GLOB_WIDTH(gp)
        mul     t0, t0, a1
        add     t0, t0, a0
        ld      t1, GLOB_GRID(gp)
        add     a0, t1, t0
        ret
        func_end get_square_addr



        # a0: X
        # a1: Y
        # a2: dest
        func_begin get_neighb_coords
get_neighb_coords:
        li      t0, 4
        vsetvli x0, t0, e32, m1
        la      t0, xmoves
        la      t1, ymoves
        vle32.v v0, (t0)
        vle32.v v1, (t1)
        addi    a3, a2, 16
        vadd.vx v2, v0, a0
        vadd.vx v3, v1, a1
        vse32.v v2, (a2)
        vse32.v v3, (a3)
        ret
        func_end get_neighb_coords

