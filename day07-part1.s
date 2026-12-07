        .include "macros.inc"


        .set    MAX_LOCS,       850

        .set    ABSOLUTE,       0
        .set    RELATIVE,       1
        .set    BETWEEN,        2

        .set    LOC_LABEL,      0
        .set    LOC_LABEL1,     8
        .set    LOC_LABEL2,     16
        .set    LOC_COORDX,     24
        .set    LOC_COORDY,     28
        .set    LOC_TYPE,       32
        .set    SIZEOF_LOC,     40

        .set    GLOB_LOCS,      0
        .set    GLOB_NLOCS,     8


        .section .rodata
input:  .incbin "inputs/day07"
        .byte   0
shovel: .ascii  "SHOVEL "
fmt_coord:
        .asciz "%d,%d\n"



        .text

        .globl _start
        func_begin _start
_start:
        dec     sp, 16
        mv      gp, sp

        la      a0, MAX_LOCS * SIZEOF_LOC
        call    heap_alloc
        sd      a0, GLOB_LOCS(gp)

        la      a0, input
        ld      s0, GLOB_LOCS(gp)
        clr     s1
loop_parse:
        lb      t0, (a0)
        beqz    t0, loop_parse_end
        inc     s1
        call    parse_hash
        sd      a1, LOC_LABEL(s0)
        inc     a0, 4   # skip " is "

        lb      t0, (a0)
        li      t1, 'a'
        beq     t0, t1, parse_at
        li      t1, 'b'
        beq     t0, t1, parse_bet
parse_rel:
        li      t0, RELATIVE
        sb      t0, LOC_TYPE(s0)
        call    parse_integer
        sw      a1, LOC_COORDX(s0)
        inc     a0      # skip ","
        call    parse_integer
        sw      a1, LOC_COORDY(s0)
        inc     a0, 6   # skip " FROM "
        call    parse_hash
        sd      a1, LOC_LABEL1(s0)
        sd      x0, LOC_LABEL2(s0)
        inc     a0
        inc     s0, SIZEOF_LOC
        j       loop_parse

parse_at:
        li      t0, ABSOLUTE
        sb      t0, LOC_TYPE(s0)
        inc     a0, 3   # skip "at "
        call    parse_integer
        sw      a1, LOC_COORDX(s0)
        inc     a0      # skip ","
        call    parse_integer
        sw      a1, LOC_COORDY(s0)
        sd      x0, LOC_LABEL1(s0)
        sd      x0, LOC_LABEL2(s0)
        inc     a0
        inc     s0, SIZEOF_LOC
        j       loop_parse

parse_bet:
        li      t0, BETWEEN
        sb      t0, LOC_TYPE(s0)
        inc     a0, 8   # skip "between "
        call    parse_hash
        sd      a1, LOC_LABEL1(s0)
        inc     a0, 5   # skip " and "
        call    parse_hash
        sd      a1, LOC_LABEL2(s0)
        sw      x0, LOC_COORDX(s0)
        sw      x0, LOC_COORDY(s0)
        inc     a0
        inc     s0, SIZEOF_LOC
        j       loop_parse
loop_parse_end:
        sw      s1, GLOB_NLOCS(gp)

        ld      a0, GLOB_LOCS(gp)
        lw      a1, GLOB_NLOCS(gp)
        li      a2, SIZEOF_LOC
        la      a3, compar_labels
        call    quicksort

        la      a0, shovel
        call    parse_hash
        mv      a0, a1
        call    get_coords

        mv      a2, a1
        mv      a1, a0
        la      a0, fmt_coord
        call    printf
        
        exit
        func_end _start



        # a0: label
        func_begin get_coords
get_coords:
        dec     sp, 10 * 8
        sd      s0, 6 * 8(sp)
        sd      s1, 7 * 8(sp)
        sd      s2, 8 * 8(sp)
        sd      ra, 9 * 8(sp)
        
        sd      a0, LOC_LABEL(sp)

        ld      a0, GLOB_LOCS(gp)
        lw      a1, GLOB_NLOCS(gp)
        li      a2, SIZEOF_LOC
        la      a3, compar_labels
        mv      a4, sp
        call    binsearch
        mv      s0, a0

        lb      t0, LOC_TYPE(s0)
        li      t1, ABSOLUTE
        beq     t0, t1, get_coords_abs
        li      t1, RELATIVE
        beq     t0, t1, get_coords_rel
        li      t1, BETWEEN
        beq     t0, t1, get_coords_bet
        # should not reach here
        exit    1

get_coords_bet:
        ld      a0, LOC_LABEL1(s0)
        call    get_coords
        mv      s1, a0
        mv      s2, a1
        ld      a0, LOC_LABEL2(s0)
        call    get_coords
        add     a0, a0, s1
        add     a1, a1, s2
        div2    a0
        div2    a1
        j       get_coords_ret

get_coords_rel:
        lw      s1, LOC_COORDX(s0)
        lw      s2, LOC_COORDY(s0)
        ld      a0, LOC_LABEL1(s0)
        call    get_coords
        add     a0, a0, s1
        add     a1, a1, s2
        j       get_coords_ret

get_coords_abs:
        lw      a0, LOC_COORDX(s0)
        lw      a1, LOC_COORDY(s0)
        #j      get_coords_ret

get_coords_ret:
        sw      a0, LOC_COORDX(s0)
        sw      a1, LOC_COORDY(s0)
        li      t0, ABSOLUTE
        sb      t0, LOC_TYPE(s0)
        sd      x0, LOC_LABEL1(s0)
        sd      x0, LOC_LABEL2(s0)
        ld      s0, 6 * 8(sp)
        ld      s1, 7 * 8(sp)
        ld      s2, 8 * 8(sp)
        ld      ra, 9 * 8(sp)
        inc     sp, 10 * 8
        ret
        func_end get_coords



        func_begin compar_labels
compar_labels:
        ld      t0, LOC_LABEL(a0)
        ld      t1, LOC_LABEL(a1)
        sub     a0, t0, t1
        ret
        func_end compar_labels



        func_begin parse_hash
parse_hash:
        li      t1, ' '
        li      t2, '\n'
        clr     a1
loop_parse_hash:
        lb      t0, (a0)
        beq     t0, t1, loop_parse_hash_end
        beq     t0, t2, loop_parse_hash_end
        slli    a1, a1, 8
        or      a1, a1, t0
        inc     a0
        j       loop_parse_hash
loop_parse_hash_end:
        ret
        func_end parse_hash


