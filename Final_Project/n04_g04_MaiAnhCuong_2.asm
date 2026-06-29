# ===========================================================
# Bai 2: Ham lay gia tri cua bien con tro
# ===========================================================
.data
# Bien con tro va bien kiem tra ket qua
CharPtr:       .word 0
ReadPtrValue:  .word 0     # Luu gia tri cua CharPtr (dia chi heap)
ReadDataValue: .word 0     # Luu gia tri tai dia chi CharPtr tro toi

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
    # CharPtr se chua dia chi dau vung heap vua cap phat
    la   a0, CharPtr
    li   a1, 1
    li   a2, 4
    jal  malloc

    # Ghi gia tri 0x1111 vao vung ma CharPtr tro toi
    la   t0, CharPtr
    lw   t0, 0(t0)             # t0 = gia tri CharPtr = dia chi heap
    li   t1, 0x1111
    sw   t1, 0(t0)

    # Goi ham lay gia tri cua bien con tro
    # a0 = &CharPtr
    la   a0, CharPtr
    jal  GetPointerValue

    # Sau khi goi:
    # a0 = CharPtr = dia chi heap
    la   t0, ReadPtrValue
    sw   a0, 0(t0)

    # Doc gia tri tai dia chi ma CharPtr tro toi
    lw   t1, 0(a0)              # t1 = 0x1111
    la   t0, ReadDataValue
    sw   t1, 0(t0)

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
    lw   t1, 0(t0)              # t1 = dia chi trong hien tai
    mv   t2, a0                 # t2 = &bien con tro

    # Can chinh dia chi neu cap phat word 4 byte
    li   t3, 4
    bne  a2, t3, malloc_alloc

    addi t1, t1, 3
    andi t1, t1, -4             # Lam tron len boi so cua 4

malloc_alloc:
    sw   t1, 0(t2)              # Bien con tro = dia chi vung duoc cap phat
    mv   a0, t1                 # Tra ve dia chi base

    mul  t4, a1, a2             # So byte can cap phat
    add  t1, t1, t4
    sw   t1, 0(t0)              # Cap nhat top-of-free
    ret


# ===========================================================
# GetPointerValue
# a0 = dia chi cua bien con tro, vi du &CharPtr
# Tra ve a0 = gia tri cua bien con tro, vi du CharPtr
# ===========================================================
GetPointerValue:
    lw   a0, 0(a0)
    ret
