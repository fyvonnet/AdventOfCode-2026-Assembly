        .include "macros.inc"


        .set    MAX_PATTERN_LENGTH, 32 * 1024


        .data
input:  .incbin "inputs/day04"
        .byte   0


        .section .rodata
fmt_ans:.asciz "Answer part %d: %d\n"


        .text

        .globl _start
        func_begin _start
_start:
        la      s0, input
        clr     s2
loop:
        mv      a0, s0
        call    line_length
        mv      s1, a0

        mv      a0, s0
        mv      a1, s1
        call    find_repeat_len
        add     s2, s2, a0

        add     s0, s0, s1
        inc     s0
        lb      t0, (s0)
        bnez    t0, loop

        la      a0, fmt_ans
        li      a1, 1
        mv      a2, s2
        call    printf

        la      s0, input
        la      s1, input
        li      t2, '\n'
loop_concat:
        lb      t0, (s0)
        beqz    t0, loop_concat_end
        beq     t0, t2, skip_nl
        sb      t0, (s1)
        inc     s1
skip_nl:
        inc     s0
        j       loop_concat
loop_concat_end:
        sb      t2, 0(s1)
        sb      x0, 1(s1)

        la      a0, input
        call    line_length
        mv      a1, a0
        la      a0, input
        call    find_repeat_len
        mv      a2, a0
        li      a1, 2
        la      a0, fmt_ans
        call    printf

        exit
        func_end _start



        # find repeat length
        # a0: string
        # a1: string len
        func_begin find_repeat_len
find_repeat_len:
        dec     sp, 4 * 8
        sd      s0, 0 * 8(sp)
        sd      s1, 1 * 8(sp)
        sd      s2, 2 * 8(sp)
        sd      ra, 3 * 8(sp)
        li      t0, MAX_PATTERN_LENGTH
        sub     sp, sp, t0

        mv      s0, a0
        li      s1, 1
        mv      s2, a1
loop_find_repeat_len:
        mv      a0, sp
        li      a1, '?'
        mv      a2, s1
        call    memset
        mv      a0, s0
        mv      a1, s2
        mv      a2, sp
        mv      a3, s1
        call    check_pattern
        bnez    a0, find_repeat_len_ret
        inc     s1
        j       loop_find_repeat_len
find_repeat_len_ret:
        mv      a0, s1

        li      t0, MAX_PATTERN_LENGTH
        add     sp, sp, t0
        ld      s0, 0 * 8(sp)
        ld      s1, 1 * 8(sp)
        ld      s2, 2 * 8(sp)
        ld      ra, 3 * 8(sp)
        inc     sp, 4 * 8
        ret
        func_end find_repeat_len



        # check the pattern on the whole string
        # a0: string
        # a1: string length
        # a2: pattern
        # a3: pattern length
        func_begin check_pattern
check_pattern:
        dec     sp, 6 * 8
        sd      s0, 0 * 8(sp)
        sd      s1, 1 * 8(sp)
        sd      s2, 2 * 8(sp)
        sd      s3, 3 * 8(sp)
        sd      ra, 4 * 8(sp)

        mv      s0, a0
        mv      s1, a1
        mv      s2, a2
        mv      s3, a3

loop_check_pattern:
        mv      a0, s0
        mv      a1, s2
        mv      a2, s3
        call    update_pattern
        clr     t0
        beqz    a0, check_pattern_ret
        set     t0
        add     s0, s0, s3
        sub     s1, s1, s3
        bgtz    s1, loop_check_pattern
check_pattern_ret:
        mv      a0, t0
        ld      s0, 0 * 8(sp)
        ld      s1, 1 * 8(sp)
        ld      s2, 2 * 8(sp)
        ld      s3, 3 * 8(sp)
        ld      ra, 4 * 8(sp)
        inc     sp, 6 * 8
        ret
        func_end check_pattern



        # check and update pattern on the portion of a string
        # a0: string
        # a1: pattern
        # a2: pattern length
        func_begin update_pattern
update_pattern:
        li      t4, '\n'
        li      t5, '?'
        clr     t6
loop_update_pattern:
        lb      t0, (a0)                          # load string char
        beq     t0, t4, update_pattern_ret_ok     # reached end of string, exit
        beq     t0, t5, loop_update_pattern_next  # ? is always valid, skip
        lb      t1, (a1)                          # load pattern char
        beq     t1, t5, pat_qmark                 # pattern is a ?, replace
        bne     t1, t0, update_pattern_ret        # pattern has a different letter than the string, exit
        j       loop_update_pattern_next          # pattern has the same letter, continue
pat_qmark:
        sb      t0, (a1)                          # replace ? in pattern with letter from string
loop_update_pattern_next:
        inc     a0
        inc     a1
        dec     a2
        bnez    a2, loop_update_pattern
update_pattern_ret_ok:
        set     t6
update_pattern_ret:
        mv      a0, t6
        ret
        func_end update_pattern

