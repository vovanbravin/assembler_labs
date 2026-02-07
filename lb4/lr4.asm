; Лабораторная работа №4, вариант 4 (4г) 

; Замена вектора 09h, преобразование цифр строки в двоичный вид 

 

.MODEL small 

.STACK 1000h 

 

.DATA 

; --- Буфер ввода (формат для INT 21h AH=0Ah) --- 

STR1HEAD    DB 50h,0 

STR1        DB 80 DUP('*'),0Ah,0Dh,'$' 

 

; --- Буфер вывода --- 

OUTBUF      DB 200 DUP(0) 

 

; --- Сообщения --- 

PROMPT1 DB 'Enter string:$' 

WAITMSG DB 0Dh,0Ah,'Press any key...','$' 

WAITMSG2 DB 0Dh,0Ah,'Press Enter to exit...','$' 

NEWLINE DB 0Dh,0Ah,'$' 

 

; --- Сохранение старого вектора 09h 

OLD_VEC     DD 0 

 

; --- Флаги --- 

WORK_DONE   DB 0 

ENTER_PRESSED DB 0 

 

.CODE 

 

; ---------------------------------------------- 

; Ввод строки (DOS AH=0Ah) 

; ---------------------------------------------- 

StringRead PROC NEAR 

    push dx ; Сохраняем значение регистра DX 

    mov ah,0Ah ; Подготавливаем вызов функции DOS 0Ah 

    int 21h ; Читает строку с клавиатуры и записывает её в память по адресу DS:DX 

    pop dx ; Восстанавливаем значение регистра DX 

    ret ; Возвращается в основную программу 

StringRead ENDP 

 

; ---------------------------------------------- 

; Вывод строки (DOS AH=09h) 

; ---------------------------------------------- 

PrintDOS PROC NEAR 

    push dx ; Сохраняем значение регистра DX 

    mov ah,09h ; Подготавливаем вызов функции DOS 09h 

    int 21h ; Выводит строку находящуюся по адресу DS:DX до символа $ 

    pop dx ; Восстанавливаем значение регистра DX 

    ret ; Возвращается в основную программу  

PrintDOS ENDP 

 

; ---------------------------------------------- 

; Получение вектора (AH=35h) - возвращает ES:BX 

; ---------------------------------------------- 

GetVector PROC NEAR 

    mov ah,35h ; Помещаем в AH 35h (код получения адреса обработчика текущего прерывания) 

    int 21h ; Вызываем DOS, ES:BX получает сегмент:смещение старого обработчика 

    ret ; Возвращается в основную программу 

GetVector ENDP 

 

; ---------------------------------------------- 

; Преобразование одной цифры в двоичный вид 

; Вход: BL = цифра (0..9) 

; ---------------------------------------------- 

BinConvert PROC NEAR 

    push cx ; Сохраняем CX 

    mov cx,4 ; Нужно обработать 4 бита (от 3 до 0) 

NextBit: 

    mov al,bl ; Берем исходную цифру 

    test al,8 ; Проверяем старший бит (8 = 1000b) 

    jz ZeroBit ; Если не установлен, пишем '0' 

    mov al,'1' ; Помещаем в AL '1' 

    stosb ; Записываем AL в память по адресу ES:DI 

    jmp SkipZero 

ZeroBit: 

    mov al,'0' ; Помещаем в AL '0' 

    stosb ; Записываем AL в память по адресу ES:DI 

SkipZero: 

    shl bl,1 ; Сдвигаем число влево, чтобы следующий бит стал старшим 

    loop NextBit ; Повторяем для всех 4 бит 

    mov al,' ' ; Добавляем пробел между числами 

    stosb ; Записываем AL в память по адресу ES:DI 

    pop cx ; Восстанавливаем CX 

    ret ; Возвращаемся в программу 

BinConvert ENDP 

 

; ---------------------------------------------- 

; Преобразование всей строки 

; ---------------------------------------------- 

ConvertString PROC NEAR 

    push ax ; Сохраняем AX 

    push bx ; Сохраняем BX 

    push cx ; Сохраняем CX 

    push si ; Сохраняем SI 

    push di ; Сохраняем DI 

 

    mov ax,@DATA ; Загружаем в AX сегмент данных программы (.DATA) 

    mov ds,ax ; Устанавливаем DS на сегмент данных, чтобы работать с переменными 

    mov es,ax ; Устанавливаем ES на тот же сегмент для команд работы со строками/буферами 

 

    lea si, STR1 ; SI получает адрес начала строки ввода 

    lea di, OUTBUF ; DI получает адрес буфера вывода 

 

    mov cl,[STR1HEAD+1] ; В CL помещаем длину введенной строки 

    xor ch,ch ; Зануляем CH 

    cld ; Сброс флага направления (DF = 0), чтобы команды обработки строк шли слева направо 

 

