#Midterm_Project_C_12

#Nhập vào xâu ký tự. Đổi các ký tự chữ hoa thành chữ thường và chữ thường thành chữ hoa. 
#Các ký tự khác giữ nguyên.
#Ví dụ: nhập vào xâu “xIn chAO 2023” => kết quả “XiN Chao 2023”.

.data
String: .space 256          #Nhập vào chuỗi 255 ký tự và '\0"
msg1: .asciz "Xâu nhập vào: "
msg2: .asciz "Xâu kết quả: "

.text
main:
    li a7, 4
    la a0, msg1
    ecall                       #In ra msg1
    
    li a7, 8
    la a0, String
    li a1, 256
    ecall                       #Nhập vào xâu từ bàn phím

    la a0, String               #a0 trỏ đến ký tự đầu tiên

loop:
    lb t0, 0(a0)                #Lấy ký tự đầu tiên của chuỗi 
    beq t0, zero, done          #Hết chuỗi --> nhảy đến done

    li t1, 'A'
    li t2, 'Z'
    blt t0, t1, check_lower     #Ko phải chữ hoa --> check chữ thường
    bgt t0, t2, check_lower     #Ko phải chữ hoa --> check chữ thường
    addi t0, t0, 32             #Đổi sang chữ thường
    sb t0, 0(a0)
    j next

check_lower:
    li t1, 'a'
    li t2, 'z'
    blt t0, t1, next            
    bgt t0, t2, next            #Nếu không phải chữ hoa lẫn chữ thường --> bỏ qua
    addi t0, t0, -32            #Chuyển sang chữ hoa
    sb t0, 0(a0)

next:
    addi a0, a0, 1              #Sang ký tự tiếp theo
    j loop

done:
    li a7, 4
    la a0, msg2                 
    ecall                       #In ra msg2
       
    li a7, 4
    la a0, String
    ecall                       #In xâu sau khi đổi

    li a7, 10
    ecall                       #Kết thúc

