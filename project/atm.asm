.model small
.stack 100h

.data

welcome_msg     db 13,10,"==== Welcome to ATM ====$"
enter_pin_msg   db 13,10,"Enter PIN: $"
wrong_pin_msg   db 13,10,"Incorrect PIN! Access Denied.$"

menu_msg        db 13,10,"===== ATM Menu =====",13,10,\
                "1. Check Balance",13,10,\
                "2. Withdraw",13,10,\
                "3. Deposit",13,10,\
                "4. Change PIN",13,10,\
                "5. Exit",13,10,"Choose: $"

balance_msg     db 13,10,"Your Balance = $"
egp_msg         db " EGP",13,10,"$"

withdraw_msg    db 13,10,"Enter amount to withdraw: $"
deposit_msg     db 13,10,"Enter amount to deposit: $"
invalid_msg     db 13,10,"Invalid amount!$"
notenough_msg   db 13,10,"Not enough balance!$"
successW_msg    db 13,10,"Withdraw successful!$"
successD_msg    db 13,10,"Deposit successful!$"

pinchange_msg   db 13,10,"Enter new PIN: $"

pinchanged_msg  db 13,10,"PIN changed successfully!$"

thank_msg       db 13,10,"Thank you for using our ATM!$"

input_buffer    db 6,0,6 dup(0)

pin     dw 2468
balance dw 5000

choice  dw ?
amount  dw ?

.code
start:
    mov ax, @data
    mov ds, ax

    mov dx, offset welcome_msg
    mov ah, 09h
    int 21h

    mov dx, offset enter_pin_msg
    mov ah, 09h
    int 21h

    call read_number
    mov bx, ax
    mov ax, pin

    cmp ax, bx
    je PinOK
    jmp WrongPin

PinOK:

MenuLoop:
    mov dx, offset menu_msg
    mov ah, 09h
    int 21h

    call read_number
    mov choice, ax

    cmp ax, 1
    je CheckBalance
    cmp ax, 2
    je Withdraw
    cmp ax, 3
    je Deposit
    cmp ax, 4
    je ChangePin

    cmp ax, 5
    jmp ExitProg     ; ? ?? ??????? ?? JE ??? JMP

    jmp MenuLoop

CheckBalance:
    mov dx, offset balance_msg
    mov ah, 09h
    int 21h

    mov ax, balance
    call print_number

    mov dx, offset egp_msg
    mov ah, 09h
    int 21h

    jmp MenuLoop

Withdraw:
    mov dx, offset withdraw_msg
    mov ah, 09h
    int 21h

    call read_number
    mov amount, ax

    cmp ax, 1
    jl Invalid

    mov bx, balance
    cmp ax, bx
    jg NotEnough

    sub bx, ax
    mov balance, bx

    mov dx, offset successW_msg
    mov ah, 09h
    int 21h
    jmp MenuLoop

Deposit:
    mov dx, offset deposit_msg
    mov ah, 09h
    int 21h

    call read_number
    cmp ax, 1
    jl Invalid

    add balance, ax

    mov dx, offset successD_msg
    mov ah, 09h
    int 21h

    jmp MenuLoop

Invalid:
    mov dx, offset invalid_msg
    mov ah, 09h
    int 21h
    jmp MenuLoop

NotEnough:
    mov dx, offset notenough_msg
    mov ah, 09h
    int 21h
    jmp MenuLoop

ChangePin:
    mov dx, offset pinchange_msg
    mov ah, 09h
    int 21h

    call read_number
    mov pin, ax

    mov dx, offset pinchanged_msg
    mov ah, 09h
    int 21h
    jmp MenuLoop

WrongPin:
    mov dx, offset wrong_pin_msg
    mov ah, 09h
    int 21h
    jmp ExitProg

ExitProg:
    mov dx, offset thank_msg
    mov ah, 09h
    int 21h

    mov ax, 4C00h
    int 21h


; =============================
read_number proc
    mov ah,0Ah
    mov dx, offset input_buffer
    int 21h

    xor ax, ax
    mov si, offset input_buffer+2

ReadLoop:
    mov bl, [si]
    cmp bl, 13
    je DoneRead

    sub bl, '0'
    mov bh, 0

    mov cx, ax
    mov ax, 10
    mul cx

    add ax, bx

    inc si
    jmp ReadLoop

DoneRead:
    ret
read_number endp

print_number proc
    mov bx,10
    xor cx,cx

DivLoop:
    xor dx,dx
    div bx
    push dx
    inc cx
    cmp ax,0
    jne DivLoop

PrintLoop:
    pop dx
    add dl,'0'
    mov ah,02h
    int 21h
    loop PrintLoop

    ret
print_number endp

end start

                 
