# ===========================================================
# Bai 8: malloc2 + setArray + getArray
# ===========================================================
.data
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
    # Cap phat Matrix[3][4]
    # a0 = &MatrixPtr
    # a1 = so dong = 3
    # a2 = so cot = 4
    # -------------------------------------------------------
    la   a0, MatrixPtr
    li   a1, 3
    li   a2, 4
    jal  malloc2

    # -------------------------------------------------------
    # setArray(MatrixPtr, 4, 0, 0, 100)
    # Matrix[0][0] = 100
    #
    # a0 = dia chi dau mang
    # a1 = so cot
    # a2 = i
    # a3 = j
    # a4 = gia tri can gan
    # -------------------------------------------------------
    la   t0, MatrixPtr
    lw   a0, 0(t0)
    li   a1, 4
    li   a2, 0
    li   a3, 0
    li   a4, 100
    jal  setArray

    # setArray(MatrixPtr, 4, 1, 2, 200)
    # Matrix[1][2] = 200
    la   t0, MatrixPtr
    lw   a0, 0(t0)
    li   a1, 4
    li   a2, 1
    li   a3, 2
    li   a4, 200
    jal  setArray

    # setArray(MatrixPtr, 4, 2, 3, 300)
    # Matrix[2][3] = 300
    la   t0, MatrixPtr
    lw   a0, 0(t0)
    li   a1, 4
    li   a2, 2
    li   a3, 3
    li   a4, 300
    jal  setArray

    # -------------------------------------------------------
    # getArray(MatrixPtr, 4, 0, 0)
    # Doc Matrix[0][0]
    # -------------------------------------------------------
    la   t0, MatrixPtr
    lw   a0, 0(t0)
    li   a1, 4
    li   a2, 0
    li   a3, 0
    jal  getArray

    la   t0, ReadM00
    sw   a0, 0(t0)

    # Doc Matrix[1][2]
    la   t0, MatrixPtr
    lw   a0, 0(t0)
    li   a1, 4
    li   a2, 1
    li   a3, 2
    jal  getArray

    la   t0, ReadM12
    sw   a0, 0(t0)

    # Doc Matrix[2][3]
    la   t0, MatrixPtr
    lw   a0, 0(t0)
    li   a1, 4
    li   a2, 2
    li   a3, 3
    jal  getArray

    la   t0, ReadM23
    sw   a0, 0(t0)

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
# malloc2
# a0 = &MatrixPtr
# a1 = so dong
# a2 = so cot
# Tra ve a0 = dia chi dau mang
# ===========================================================
malloc2:
    mv   t0, a0                 # t0 = &MatrixPtr

    # So byte = so dong * so cot * 4
    mul  t1, a1, a2
    slli t1, t1, 2

    # Lay vi tri trong heap
    la   t2, Sys_TheTopOfFree
    lw   t3, 0(t2)

    # Can chinh dia chi theo word
    addi t3, t3, 3
    andi t3, t3, -4

    # Luu dia chi dau mang vao MatrixPtr
    sw   t3, 0(t0)
    mv   a0, t3

    # Cap nhat top-of-free
    add  t3, t3, t1
    sw   t3, 0(t2)

    ret

# ===========================================================
# setArray
#
# a0 = dia chi dau mang (MatrixPtr)
# a1 = so cot
# a2 = dong i
# a3 = cot j
# a4 = gia tri can gan
#
# Matrix[i][j] = value
# ===========================================================
setArray:
    # Vi tri phan tu theo so thu tu word:
    # index = i * soCot + j
    mul  t0, a2, a1
    add  t0, t0, a3

    # Doi index word sang offset byte
    slli t0, t0, 2

    # Dia chi Matrix[i][j]
    add  t1, a0, t0

    # Ghi gia tri
    sw   a4, 0(t1)

    ret

# ===========================================================
# getArray
#
# a0 = dia chi dau mang (MatrixPtr)
# a1 = so cot
# a2 = dong i
# a3 = cot j
#
# Tra ve:
# a0 = gia tri Matrix[i][j]
# ===========================================================
getArray:
    # index = i * soCot + j
    mul  t0, a2, a1
    add  t0, t0, a3

    # offset byte = index * 4
    slli t0, t0, 2

    # Dia chi Matrix[i][j]
    add  t1, a0, t0

    # Doc gia tri va tra ve qua a0
    lw   a0, 0(t1)

    ret
