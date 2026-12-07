        .include "macros.inc"


        .set    LAMP_ID,        0
        .set    LAMP_NLINKS,    4
        .set    LAMP_MARK,      8
        .set    LAMP_LINKS_OFF, 16
        .set    SIZEOF_LAMP,    32

        .set    CHUNKS_COUNT,   4096
        .set    CHUNKS_SIZE,    40
        .set    POOL_SIZE,      CHUNKS_SIZE * CHUNKS_COUNT


        .section .rodata
input:  .incbin "inputs/day06"
        .byte 0
fmt_int:.asciz  "%d\n"


        .text

        .globl _start
        func_begin _start
_start:
        la      a0, POOL_SIZE
        call    heap_alloc

        li      a1, CHUNKS_COUNT
        li      a2, CHUNKS_SIZE
        call    pool_init

        mv      a1, a0
        la      a0, compar_lamps_id
        call    redblacktree_init
        mv      s0, a0

        la      s10, input
        mv      a0, s10
loop_parse:
        call    parse_integer
        mv      s1, a1
        inc     a0
loop_parse_links:
        call    parse_integer
        mv      s10, a0
        mv      a2, a1
        mv      a1, s1
        mv      a0, s0
        call    insert_link
        mv      a0, s10
        lb      t0, (a0)
        li      t1, ','
        inc     a0
        beq     t0, t1, loop_parse_links
loop_parse_links_end:
        lb      t0, (a0)
        bnez    t0, loop_parse

        mv      a0, s0
        call    redblacktree_count_nodes
        mv      s2, a0
        fcvt.d.l        ft0, s2
        fsqrt.d         ft1, ft0
        fcvt.l.d        s2, ft1
        div2    s2

        dec     sp, 16
        mv      t0, sp
        dec     sp, 16
        sd      t0, (sp)
        mv      a0, s0
        la      a1, copy_corners
        mv      a2, sp
        call    redblacktree_inorder
        inc     sp, 16

        lw      s3, (sp)

        mv      a0, s0
        mv      a1, s3
        call    get_lamp
        set     t0
        sb      t0, LAMP_MARK(a0)

loop:
        mv      a0, s0
        mv      a1, s3
        mv      a2, sp
        call    find_two_unmarked

        mv      a0, s0
        lw      a1, 0(sp)
        lw      a2, 4(sp)
        call    find_common_unmarked
        mv      s3, a0

        dec     s2
        bnez    s2, loop

        la      a0, fmt_int
        mv      a1, s3
        call    printf

        exit
        func_end _start



        # a0: tree
        # a1: lamp 1 ID
        # a2: lamp 2 ID
        func_begin find_common_unmarked
find_common_unmarked:
        dec     sp, 8 * 8
        sd      s0, 0 * 8(sp)
        sd      s1, 1 * 8(sp)
        sd      s2, 2 * 8(sp)
        sd      s3, 3 * 8(sp)
        sd      s4, 4 * 8(sp)
        sd      s5, 5 * 8(sp)
        sd      s6, 6 * 8(sp)
        sd      ra, 7 * 8(sp)

        mv      s0, a0
        mv      s1, a1
        mv      s2, a2

        mv      a0, s0
        mv      a1, s1
        call    get_lamp
        mv      s1, a0
        
        mv      a0, s0
        mv      a1, s2
        call    get_lamp
        mv      s2, a0

        lw      s4, LAMP_NLINKS(s2)
        lw      s3, LAMP_NLINKS(s1)
        inc     s2, LAMP_LINKS_OFF
        inc     s1, LAMP_LINKS_OFF

loop_outer:
        mv      s5, s1  # inner links
        mv      s6, s3  # inner nlinks
loop_inner:
        lw      a0, (s2)
        lw      a1, (s5)
        bne     a0, a1, loop_inner_next
        mv      a0, s0
        call    get_lamp
        lb      t0, LAMP_MARK(a0)
        bnez    t0, loop_inner_next
        set     t0
        sb      t0, LAMP_MARK(a0)
        lw      a0, (s2)
        j       find_common_unmarked_ret
loop_inner_next:
        inc     s5, 4
        dec     s6
        bnez    s6, loop_inner
        inc     s2, 4
        dec     s4
        bnez    s4, loop_outer
        # should not reach here
        exit    1
find_common_unmarked_ret:
        ld      s0, 0 * 8(sp)
        ld      s1, 1 * 8(sp)
        ld      s2, 2 * 8(sp)
        ld      s3, 3 * 8(sp)
        ld      s4, 4 * 8(sp)
        ld      s5, 5 * 8(sp)
        ld      s6, 6 * 8(sp)
        ld      ra, 7 * 8(sp)
        inc     sp, 8 * 8
        ret
        func_end find_common_unmarked



        # a0: tree
        # a1: lamp ID
        # a2: destination ptr
        func_begin find_two_unmarked
