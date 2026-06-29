#Midterm_Project_A_4

#Số hoàn hảo là số có giá trị bằng tổng các ước số không kể chính nó.
#Viết hàm kiểm tra một số có phải là số hoàn hảo không.
#Nhập số nguyên dương N từ bàn phím, in ra màn hình các số hoàn hảo nhỏ hơn N.

.data
msg1: .asciz "Nhập N: "
msg2: .asciz "\n"
msg3: .asciz "Số hoàn hảo thỏa mãn: "
.text
   li a7, 4
   la a0, msg1
   ecall                   #In dòng "Nhập N: "

   li a7, 5
   ecall                   #Nhập số nguyên N từ bàn phím

   mv t0, a0               #Gán t0 = a0

   li t1, 2                #Gán i = 2
   li s0, 2
 
loop_i:
   bge t1, t0, end

   mv t2, zero              #Cho tổng sum = 0
   li t3, 1                 #j = 1
   div t6, t1, s0        #t6 = t1/2 là giới hạn j

loop_j:
   blt t6, t3, check_sum    #Nếu t3 > t1/2 --> check_sum
   rem t4, t1, t3           #t4 = t1 mod(t3)
   bne t4, zero, next_j     #Nếu t4 != 0 thì tăng j, nếu t4 = 0 thì tăng sum
   add t2, t2, t3           #sum += j 

next_j:
   addi t3, t3, 1            #j += 1
   j loop_j

check_sum:
   beq t2, t1, print_i       #Nếu sum = i  --> in i

next_i:
   addi t1, t1, 1             #i += 1
   j loop_i

print_i:
   li a7, 4
   la a0, msg3
   ecall                    #In msg3

   mv a0, t1
   li a7, 1
   ecall                  #In i

   li a7, 4
   la a0, msg2
   ecall                  #Xuông dòng

   j next_i

end: 
   li a7, 10
   ecall                    #Kết thúc
