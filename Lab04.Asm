; t = 17мс
; Ain = 509h
; Aout = 508h
; U0 = 80h
; deltaU = 04h
; SR = 1,6
; RS = 4
; Rc = 11
; N = 30

.686
include /masm32/include/io.asm

.data
U0 db 80h
deltaU db 04h
N dw 30
SR db 01000010b
RS db 00001000b
RC dw 0000100000000000b
arrayIn db 30 dup(0) ;Массив n = 30
arrayOut dw 30 dup(0) ;Массив n = 30
portIn dw 509h
portOut dw 508h

.code
start:
xor esi, esi
xor edi, edi
xor ecx, ecx ; ОЧИСТКА
xor eax, eax
xor edx, edx
xor ebx, ebx
mov ah, U0 ; УСРР

    mov dx, portOut
    ;out ax, dx ;предварительный вывод в 508h
    
mov si, 0
mov di, 0
mov cx, N
    L1:
        wait_rc: ;Ожидание rc
        mov dx, portIn
        ;in ax, dx ;ввод 509h
        or ax, RC ;FAKE
        test ax, RC
        jz wait_rc
    test cx, 1 ; ЧЕТНОСТЬ iter
    jnz odd_cx
        even_cx: ; ЧЕТ
        or al, RS
        mov dl, SR
        not dl
        and al, dl
        jmp continue
        odd_cx: ; НЕЧЕТ
        or al, SR
        mov dl, RS
        not dl
        and al, dl
    continue:
    mov dx, portOut
    ;out dx, ax ;вывод в 508h
    call DELAY
    mov bx, ax
    mov dx, portIn
    ;in al, dx ;ввод 509h
    mov [arrayOut + esi], bx
    mov [arrayIn + edi], al
    add si, 2
    add di, 1
    add ah, deltaU
    loop L1  
        
        ;2,6 ггц = 2600000000 гц
        ;1 такт = 0,4 нс
        ;17 мс = 17000000нс
        ;42 500 000 тактов
        jmp endL
        DELAY proc
            mov bx, 1561 ;=4
        outer_loop:
                mov dx, 938 ;=4
                inner_loop:
                nop ;=3
                nop ;=3
                nop ;=3
                nop ;=3
                dec dx ;=2
                jnz inner_loop ;=15
        dec bx ;=2
        jnz outer_loop ;=15
        
        mov bx, 243 ;=4
            addl:
            nop ;=3
            dec bx ;=2
            jnz addl ;=15
        nop ;=3
        nop ;=3
        nop ;=3
        ret ;=20
        DELAY endp
endL:
inkey
exit
end start