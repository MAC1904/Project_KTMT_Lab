#Midterm_Project_B_13

#Nhập mảng số nguyên từ bàn phím. In ra màn hình số các phần tử có giá trị khác nhau trong mảng.

.data
arr: .space 400                #Cấp phát không gian cho 100 số nguyên
msg1: .asciz "Nhập số phần tử: "
msg2: .asciz "Nhập phần tử: "
msg3: .asciz "Số phần có giá trị khác nhau trong mảng là: "

.text
main: 
    li a7, 4
    la a0, msg1
    ecall                    #In msg
    
    li a7, 5
    ecall                    #Nhập số phần tử
    mv t0, a0                #Lưu t0 = số phần tử
    
    li t1, 0                 #i = 0

input_loop:
    bge t1, t0, process      #Nếu i >= n thì kết thúc nhập mảng
    
    li a7, 4
    la a0, msg2 
    ecall                    #In msg2
    
    li a7, 5
    ecall                    #Nhập phần tử
    mv t2, a0                #Lưu t2 = giá trị nhập
    
    la t3, arr               #t3 lưu địa chỉ đầu mảng
    slli t4, t1, 2           #t4 dịch trái 2 bit  --> t4 = i * 4
    add t3, t3, t4           #t3 lưu địa chỉ arr[i]
    sw t2, 0(t3)             #Lấy giá trị vừa nhập lưu vào địa chỉ arr[i]
    
    addi t1, t1, 1           #i += 1
    j input_loop
    
process:
    li t4, 0                 #Biến đếm count = 0
    li t1, 0                 #Gán lại i = 0
    
outer_loop:
    bge t1, t0, result       #Nếu i >= n --> result
    
    la t2, arr               #Đưa địa chỉ tại arr[0] vào t2
    slli t3, t1, 2           #t3 = i * 4
    add t2, t2, t3           #Lấy địa chỉ của arr[i]
    lw t5, 0(t2)             #t5 giữ giá trị arr[i]
    
    mv t6, zero              #j = 0
    li s0, 0                 #Con dấu

inner_loop:
    bge t6, t1, done         #Nếu j >= i --> done
    la t2, arr
    slli t3, t6, 2
    add t2, t2, t3
    lw s1, 0(t2)             #s1 giữ giá trị arr[j]
    
    beq t5, s1, found        #Nếu arr[i] = arr[j] -->  trùng số --> đóng dấu lại
    addi t6, t6, 1           #Nếu không trùng --> j++
    j inner_loop             #Quay lại vòng lặp
    
found:
    li s0, 1                 #Đóng dấu s0 = 1
    
done:
    beq s0, zero, not_found      #Nếu s = 0 --> không trùng --> count++
    j next_i                     #Khi trùng số --> bỏ qua để đếm tiếp
 
not_found:
    addi t4, t4, 1           #count++
    
next_i:
    addi t1, t1, 1           #Đếm hết dãy j --> i++
    j outer_loop
result:
    li a7, 4
    la a0, msg3
    ecall               #In msg3
    
    mv a0, t4
    li a7, 1
    ecall               #In count

    li a7, 10
    ecall               #Kết thúc           
