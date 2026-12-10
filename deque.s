        .include "macros.inc"

        .set    DEQUE_POOL,     0
        .set    DEQUE_HEAD,     8
        .set    DEQUE_TAIL,     16
        .set    SIZEOF_DEQUE,   24

        .set    NODE_DATA,       0
        .set    NODE_NEXT,       8
        .set    SIZEOF_NODE,    16



        .text


        # a0: pool
        func_begin_glob deque_create
deque_create:
        dec     sp, 2 * 8
        sd      s0, 0 * 8(sp)
        sd      ra, 1 * 8(sp)

        mv      s0, a0

        call    pool_alloc
        sd      s0, DEQUE_POOL(a0)
        sd      x0, DEQUE_HEAD(a0)
        sd      x0, DEQUE_TAIL(a0)

        ld      s0, 0 * 8(sp)
        ld      ra, 1 * 8(sp)
        inc     sp, 2 * 8
        ret
        func_end deque_create



        # a0: deque
        func_begin_glob deque_pop_head
deque_pop_head:
        dec     sp, 4 * 8
        sd      s0, 0 * 8(sp)
        sd      s1, 1 * 8(sp)
        sd      s2, 2 * 8(sp)
        sd      ra, 3 * 8(sp)

        mv      s0, a0
        ld      t0, DEQUE_HEAD(s0)
        bnez    t0, head_not_null__
        clr     s1
        j       deque_pop_head_ret
head_not_null__:
        ld      s1, NODE_DATA(t0)
        ld      s2, NODE_NEXT(t0)
        sd      s2, DEQUE_HEAD(s0)
        ld      a0, DEQUE_POOL(s0)
        mv      a1, t0
        call    pool_free
        bnez    s2, deque_pop_head_ret
        sd      s2, DEQUE_TAIL(s0)
deque_pop_head_ret:
        mv      a0, s1
        ld      s0, 0 * 8(sp)
        ld      s1, 1 * 8(sp)
        ld      s2, 2 * 8(sp)
        ld      ra, 3 * 8(sp)
        inc     sp, 4 * 8
        ret
        func_end deque_pop_head



        # a0: deque
        # a1: data
        func_begin_glob deque_push_head
deque_push_head:
        dec     sp, 4 * 8
        sd      s0, 0 * 8(sp)
        sd      s1, 1 * 8(sp)
        sd      ra, 2 * 8(sp)

        mv      s0, a0
        mv      s1, a1

        ld      a0, DEQUE_POOL(a0)
        call    pool_alloc

        sd      s1, NODE_DATA(a0)
        sd      x0, NODE_NEXT(a0)

        ld      t0, DEQUE_HEAD(s0)
        bnez    t0, head_not_null
        sd      a0, DEQUE_HEAD(s0)
        sd      a0, DEQUE_TAIL(s0)
        j       deque_push_head_ret
head_not_null:
        sd      t0, NODE_NEXT(a0)
        sd      a0, DEQUE_HEAD(s0)

deque_push_head_ret:
        ld      s0, 0 * 8(sp)
        ld      s1, 1 * 8(sp)
        ld      ra, 2 * 8(sp)
        inc     sp, 4 * 8
        ret
        func_end deque_push_head



        # a0: deque
        # a1: data
        func_begin_glob deque_push_tail
deque_push_tail:
        dec     sp, 4 * 8
        sd      s0, 0 * 8(sp)
        sd      s1, 1 * 8(sp)
        sd      ra, 2 * 8(sp)

        mv      s0, a0
        mv      s1, a1

        ld      a0, DEQUE_POOL(a0)
        call    pool_alloc

        sd      s1, NODE_DATA(a0)
        sd      x0, NODE_NEXT(a0)

        ld      t0, DEQUE_HEAD(s0)
        bnez    t0, head_not_null_
        sd      a0, DEQUE_HEAD(s0)
        sd      a0, DEQUE_TAIL(s0)
        j       deque_push_tail_ret
head_not_null_:
        ld      t1, DEQUE_TAIL(s0)
        sd      a0, DEQUE_TAIL(s0)
        sd      a0, NODE_NEXT(t1)
deque_push_tail_ret:
        ld      s0, 0 * 8(sp)
        ld      s1, 1 * 8(sp)
        ld      ra, 2 * 8(sp)
        inc     sp, 4 * 8
        ret
        func_end deque_push_tail

