# ===========================================================
# Bai 6: Ham tinh tong luong bo nho da cap phat
# ===========================================================
.data
CharPtr:          .word 0
BytePtr:          .word 0
WordPtr:          .word 0

ReadTotalBefore:  .word 0     # Tong bo nho sau 3 lan malloc
ReadTotalAfter:   .word 0     # Tong bo nho sau khi free WordPtr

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

    # Cap phat CharPtr: 3 byte
    la   a0, CharPtr
    li   a1, 3
    li   a2, 1
    jal  malloc

    # Cap phat BytePtr: 6 byte
    la   a0, BytePtr
    li   a1, 6
    li   a2, 1
    jal  malloc

    # Cap phat WordPtr: 5 word = 20 byte
    la   a0, WordPtr
    li   a1, 5
    li   a2, 4
    jal  malloc

    # Tinh tong bo nho da cap phat
    jal  GetAllocatedMemory

    # Luu ket qua: 3 + 6 + 3 byte padding + 20 = 32 byte
    la   t0, ReadTotalBefore
    sw   a0, 0(t0)

    # Giai phong WordPtr (block cuoi)
    la   a0, WordPtr
    li   a1, 5
    li   a2, 4
    jal  free

    # Tinh lai tong bo nho da cap phat
    jal  GetAllocatedMemory

    # Sau free: 3 + 6 + 3 byte padding = 12 byte
    la   t0, ReadTotalAfter
    sw   a0, 0(t0)

    # Ket thuc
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

    # Can chinh khi cap phat word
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
# Chi giai phong duoc block cap phat cuoi cung
# a0 = &bien con tro
# a1 = so phan tu
# a2 = kich thuoc moi phan tu
# ===========================================================
free:
    mv   t0, a0
    lw   t1, 0(t0)              # t1 = dia chi dau block

    beq  t1, zero, free_done

    mul  t2, a1, a2             # t2 = so byte cua block

    la   t3, Sys_TheTopOfFree
    lw   t4, 0(t3)              # t4 = top hien tai
    add  t5, t1, t2             # t5 = cuoi block

    bne  t4, t5, free_done      # Khong phai block cuoi

    sw   t1, 0(t3)              # Thu hoi block
    sw   zero, 0(t0)            # Gan con tro = 0

free_done:
    ret


# ===========================================================
# GetAllocatedMemory
# Tra ve:
# a0 = tong so byte da cap phat trong heap
# ===========================================================
GetAllocatedMemory:
    la   t0, Sys_TheTopOfFree
    lw   t1, 0(t0)              # t1 = top hien tai

    la   t2, Sys_MyFreeSpace    # t2 = dau heap

    sub  a0, t1, t2             # a0 = top - dau heap
    ret
