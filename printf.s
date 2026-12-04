	

        .section .rodata
symbols:.string "0123456789ABCDEF"
wrong_fmt: .string "Wrong format character: %c\n"


        .text
	.balign 8


	.globl	printf
	.type	printf, @function
printf:
	;mv	t0, sp

	addi	sp, sp, -96
	sd	ra,  8(sp)
	sd	s0, 16(sp)
	sd	s1, 24(sp)
	sd	s2, 32(sp)
	sd	a1, 40(sp)
	sd	a2, 48(sp)
	sd	a3, 56(sp)
	sd	a4, 64(sp)
	sd	a5, 72(sp)
	sd	a6, 80(sp)
	sd	a7, 88(sp)

	mv	s0, a0
	mv	s1, t0
	add	s1, sp, 40

printf_loop:
	lb	t0, (s0)
	beqz	t0, printf_loop_end
	li	t1, '%'
	beq	t0, t1, print_arg
	mv	a0, t0
	call	putc
	j	print_arg_next
print_arg_ret:
	addi	s1, s1, 8
print_arg_next:
        addi    s0, s0, 1
	j	printf_loop

print_arg:
        addi    s0, s0, 1
	lb	t0, (s0)
        li      t1, '%'
        beq     t0, t1, arg_percent
        li      t1, 'c'
        beq     t0, t1, arg_char
        li      t1, 'd'
        beq     t0, t1, arg_int
        li      t1, 'u'
        beq     t0, t1, arg_unsigned
        li      t1, 'x'
        beq     t0, t1, arg_hex
        li      t1, 's'
        beq     t0, t1, arg_str
	la	a0, wrong_fmt
	mv	a1, t0
        call    printf
	j	print_arg_ret

arg_percent:
        la      a0, '%'
        call    putc
        addi    s1, s1, -8
	j	print_arg_ret

arg_char:
	lb	a0, (s1)
	call	putc
	j	print_arg_ret

arg_str:
	ld	a0, (s1)
	call	puts
	j	print_arg_ret

arg_int:
        ld      a0, (s1)
        li      a1, -1
        call    print_dec
	j	print_arg_ret

arg_unsigned:
        ld      a0, (s1)
        mv      a1, x0
        call    print_udec
	j	print_arg_ret

arg_hex:
        ld      a0, (s1)
        call    print_hexa
	j	print_arg_ret

printf_loop_end:
	ld	ra,  8(sp)
	ld	s0, 16(sp)
	ld	s1, 24(sp)
	ld	s2, 32(sp)
	addi	sp, sp, 96
	ret
	.size	printf, .-printf



        .globl puts
        .type puts, @function
puts:
        addi    sp, sp, -2 * 8
        sd      ra,  0 * 8(sp)
        sd      s0,  1 * 8(sp)

        mv      s0, a0
loop_puts:
        lb      a0, (s0)
        beqz    a0, loop_puts_end
        call    putc
        addi    s0, s0, 1
        j       loop_puts
loop_puts_end:
        ld      ra,  0 * 8(sp)
        ld      s0,  1 * 8(sp)
        addi    sp, sp, 2 * 8
        ret
        .size   puts, . - puts


        .type   print_hexa, @function
print_hexa:
        addi    sp, sp, -4 * 8 
        sd      s0,  0 * 8(sp)
        sd      s1,  1 * 8(sp)
        sd      ra,  2 * 8(sp)

        mv      s0, a0

        li      a0, '0'
        call    putc
        li      a0, 'x'
        call    putc

        li      s1, 16
loop_print_hexa:
        li      t0, 0xF000000000000000
        and     t1, s0, t0
        srli    t2, t1, 60
        la      t3, symbols
        add     t4, t3, t2
        lb      a0, (t4)
        call    putc
        slli    s0, s0, 4
        addi    s1, s1, -1
        bnez    s1, loop_print_hexa

        ld      s0,  0 * 8(sp)
        ld      s1,  1 * 8(sp)
        ld      ra,  2 * 8(sp)
        addi    sp, sp, 4 * 8 
        ret
        .size   print_hexa, . - print_hexa


        .type   print_udec, @function
print_udec:
        addi    sp, sp, -4 * 8
        sd      s0,  0 * 8(sp)
        sd      s1,  1 * 8(sp)
        sd      ra,  2 * 8(sp)

        mv      s0, a0

        bnez    s0, unot_zero
        li      a0, '0'
        call    putc
        j       print_udec_ret
unot_zero:

        li      s1, 1
        li      t0, 9
loop_udivisor:
        divu    t1, s0, s1
        bleu    t1, t0, loop_print_udec
        li      t2, 10
        mul     s1, s1, t2
        j       loop_udivisor

loop_print_udec:
        divu    t0, s0, s1
        addi    a0, t0, '0'
        call    putc
        remu    s0, s0, s1
        li      t0, 10
        divu    s1, s1, t0
        bnez    s1, loop_print_udec

print_udec_ret:
        ld      s0,  0 * 8(sp)
        ld      s1,  1 * 8(sp)
        ld      ra,  2 * 8(sp)
        addi    sp, sp, 4 * 8
        ret
        .size   print_udec, . - print_dec



        .type   print_dec, @function
print_dec:
        addi    sp, sp, -4 * 8
        sd      s0,  0 * 8(sp)
        sd      s1,  1 * 8(sp)
        sd      ra,  2 * 8(sp)

        mv      s0, a0

        bnez    s0, not_zero
        li      a0, '0'
        call    putc
        j       print_dec_ret
not_zero:
        bgtz    s0, not_neg
#        bnez    a1, not_neg
        la      a0, '-'
        call    putc
        neg     s0, s0
not_neg:

        li      s1, 1
        li      t0, 9
loop_divisor:
        div     t1, s0, s1
        ble     t1, t0, loop_print_dec
        li      t2, 10
        mul     s1, s1, t2
        j       loop_divisor

loop_print_dec:
        div     t0, s0, s1
        addi    a0, t0, '0'
        call    putc
        rem     s0, s0, s1
        li      t0, 10
        div     s1, s1, t0
        bnez    s1, loop_print_dec

print_dec_ret:
        ld      s0,  0 * 8(sp)
        ld      s1,  1 * 8(sp)
        ld      ra,  2 * 8(sp)
        addi    sp, sp, 4 * 8
        ret
        .size   print_dec, . - print_dec


        