find_two_unmarked:
        dec     sp, 6 * 8 
        sd      ra, 0 * 8(sp)
        sd      s0, 1 * 8(sp)
        sd      s1, 2 * 8(sp)
        sd      s2, 3 * 8(sp)
        sd      s3, 4 * 8(sp)
        sd      s4, 5 * 8(sp)

        mv      s0, a0
        mv      s2, a2

        call    get_lamp
        mv      s4, a0

        add     s3, s4, LAMP_LINKS_OFF
        lw      s4, LAMP_NLINKS(s4)
loop_find_two_unmarked:
        lw      s1, (s3)
        inc     s3, 4
        mv      a0, s0
        mv      a1, s1
        call    get_lamp
        lb      t0, LAMP_MARK(a0)
        bnez    t0, loop_find_two_unmarked_next
        set     t0
        sb      t0, LAMP_MARK(a0)
        sw      s1, (s2)
        inc     s2, 4
loop_find_two_unmarked_next:
        dec     s4
        bnez    s4, loop_find_two_unmarked

        clr     a0

        ld      ra, 0 * 8(sp)
        ld      s0, 1 * 8(sp)
        ld      s1, 2 * 8(sp)
        ld      s2, 3 * 8(sp)
        ld      s3, 4 * 8(sp)
        ld      s4, 5 * 8(sp)
        inc     sp, 6 * 8 
        ret
        func_end find_two_unmarked



        # a0: tree
        # a1: lamp ID
        func_begin get_lamp
get_lamp:
        dec     sp, 8 * 8
        sd      ra, 7 * 8(sp)
        sw      a1, LAMP_ID(sp)
        mv      a1, sp
        call    redblacktree_search
        ld      ra, 7 * 8(sp)
        inc     sp, 8 * 8
        ret
        func_end get_lamp



        # a0: lamp node
        # a1: dest pointer pointer
        func_begin copy_corners
copy_corners:
        dec     sp, 2 * 8
        sd      ra, 0 * 8(sp)
        sd      s1, 1 * 8(sp)

        lw      t0, LAMP_NLINKS(a0)
        li      t1, 2
        bne     t0, t1, copy_corners_ret

        mv      s1, a1

        lw      t0, LAMP_ID(a0)
        ld      t1, (s1)
        sw      t0, (t1)
        inc     t1, 4
        sd      t1, (s1)
copy_corners_ret:
        ld      ra, 0 * 8(sp)
        ld      s1, 1 * 8(sp)
        inc     sp, 2 * 8
        ret
        func_end copy_corners



        # a0: tree
        # a1: ID 1
        # a2: ID 2
        func_begin insert_link
insert_link:
        dec     sp, 4 * 8
        sd      s0, 0 * 8(sp)
        sd      s1, 1 * 8(sp)
        sd      s2, 2 * 8(sp)
        sd      ra, 3 * 8(sp)
        
        mv      s0, a0
        mv      s1, a1
        mv      s2, a2

        call    insert_pair

        mv      a0, s0
        mv      a1, s2
        mv      a2, s1
        call    insert_pair

        ld      s0, 0 * 8(sp)
        ld      s1, 1 * 8(sp)
        ld      s2, 2 * 8(sp)
        ld      ra, 3 * 8(sp)
        inc     sp, 4 * 8
        ret
        func_end insert_link



        # a0: tree
        # a1: ID 1
        # a2: ID 2
        func_begin insert_pair
insert_pair:
        dec     sp, 4 * 8
        sd      s0, 0 * 8(sp)
        sd      s1, 1 * 8(sp)
        sd      s2, 2 * 8(sp)
        sd      ra, 3 * 8(sp)

        mv      s0, a0
        mv      s1, a1
        mv      s2, a2

        mv      a0, s0
        call    redblacktree_alloc
        sw      s1, LAMP_ID(a0)
        sw      x0, LAMP_NLINKS(a0)
        sb      x0, LAMP_MARK(a0)
        
        mv      a1, a0
        mv      a0, s0
        call    redblacktree_insert_or_free

        lw      t0, LAMP_NLINKS(a0)
        slli    t1, t0, 2
        addi    t2, a0, LAMP_LINKS_OFF
        add     t2, t2, t1
        sw      s2, (t2)
        inc     t0
        sw      t0, LAMP_NLINKS(a0)

        ld      s0, 0 * 8(sp)
        ld      s1, 1 * 8(sp)
        ld      s2, 2 * 8(sp)
        ld      ra, 3 * 8(sp)
        inc     sp, 4 * 8
        ret
        func_end insert_pair



        func_begin compar_lamps_id
compar_lamps_id:
        lw      t0, LAMP_ID(a0)
        lw      t1, LAMP_ID(a1)
        sub     a0, t0, t1
        ret
        func_end compar_lamps_id