ConvLoop: 

    cmp cx,0 ; Проверка на пустую строку 

    je DoneConv ; Если длина строки равняется 0, преобразование закончено 

    lodsb ; Загружаем следующий байт строки из DS:SI в AL 

    dec cx ; Уменьшаем счетчик символов CX на 1 

    cmp al,0Dh ; Сравниваем текущий символ с кодом Enter 

    je DoneConv ; Если это Enter, преобразование завершено 

    cmp al,'0' ; Сравниваем символ с '0' 

    jb SkipChar ; Если символ меньше '0', пропускаем его 

    cmp al,'9' ; Сравниваем символ с '9' 

    ja SkipChar ; Если символ больше '9', пропускаем его 

 

    sub al,'0' ; Сохраняем в AL цифру 

    mov bl,al ; Сохраняем значение AL в BL 

    call BinConvert ; Вызываем процедуру преобразования одной цифры 

 

SkipChar: 

    jmp ConvLoop ; Переходим к следующему символу 

 

DoneConv: 

    mov al,'$' ; Записываем в AL символ $ (символ окончания строки) 

    stosb ; Записываем AL в память по адресу ES:DI 

 

    pop di ; Восстанавливаем DI 

    pop si ; Восстанавливаем SI 

    pop cx ; Восстанавливаем CX 

    pop bx ; Восстанавливаем BX 

    pop ax ; Восстанавливаем AX 

    ret ; Возвращается в основную программу 

ConvertString ENDP 

 

; ---------------------------------------------- 

; Обработчик прерывания 09h 

; ---------------------------------------------- 

ROUT_09 PROC FAR 

    push ax ; Сохраняем AX 

    push ds ; Сохраняем DS 

    push bx ; Сохраняем BX 

    push dx ; Сохраняем DX 

     

    mov ax, @DATA 

    mov ds, ax 

     

    in al, 60h ; Считываем скан-код из порта клавиатуры 

     

    ; Проверяем, не является ли нажатая клавиша Enter (скан-код 1Ch) 

    cmp al, 1Ch 

    jne not_enter 

     

    ; Обработка Enter 

    mov byte ptr [ENTER_PRESSED], 1 

     

    ; Проверяем, была ли уже нажата какая-то клавиша 

    cmp byte ptr [WORK_DONE], 0 

    jne restore_only  ; Если WORK_DONE = 1, просто восстанавливаем 

     

    ; Если это первое нажатие (WORK_DONE = 0) - конвертируем и выводим 

    call ConvertString ; Конвертируем строку 

    mov dx, OFFSET NEWLINE 

    call PrintDOS 

    mov dx, OFFSET OUTBUF 

    call PrintDOS ; Выводим результат 

    jmp set_and_restore 

 

not_enter: 

    ; Обработка других клавиш 

    mov byte ptr [ENTER_PRESSED], 0 

     

    ; Проверяем, не обрабатывали ли мы уже нажатие 

    cmp byte ptr [WORK_DONE], 1 

    je exit  ; Если уже обрабатывали, просто выходим 

     

    ; Первое нажатие - конвертируем и выводим 

    call ConvertString ; Конвертируем строку 

    mov dx, OFFSET NEWLINE 

    call PrintDOS 

    mov dx, OFFSET OUTBUF 

    call PrintDOS ; Выводим результат 

     

    mov byte ptr [WORK_DONE], 1 ; Устанавливаем флаг обработки 

    jmp exit 

 

restore_only: 

    call ClearKeyboardBuffer 

    ; Enter нажат после предыдущей клавиши - просто восстанавливаем обработчик 

    jmp restore_handler 

 

set_and_restore: 

 

    call ClearKeyboardBuffer 

    ; Enter нажат как первая клавиша - устанавливаем флаг и восстанавливаем 

    mov byte ptr [WORK_DONE], 1 

 

restore_handler: 

    ; ВОССТАНАВЛИВАЕМ ОРИГИНАЛЬНЫЙ ВЕКТОР ПРЕРЫВАНИЯ 

    mov dx, word ptr OLD_VEC     ; В DX помещаем смещение 

    mov ax, word ptr OLD_VEC+2   ; В AX помещаем сегмент 

    push ds                      ; Сохраняем текущий DS! 

    mov ds, ax                   ; Помещаем в DS сегмент оригинального обработчика 

    mov ah, 25h                  ; Функция установки вектора прерывания 

    mov al, 09h                  ; Прерывание клавиатуры 

    int 21h                      ; Восстанавливаем оригинальный вектор 

    pop ds                       ; Восстанавливаем DS 

 

exit: 

    ; Посылаем EOI контроллеру прерываний 

    mov al, 20h 

    out 20h, al 

     

    pop dx ; Восстанавливаем DX 

    pop bx ; Восстанавливаем BX 

    pop ds ; Восстанавливаем DS 

    pop ax ; Восстанавливаем AX 

 

    jmp dword ptr OLD_VEC 

 

