.data
CharPtr: .word 0 # Bien con tro, tro toi kieu asciiz
BytePtr: .word 0 # Bien con tro, tro toi kieu Byte
WordPtr: .word 0 # Bien con tro, tro toi kieu Word

.data
# Bien chua dia chi dau tien cua vung nho con trong (heap)
# Khai bao vùng heap và con trỏ tới đầu vùng có thể cấp phát
Sys_MyFreeSpace: .space 4096
Sys_TheTopOfFree: .word 0

.text
# Khoi tao vung nho cap phat dong
    jal SysInitMem

#-----------------------------------------------------------
# Cap phat cho bien con tro, gom 3 phan tu, moi phan tu 1 byte
#-----------------------------------------------------------
    la   a0, CharPtr
    addi a1, zero, 3
    addi a2, zero, 1
    jal  malloc

#-----------------------------------------------------------
# Cap phat cho bien con tro, gom 6 phan tu, moi phan tu 1 byte
#-----------------------------------------------------------
    la   a0, BytePtr
    addi a1, zero, 6
    addi a2, zero, 1
    jal  malloc

#-----------------------------------------------------------
# Cap phat cho bien con tro, gom 5 phan tu, moi phan tu 4 byte
#-----------------------------------------------------------
    la   a0, WordPtr
    addi a1, zero, 5
    addi a2, zero, 4
    jal  malloc

lock: j lock
    nop

#-----------------------------------------------------------
# Ham khoi tao cho viec cap phat dong
# @param    khong co
# @detail   Danh dau vi tri bat dau cua vung nho co the cap phat duoc
#-----------------------------------------------------------
SysInitMem: 
    la t0, Sys_TheTopOfFree  # Lay con tro chua dia chi top-of-free
    la t1, Sys_MyFreeSpace   # Lay dia chi dau tien cua heap
    sw t1, 0(t0)             # Luu lai
    ret

#-----------------------------------------------------------
# Ham cap phat bo nho dong cho cac bien con tro
# @param  [in/out]    $a0   Chua dia chi cua bien con tro can cap phat
#                           Khi ham ket thuc, dia chi vung nho duoc
#                           cap phat se luu tru vao bien con tro
# @param  [in]        $a1   So phan tu can cap phat
# @param  [in]        $a2   Kich thuoc 1 phan tu, tinh theo byte
# @return             $v0   Dia chi vung nho duoc cap phat
#-----------------------------------------------------------
malloc:   
    la    t0, Sys_TheTopOfFree
    lw    t1, 0(t0)         # t1 = dia chi dau tien con trong (base)
    sw    t1, 0(a0)         # *a0 = base (store into pointer variable)
    mv    a0, t1            # return base in a0
    mul   t2, a1, a2        # t2 = size_in_bytes = a1 * a2
    add   t1, t1, t2        # t1 = new top-of-free
    sw    t1, 0(t0)         # save new top-of-free
    ret
