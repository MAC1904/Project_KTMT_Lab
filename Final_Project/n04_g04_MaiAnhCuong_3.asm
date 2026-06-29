# ===========================================================
# Bai 3: Ham lay dia chi cua bien con tro
# ===========================================================
.data
# Bien con tro
CharPtr:         .word 0

# Bien kiem tra ket qua
ReadPtrAddress:  .word 0     # Luu &CharPtr
ReadPtrValue:    .word 0     # Luu CharPtr
ReadDataValue:   .word 0     # Luu *CharPtr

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

    # Cap phat 1 word cho CharPtr
    # Sau lenh nay: CharPtr = dia chi vung heap moi
    la   a0, CharPtr
    li   a1, 1
    li   a2, 4
    jal  malloc

    # Ghi 0x1111 vao vung nho ma CharPtr tro toi
    la   t0, CharPtr
    lw   t0, 0(t0)              # t0 = CharPtr
    li   t1, 0x1111
    sw   t1, 0(t0)

    # Goi ham lay dia chi bien con tro
    # a0 = &CharPtr
    la   a0, CharPtr
    jal  GetPointerAddress

    # Sau khi goi: a0 = &CharPtr
    la   t0, ReadPtrAddress
    sw   a0, 0(t0)

    # Doc gia tri trong bien CharPtr
    # t1 = CharPtr = dia chi heap
    lw   t1, 0(a0)
    la   t0, ReadPtrValue
    sw   t1, 0(t0)

    # Doc du lieu tai dia chi CharPtr tro toi
    # t2 = *CharPtr = 0x1111
    lw   t2, 0(t1)
    la   t0, ReadDataValue
    sw   t2, 0(t0)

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
# malloc
# a0 = dia chi bien con tro nhan ket qua
# a1 = so phan tu can cap phat
# a2 = kich thuoc moi phan tu (byte)
# Tra ve: a0 = dia chi dau vung nho vua cap phat
# ===========================================================
malloc:
    la   t0, Sys_TheTopOfFree
    lw   t1, 0(t0)              # t1 = top-of-free hien tai
    mv   t2, a0                 # t2 = &bien con tro

    # Can chinh dia chi neu cap phat word 4 byte
    li   t3, 4
    bne  a2, t3, malloc_alloc

    addi t1, t1, 3
    andi t1, t1, -4

malloc_alloc:
    sw   t1, 0(t2)              # CharPtr = dia chi heap
    mv   a0, t1                 # tra ve dia chi heap

    mul  t4, a1, a2
    add  t1, t1, t4
    sw   t1, 0(t0)              # cap nhat top-of-free
    ret

# ===========================================================
# GetPointerAddress
# a0 = dia chi cua bien con tro, vi du &CharPtr
# Tra ve: a0 = dia chi cua bien con tro, vi du &CharPtr
# ===========================================================
GetPointerAddress:
    ret