ROUT_09 ENDP 

 

ClearKeyboardBuffer PROC 

    push ax 

    push es 

    push di 

     

    ; Очищаем буфер клавиатуры BIOS 

    mov ax, 0040h 

    mov es, ax 

    mov di, 001Ah        ; ES:DI = указатель на голову буфера 

    mov word ptr es:[001Ah], 001Eh ; Устанавливаем голову и хвост буфера 

    mov word ptr es:[001Ch], 001Eh ; в одно место (очистка) 

     

    pop di 

    pop es 

    pop ax 

    ret 

ClearKeyboardBuffer ENDP 

 

; ---------------------------------------------- 

; Ожидание любой клавиши 

; ---------------------------------------------- 

WaitForAnyKey PROC NEAR 

    push ax ; Сохраняем ax 

    push ds ; Сохраняем ds 

     

    mov ax, @DATA 

    mov ds, ax 

     

    mov byte ptr [WORK_DONE], 0 ; Помещаем 0 в WORK_DONE 

    mov byte ptr [ENTER_PRESSED], 0 ; Помещаем 0 в ENTER_PRESSED 

     

WaitLoop1: 

    cmp byte ptr [WORK_DONE], 0 ; Сравниваем с 0 

    je WaitLoop1 ; Если 0, продолжаем ожидать 

     

    ; Восстанавливаем регистры 

    pop ds 

    pop ax 

    ret 

WaitForAnyKey ENDP 

 

; ---------------------------------------------- 

; Ожидание клавиши Enter 

; ---------------------------------------------- 

WaitForEnter PROC NEAR 

    ; Сохраняем регистры 

    push ax 

    push ds 

     

    mov ax, @DATA 

    mov ds, ax 

     

    mov byte ptr [ENTER_PRESSED], 0 ; Устанавливаем 0 

     

WaitLoop2: 

    cmp byte ptr [ENTER_PRESSED], 0 ; Сравниваем с 0 

    je WaitLoop2 ; Если 0, то продолжаем ожидать 

     

    ; Восстанавливаем регистры 

    pop ds 

    pop ax 

    ret 

WaitForEnter ENDP 

 

; ---------------------------------------------- 

; Основная программа 

; ---------------------------------------------- 

START: 

    mov ax,@DATA ; Загружаем в AX сегмент данных программы (.DATA) 

    mov ds,ax ; Устанавливаем DS на сегмент данных, чтобы работать с переменными 

    mov es,ax ; Устанавливаем ES на тот же сегмент для команд работы со строками/буферами 

 

    mov dx, OFFSET PROMPT1 ; Помещаем в DX смещение PROMPT1 

    call PrintDOS ; Вывод строки PROMPT1 

 

    mov dx, OFFSET STR1HEAD ; Помещаем в DX смещение STR1HEAD  

    call StringRead ; Считываем строку 

 

    mov al,09h ; Помещаем в AL 09h 

    call GetVector ; ES:BX = старый вектор 

    mov word ptr OLD_VEC, bx ; Сохраняем смещение  

    mov word ptr OLD_VEC+2, es ; Сохраняем сегмент 

 

    mov cx,0eh; 1 * 65535 мкс задержки 

    mov dx,0ffffh; ещё 65535 мкс задержки 

    mov ah,86h; функция "ждать" 

    int 15h; вызов функции ожидания 

 

 

    push ds ; Сохраняем значение DS 

    mov dx, OFFSET ROUT_09 ; Помещаем в DX смещение ROUT_09 

    mov ax, SEG ROUT_09 ; Помещаем в AX сегмент, где находится ROUT_09 

    mov ds, ax ; Помещаем в DS AX 

    mov ah,25h ; Помещаем в AH 25h (код команды для установки нового вектора прерывания) 

    mov al,09h ; Помещаем в AL 09h (код прерывания, которое хотим заменить) 

    int 21h ; Добавляем новый обработчик по адресу DS:DX 

    pop ds ; Восстанавливаем значение DS 

 

    ; Ожидание любой клавиши 

    mov dx, OFFSET WAITMSG ; Помещаем в DX смещение WAITMSG 

    call PrintDOS ; Выводим строку WAITMSG 

    call WaitForAnyKey 

 

    ; Проверяем, была ли нажата клавиша Enter 

    mov ax, @DATA 

    mov ds, ax 

    cmp byte ptr [ENTER_PRESSED], 1 

    je EXIT_PROGRAM  ; Если нажат Enter, обрабатываем и сразу выходим 

 

    ; Ждем именно Enter для завершения 

    mov dx, OFFSET WAITMSG2 

    call PrintDOS 

    call WaitForEnter 

    jmp EXIT_PROGRAM 

 

 

EXIT_PROGRAM: 

 

    ; --- Завершение --- 

    mov ah,4Ch 

    int 21h 

 

END START 