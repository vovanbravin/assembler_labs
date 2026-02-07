; Лабораторная работа №3, вариант 4 (шифр 1.5.4) 

; Исходные данные: a, b, i, k (16-битные целые) 

; Результат: res 

.MODEL SMALL 

.STACK 100h 

.DATA 

    a DW ? ; Пример значения a 

    b DW ? ; Пример значения b 

    i DW ? ; Пример значения i 

    k DW ? ; Пример значения k   

    i1 DW 15 ; Результат fn1 

    i2 DW 20 ; Результат fn2 

    res DW ? ; Результат fn3 

.CODE 

start: 

    mov ax,@DATA 

    mov ds,ax 

    ; Главная вычислительная часть (начало) – 32 команды 

    ; Сравнение a и b для выбора ветви вычислений 

 

 

    mov ax, i   ; ax = i (помещаем в ax i) 

    shl ax, 1   ; ax = 2 * i  (арифметический сдвиг влево на 1 эквивалентен умножению на 2 в десятичной СС) 

 

    mov cx,a ; ax = a (помещаем в ax a) 

    cmp cx,b ; Сравнение a и b 

 

    jg a_greater_b ; Если a > b, переход к метке a_greater_b 

    ; Ветка a <= b: вычисление i1 = 3 * i + 4, i2 = 6 - 6 * i 

 

    mov i1, 4   ; i1 = 4 (помещаем в i1 4) 

    mov i2, 6   ; i2 = 6 (помещаем в i2 6) 

 

    add ax, i   ; ax = 3 * i (добавляем к ax i) 

    add i1, ax  ; i1 = 3 * i + 4 (добавляем к i1 ax) 

 

    shl ax, 1   ; ax = 6 * i (арифметический сдвиг влево на 1 эквивалентен умножению на 2 в десятичной СС) 

    sub i2, ax  ; i2 = 6 - 6 * i (вычитаем из i2 ax) 

 

    jmp calc_f3 ; Переход к вычислению fn3 

 

 

a_greater_b: 

    ; Ветка a > b: вычисление i1 = 15 - 2 * i, i2 = 20 - 4 * i 

 

    sub i1,ax ; i1 = 15 - 2 * i (вычитаем из i1 ax) 

 

    shl ax, 1; ax = i * 4 (арифметический сдвиг влево на 1 эквивалентен умножению на 2 в десятичной СС)    

    sub i2,ax ; i2 = 20 - 4 * i (вычитаем из i2 ax) 

 

 

calc_f3: 

    ; Вычисление res = fn3(i1, i2, k) 

 

    cmp k, 0; Проверка k >= 0 (устанавливает флаги) 

    jge k_greater_zero; Если k >= 0, переходим к вычислению max(-6, -2i) 

 

    ; Ветка k < 0: res = min(|i1 - i2|,2) 

 

    mov ax, i1 ; ax = i1 (помещаем в ax i1) 

    sub ax, i2; ax = i1 - i2 (вычитаем из ax i2) 

 

    jns positive_minus ; Если разность неотрицательная, переход к сохранению 

 

    neg ax ; Иначе берется модуль разности 

 

 

positive_minus: 

    cmp ax, 2; Сравниваем |i1 - i2| с 2 

    jle store_result;  Переходим если |i1 - i2| < 2 

    mov ax, 2; ax = 2 (помещаем в ax 2) 

 

 

store_result:     

    mov res,ax ; res = min(|i1 - i2|, 2) 

    jmp end_prog ; Переход к завершению программы 

 

k_greater_zero: 

    ; Ветка k >= 0: res = max(-6, -i2) 

     

    mov ax,i2 ; ax = i2 

    neg ax    ; ax = -i2 

    cmp ax, -6 

    jg ax_is_bigger; 

    mov ax, -6 

 

ax_is_bigger: 

    mov res, ax 

 

 

end_prog: 

    ; Завершение программы 

    mov ax, 4C00h ; Функция завершения программы DOS 

    int 21h ; Вызов прерывания DOS 

end start