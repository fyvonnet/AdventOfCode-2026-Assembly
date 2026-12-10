        .include "macros.inc"


        .set    CLOCK_FREQ, 10000000
        .set    SYSCALL_PUTC, 0
        .set    SYSCALL_CLOCK, 1
        .set    SYSCALL_EXIT, 99


        .section .rodata

exit_succ_fmt:
        .string "Program exited successfully.\n"
exit_err_fmt:
        .string "Program exited with error %d.\n"
start_timer_fmt:
        .string "Starting timer\n"
stop_timer_fmt:
        #.string "Stoping timer. Elapsed time: "
        .string "Stoping timer. Elapsed time: %dh, %dmn, %ds, %dµs.\n"

#dbg1_fmt: .string "elapsed: %u\n"
#dbg2_fmt: .string "addr: %x (%d)\n"




        .text
        .balign 8



        .globl stop_timer
        .type stop_timer, @function
stop_timer:
        addi    sp, sp, -2 * 8
        sd      ra, 0 * 8(sp)

        mv      a1, a0
        li      a7, SYSCALL_CLOCK
        ecall

        sub     a0, a0, a1

        #li      t0, 10000000
        li      t0, CLOCK_FREQ
        rem     a4, a0, t0
        li      t0, 10
        div     a4, a4, t0
        div     a3, a3, t0
        li      t0, 60
        rem     a2, a3, t0
        div     a1, a2, t0
        la      a0, stop_timer_fmt
        call    printf

        ld      ra, 0 * 8(sp)
        addi    sp, sp, 2 * 8
        ret
        .size stop_timer, . - stop_timer



        .globl start_timer
        .type start_timer, @function
start_timer:
        addi    sp, sp, -2 * 8
        sd      ra, 0 * 8(sp)

        la      a0, start_timer_fmt
        call    printf
        li      a7, SYSCALL_CLOCK
        ecall

        ld      ra, 0 * 8(sp)
        addi    sp, sp, 2 * 8
        ret
        .size start_timer, . - start_timer

        .globl putc
        .type putc, @function
putc:
        li      a7, SYSCALL_PUTC
        ecall   
        ret
        .size putc, . - putc


        .globl exit
        .type exit, @function
exit:
        beqz    a0, exit_succ
        mv      a1, a0
        la      a0, exit_err_fmt
        call    printf
        li      a7, SYSCALL_EXIT
        ecall
exit_succ:
        la      a0, exit_succ_fmt
        call    printf
        li      a7, SYSCALL_EXIT
        ecall
        .size exit, . - exit

        
        # a0: ptr
        # a1: val
        # a2: count
        .globl memset
        .type memset, @function
memset:
        beqz    a2, memset_ret
        sb      a1, (a0)
        addi    a0, a0, 1
        addi    a2, a2, -1
        j       memset
memset_ret:
        ret
        .size   memset, . - memset



        # a0: dest
        # a1: src
        # a2: n
        .globl memcpy
        .type memcpy, @function
memcpy:
        mv a3, a0 # Copy destination
loop_memcpy:
        vsetvli t0, a2, e8, m8, ta, ma  # Vectors of 8b
        vle8.v v0, (a1)                 # Load bytes
        add a1, a1, t0                  # Bump pointer
        sub a2, a2, t0                  # Decrement count
        vse8.v v0, (a3)                 # Store bytes
        add a3, a3, t0                  # Bump pointer
        bnez a2, loop_memcpy            # Any more?
        ret
        .size   memcpy, . - memcpy



        .globl parse_integer
        .type parse_integer, @function
parse_integer:
        li      t1, 0                   # final value
        li      t3, 48                  # ASCII '0'
        li      t4, 57                  # ASCII '9'
        li      t5, 10                  # constant 10
        li      t6, 1                   # final multiplier

        lb      t2, 0(a0)
        li      t0, 43                  # ASCII '+'
        beq     t0, t2, skip_plus
        li      t0, 45                  # ASCII '-'
        bne     t0, t2, loop_parse_integer
        li      t6, -1
        addi    a0, a0, 1
loop_parse_integer:
        lb      t2, 0(a0)
        blt     t2, t3, end_parse_integer
        blt     t4, t2, end_parse_integer
        sub     t2, t2, t3
        mul     t1, t1, t5
        add     t1, t1, t2
        addi    a0, a0, 1
        j       loop_parse_integer
end_parse_integer:
        mul     a1, t1, t6
        ret
skip_plus:
        addi    a0, a0, 1
        j       loop_parse_integer
        .size   parse_integer, . - parse_integer


        .globl line_length
        func_begin line_length
line_length:
        li      t0, '\n'
        clr     t1
loop_line_length:
        lb      t2, (a0)
        beq     t2, t0, loop_line_length_end
        inc     t1
        inc     a0
        j       loop_line_length
loop_line_length_end:
        mv      a0, t1
        ret
        func_end line_length


        # a0: string
        # a1: char
        .globl move_to_next_char
        func_begin move_to_next_char
move_to_next_char:
        inc     a0
loop_move_to_next_char:
        lb      t0, (a0)
        beq     t0, a1, move_to_next_char_ret
        inc     a0
        j       loop_move_to_next_char
move_to_next_char_ret:
        ret
        func_end move_to_next_char

