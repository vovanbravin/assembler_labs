.data 

a: .word 19 

b: .word 6 

c: .word 8 

arr: .zero 40 

size: .word 10 

threshold: .word 228 

result: .asciz "\nresult = " 

array: .asciz "array: " 

 

.text 

.globl main 

 

main: 

#Инициализация регистров 

la a1, arr 

lw a2, size 

lw a7, a 

lw a4, b 

lw a5, c 

lw s6, threshold 

#Вызов инициализации массива 

call init_arr 

call function 

#Завершение программы 

li a0, 0  

li a7, 93  

ecall 

#Функция инициализации массива  

init_arr: 

mv t1, a1 #Адрес начала массива  

mv t2, a2 #Кол-во элементов  

li t3, 0 #Счетчик  

add t6, a7, a4 # t6 = a + b  

sub t6, t6, a5 # t6 = a + b - c 

#Вывод строки "array: " 

la a0, array 

li a7, 4 

ecall 

loop: 

beqz t3, first_element  

lw t4, -4(t1) # t4 = arr[i - 1]  

add t5, t4, t6 # t4 = arr[i - 1] + a + b - c  

sw t5, 0(t1) # Записываем обратно  

j next_element 

 

first_element: 

add t5, t6, a5 # t5 = a + b 

add t5, t5, a5 # t5 = a + b + c  

sw t5, 0(t1) # Записываем на место arr[0] 

 

next_element: 

#Вывод элемента 

mv a0, t5 

li a7, 1 

ecall  

#Вывод пробела 

li a0, 32 

li a7, 11 

ecall  

addi t1, t1, 4 # Сдвигаем адрес на начало  

addi t3, t3, 1 # Увеличиваем счетчик  

blt t3, t2, loop  

ret_init: 

ret 

 

function: 

mv t1, a1 # Адрес начала массива 

mv t2, a2 # Кол-во элементов 

#Вывод строчки "result = " 

la a0, result 

li a7, 4 

ecall 

lw t3, 20(t1) # t3 = arr[5] 

lw t4, 28(t1) # t3 = arr[7] 

lw t5, 32(t1) # t3 = arr[8] 

add t3, t3, t4 # t3 = arr[5] + arr[7] 

add t3, t3, t5 # t3 = arr[5] + arr[7] + arr[8] 

beq t3, s6, else_cond 

lw t3, 16(t1) # t3 = arr[4] 

or a3, t4, t3 # a3 = arr[7] | arr[4] 

mv a0, a3 

j ret_function 

else_cond: 

sub s7, t5, a4 # s7 = arr[8] - b 

mv a0, s7 

ret_function: 

li a7, 1 

ecall 

ret  

 