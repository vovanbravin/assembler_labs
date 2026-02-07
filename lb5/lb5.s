.data 

message_formula: .asciz "Formula: ((x & (-a)) ^ (y >> c)) + (z << b)\n" 

fisrt_result: .asciz "Result 1: " 

second_result: .asciz "Result 2: " 

new_line: .asciz "\n" 

 

.text 

.globl _start 

 

# --- Главная программа --- 

_start: 

    # Инициализация констант a, b, c в сохраняемых регистрах 

    li s0, 19  # a = 19 

    li s1, 6   # b = 6   

    li s2, 8   # c = 8 

 

    # Вывод формулы 

    li a7, 4 

    la a0, message_formula 

    ecall 

 

    # --- ПЕРВЫЙ СЛУЧАЙ --- 

    # Подготовка входных данных x, y, z 

    li a2, 1  # x = 1 

    li a3, 2  # y = 2 

    li a4, 3  # z = 3 

     

    # Вызов процедуры с помощью call 

    call function 

    # Сохранение результата в регистр a5 

    mv a5, a6 

     

    # Вывод результата для первого случая 

    la a0, fisrt_result 

    ecall 

    li a7, 1 

    mv a0, a5 

    ecall 

    li a7, 4 

    la a0, new_line 

    ecall 

 

    # --- ВТОРОЙ СЛУЧАЙ --- 

    # Подготовка входных данных x, y, z 

    li a2, 6235 # x = 6235 

    li a3, 2228  # y = 2228 

    li a4, 52  # z = 52     

    # Вызов процедуры с помощью jal 

    jal function 

  

 

    # Вывод результата для второго случая 

    la a0, second_result 

    ecall 

    li a7, 1 

    mv a0, a6 

    ecall 

    li a7, 4 

    la a0, new_line 

    ecall 

 

    # Завершение программы 

    li a7, 10 

    ecall 

     

function: 

    neg t0, s0     # t0 = -a 

    and t0, a2, t0 # t0 = x & (-a) 

    sra t1, a3, s2 # t1 = y >> c 

    xor t0, t0, t1 # t0 = (x & (-a)) ^ (y >> c)  

    sll t1, a4, s1 # t1 = z << b 

    add a6, t0, t1 # a6 = ((x & (-a)) ^ (y >> c)) + (z << b) 

    ret            # Возврат из функции 