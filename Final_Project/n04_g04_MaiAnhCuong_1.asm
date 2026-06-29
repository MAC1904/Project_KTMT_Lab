# ===========================================================
# 1_full.asm
# Bao gồm cả hàm và ví dụ minh họa
# ===========================================================
.data
CharPtr:    .word 0
BytePtr:    .word 0
WordPtr:    .word 0

ReadChar0:  .word 0
ReadByte0:  .word 0
ReadWord0:  .word 0

# Heap từ cài đặt
Sys_MyFreeSpace:  .space 4096
Sys_TheTopOfFree: .word 0


.text
.globl main

# ===========================================================
# Chương trình chính (ví dụ minh họa sử dụng `malloc`)
# ===========================================================
main:
    # Khởi tạo heap
    jal  SysInitMem

    # -----------------------------
    # Cấp phát CharPtr: 3 bytes
    # -----------------------------
    la   a0, CharPtr
    li   a1, 3
    li   a2, 1
    jal  malloc

    # Ghi xâu "Hi" = 'H', 'i', '\0'
    la   t0, CharPtr
    lw   t0, 0(t0)          # t0 = địa chỉ vùng CharPtr

    li   t1, 72             # 'H'
    sb   t1, 0(t0)

    li   t1, 105            # 'i'
    sb   t1, 1(t0)

    sb   zero, 2(t0)        # '\0'

    # Đọc CharPtr[0] và lưu vào ReadChar0
    lb   t1, 0(t0)
    la   t2, ReadChar0
    sw   t1, 0(t2)


    # -----------------------------
    # Cấp phát BytePtr: 6 bytes
    # -----------------------------
    la   a0, BytePtr
    li   a1, 6
    li   a2, 1
    jal  malloc

    # Ghi BytePtr[0] = 10, BytePtr[1] = 20
    la   t0, BytePtr
    lw   t0, 0(t0)

    li   t1, 10
    sb   t1, 0(t0)

    li   t1, 20
    sb   t1, 1(t0)

    # Đọc BytePtr[0] và lưu vào ReadByte0
    lb   t1, 0(t0)
    la   t2, ReadByte0
    sw   t1, 0(t2)


    # -----------------------------
    # Cấp phát WordPtr: 5 words (4 bytes each)
    # -----------------------------
    la   a0, WordPtr
    li   a1, 5
    li   a2, 4
    jal  malloc

    # Ghi WordPtr[0] = 0x1111; WordPtr[1] = 0x2222
    la   t0, WordPtr
    lw   t0, 0(t0)

    li   t1, 0x1111
    sw   t1, 0(t0)

    li   t1, 0x2222
    sw   t1, 4(t0)

    # Đọc WordPtr[0] và lưu vào ReadWord0
    lw   t1, 0(t0)
    la   t2, ReadWord0
    sw   t1, 0(t2)


# Kết thúc chương trình (ecall để thoát)
done:
    li   a7, 10
    ecall

# ===========================================================
# SysInitMem
# Khởi tạo heap: top-of-free = địa chỉ đầu heap
# ===========================================================
SysInitMem:
    la   t0, Sys_TheTopOfFree
    la   t1, Sys_MyFreeSpace
    sw   t1, 0(t0)
    ret

# ===========================================================
# malloc
# a0 = địa chỉ biến con trỏ nhận kết quả (&ptrVar)
# a1 = số phần tử cần cấp phát
# a2 = kích thước mỗi phần tử (byte)
# Trả về: a0 = địa chỉ đầu vùng nhớ vừa cấp phát
# ===========================================================
malloc:
    la   t0, Sys_TheTopOfFree
    lw   t1, 0(t0)              # t1 = top-of-free hiện tại

    # Lưu địa chỉ biến con trỏ để ghi kết quả
    mv   t2, a0

    # Nếu cấp phát theo word (4 byte), căn chỉnh theo bội số của 4
    li   t3, 4
    bne  a2, t3, alloc_continue

    addi t1, t1, 3
    andi t1, t1, -4

alloc_continue:
    # Lưu địa chỉ heap vào biến con trỏ (CharPtr/BytePtr/WordPtr)
    sw   t1, 0(t2)

    # Trả về địa chỉ vùng vừa cấp phát
    mv   a0, t1

    # Cập nhật top-of-free
    mul  t4, a1, a2
    add  t1, t1, t4
    sw   t1, 0(t0)

    ret
    
