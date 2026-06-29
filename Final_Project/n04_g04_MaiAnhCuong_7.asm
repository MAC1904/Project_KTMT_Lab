.data
# ===========================================================
# Bai 7: malloc2 cap phat mang 2 chieu kieu word
# RARS 1.6 - RISC-V
# ===========================================================

MatrixPtr:      .word 0

# Bien kiem tra ket qua
ReadM00:        .word 0
ReadM12:        .word 0
ReadM23:        .word 0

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
    # Cap phat mang Matrix[3][4]
    # a0 = &MatrixPtr
    # a1 = 3 dong
    # a2 = 4 cot
    #
    # Tong so phan tu = 3 x 4 = 12 word
    # Tong bo nho = 12 x 4 = 48 byte
    # -------------------------------------------------------
    la   a0, MatrixPtr
    li   a1, 3
    li   a2, 4
    jal  malloc2

    # -------------------------------------------------------
    # Ghi gia tri vao mang
    # Dia chi Matrix[i][j] =
    # MatrixPtr + ((i * soCot + j) * 4)
    # -------------------------------------------------------
    la   t0, MatrixPtr
    lw   t0, 0(t0)              # t0 = dia chi dau mang

    # Matrix[0][0] = 100
    li   t1, 100
    sw   t1, 0(t0)

    # Matrix[1][2] = 200
    # offset = (1 * 4 + 2) * 4 = 24 byte
    li   t1, 200
    sw   t1, 24(t0)

    # Matrix[2][3] = 300
    # offset = (2 * 4 + 3) * 4 = 44 byte
    li   t1, 300
    sw   t1, 44(t0)

    # -------------------------------------------------------
    # Doc lai cac gia tri de kiem tra
    # -------------------------------------------------------

    # ReadM00 = Matrix[0][0]
    lw   t1, 0(t0)
    la   t2, ReadM00
    sw   t1, 0(t2)

    # ReadM12 = Matrix[1][2]
    lw   t1, 24(t0)
    la   t2, ReadM12
    sw   t1, 0(t2)

    # ReadM23 = Matrix[2][3]
    lw   t1, 44(t0)
    la   t2, ReadM23
    sw   t1, 0(t2)

    # Ket thuc chuong trinh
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
# malloc2
#
# a0 = dia chi bien con tro nhan ket qua (&MatrixPtr)
# a1 = so dong
# a2 = so cot
#
# Tra ve:
# a0 = dia chi dau mang 2 chieu vua cap phat
#
# Cap phat mang word lien tuc trong bo nho:
# size = soDong * soCot * 4 byte
# ===========================================================
malloc2:
    # Luu dia chi bien con tro
    mv   t0, a0                 # t0 = &MatrixPtr

    # Tinh tong so word: soDong * soCot
    mul  t1, a1, a2             # t1 = rows * columns

    # Doi sang so byte: tongWord * 4
    slli t1, t1, 2              # t1 = rows * columns * 4

    # Lay top-of-free hien tai
    la   t2, Sys_TheTopOfFree
    lw   t3, 0(t2)              # t3 = dia chi dau block moi

    # Heap da can chinh word, nhung van can chinh lai de dam bao
    addi t3, t3, 3
    andi t3, t3, -4             # lam tron len boi cua 4

    # Luu dia chi dau mang vao MatrixPtr
    sw   t3, 0(t0)

    # Tra ve dia chi dau mang qua a0
    mv   a0, t3

    # Cap nhat top-of-free
    add  t3, t3, t1
    sw   t3, 0(t2)

    ret
