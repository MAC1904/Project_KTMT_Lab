# ===========================================================
# Bai 4: Copy 2 con tro xau ky tu
# ===========================================================
.data
SourcePtr:      .word 0
DestPtr:        .word 0

# Dung de kiem tra ket qua
ReadFirstChar:  .word 0
ReadLastChar:   .word 0

# Heap tu cai dat
Sys_MyFreeSpace:  .space 4096
Sys_TheTopOfFree: .word 0

.text
.globl main

# ===========================================================
# Chuong trinh chinh
# ===========================================================
main:
    # Khoi tao heap
    jal  SysInitMem

    # -------------------------------------------------------
    # Cap phat SourcePtr: 6 byte cho xau "Hello\0"
    # -------------------------------------------------------
    la   a0, SourcePtr
    li   a1, 6
    li   a2, 1
    jal  malloc

    # Ghi "Hello\0" vao SourcePtr
    la   t0, SourcePtr
    lw   t0, 0(t0)

    li   t1, 'H'
    sb   t1, 0(t0)
    li   t1, 'e'
    sb   t1, 1(t0)
    li   t1, 'l'
    sb   t1, 2(t0)
    sb   t1, 3(t0)
    li   t1, 'o'
    sb   t1, 4(t0)
    sb   zero, 5(t0)

    # -------------------------------------------------------
    # Cap phat DestPtr: 6 byte
    # -------------------------------------------------------
    la   a0, DestPtr
    li   a1, 6
    li   a2, 1
    jal  malloc

    # -------------------------------------------------------
    # Goi CopyStringPointers
    # a0 = SourcePtr (dia chi xau nguon)
    # a1 = DestPtr   (dia chi xau dich)
    # -------------------------------------------------------
    la   t0, SourcePtr
    lw   a0, 0(t0)

    la   t0, DestPtr
    lw   a1, 0(t0)

    jal  CopyStringPointers

    # Kiem tra ky tu dau cua xau dich: 'H'
    la   t0, DestPtr
    lw   t0, 0(t0)
    lbu  t1, 0(t0)
    la   t2, ReadFirstChar
    sw   t1, 0(t2)

    # Kiem tra ky tu cuoi cua xau dich: 'o'
    lbu  t1, 4(t0)
    la   t2, ReadLastChar
    sw   t1, 0(t2)

    # Ket thuc chuong trinh
    li   a7, 10
    ecall

# ===========================================================
# SysInitMem
# ===========================================================
SysInitMem:
    la   t0, Sys_TheTopOfFree
    la   t1, Sys_MyFreeSpace
    sw   t1, 0(t0)
    ret

# ===========================================================
# malloc
# a0 = dia chi bien con tro nhan ket qua
# a1 = so phan tu
# a2 = kich thuoc moi phan tu (byte)
# Tra ve: a0 = dia chi dau vung nho vua cap phat
# ===========================================================
malloc:
    la   t0, Sys_TheTopOfFree
    lw   t1, 0(t0)
    mv   t2, a0

    # Can chinh neu cap phat word
    li   t3, 4
    bne  a2, t3, malloc_alloc

    addi t1, t1, 3
    andi t1, t1, -4

malloc_alloc:
    sw   t1, 0(t2)
    mv   a0, t1

    mul  t4, a1, a2
    add  t1, t1, t4
    sw   t1, 0(t0)
    ret

# ===========================================================
# CopyStringPointers
# a0 = dia chi xau nguon
# a1 = dia chi xau dich
# Sao chep tung byte, bao gom ca '\0'
# ===========================================================
CopyStringPointers:
copy_loop:
    lbu  t0, 0(a0)          # Doc 1 ky tu tu nguon
    sb   t0, 0(a1)          # Ghi ky tu sang dich

    beq  t0, zero, copy_done

    addi a0, a0, 1
    addi a1, a1, 1
    j    copy_loop

copy_done:
    ret
