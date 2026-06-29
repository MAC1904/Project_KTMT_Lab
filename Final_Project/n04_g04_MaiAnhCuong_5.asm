# ===========================================================
# Bai 5: Giai phong bo nho da cap phat cho bien con tro
# ===========================================================
.data
CharPtr:          .word 0
ReadBeforeFree:   .word 0     # Luu gia tri CharPtr truoc free
ReadAfterFree:    .word 0     # Luu gia tri CharPtr sau free
ReadTopBefore:    .word 0     # Luu top-of-free truoc free
ReadTopAfter:     .word 0     # Luu top-of-free sau free

# Heap tu cai dat
Sys_MyFreeSpace:   .space 4096
Sys_TheTopOfFree:  .word 0


.text
.globl main

# ===========================================================
# Chuong trinh chinh
# ===========================================================
main:
    # Khoi tao heap
    jal  SysInitMem

    # -------------------------------------------------------
    # Cap phat CharPtr: 6 byte de luu xau "Hello\0"
    # -------------------------------------------------------
    la   a0, CharPtr
    li   a1, 6
    li   a2, 1
    jal  malloc

    # Ghi xau "Hello\0" vao vung CharPtr tro toi
    la   t0, CharPtr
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

    # Luu CharPtr truoc khi free
    la   t0, CharPtr
    lw   t1, 0(t0)
    la   t2, ReadBeforeFree
    sw   t1, 0(t2)

    # Luu top-of-free truoc khi free
    la   t0, Sys_TheTopOfFree
    lw   t1, 0(t0)
    la   t2, ReadTopBefore
    sw   t1, 0(t2)

    # -------------------------------------------------------
    # Goi free
    # a0 = &CharPtr
    # a1 = so phan tu = 6
    # a2 = kich thuoc moi phan tu = 1 byte
    # -------------------------------------------------------
    la   a0, CharPtr
    li   a1, 6
    li   a2, 1
    jal  free

    # Luu CharPtr sau khi free
    la   t0, CharPtr
    lw   t1, 0(t0)
    la   t2, ReadAfterFree
    sw   t1, 0(t2)

    # Luu top-of-free sau khi free
    la   t0, Sys_TheTopOfFree
    lw   t1, 0(t0)
    la   t2, ReadTopAfter
    sw   t1, 0(t2)

    # Ket thuc
    li   a7, 10
    ecall

# ===========================================================
# SysInitMem
# Khoi tao heap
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

    # Can chinh dia chi neu cap phat word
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
# free
# a0 = dia chi cua bien con tro can giai phong, vi du &CharPtr
# a1 = so phan tu da cap phat
# a2 = kich thuoc moi phan tu (byte)
#
# Chuc nang:
# - Dua Sys_TheTopOfFree ve dau vung cua bien con tro.
# - Gan bien con tro bang 0 de danh dau da giai phong.
#
# Dieu kien:
# - Vung nay phai la vung duoc malloc gan nhat.
# ===========================================================
free:
    # t0 = &CharPtr
    mv   t0, a0

    # t1 = CharPtr = dia chi dau vung can giai phong
    lw   t1, 0(t0)

    # Neu con tro da bang 0 thi khong lam gi
    beq  t1, zero, free_done

    # t2 = tong so byte da cap phat
    mul  t2, a1, a2

    # Kiem tra vung nay co phai vung cap phat cuoi khong
    la   t3, Sys_TheTopOfFree
    lw   t4, 0(t3)              # t4 = top-of-free hien tai
    add  t5, t1, t2             # t5 = CharPtr + so byte

    bne  t4, t5, free_done      # Khong phai block cuoi -> khong free

    # Dua top-of-free ve dia chi dau cua block
    sw   t1, 0(t3)

    # Gan bien con tro = 0
    sw   zero, 0(t0)

free_done:
    ret
