extern readImageFile, printStr, terminate, printStrLn
section .data
    max_length_image equ 409600
    max_length_text equ 1024
    errMsgWrite      db "Erro, devem ser inseridos 2 argumentos válidos"
section .bss
    buffer_imagem: resb max_length_image
    buffer_texto: resb max_length_text
section .text
      global _start
_start:    
   cmp byte [rsp] , 3                    ; check argument count
   jne _erro     
   mov rdi, [rsp + 24]                   ; first argument in rdi
   mov rsi, buffer_imagem                ; buffer in rsi
   push rsi                              ; save buffer address on stack
   call readImageFile
   pop rsi  
   xor rcx, rcx                          ; prepare to compute first pixel address
   mov ecx, dword [rsi + 10]
   add rsi, rcx
   mov rdi, buffer_texto                 ; set rdi to the text buffer that will hold the message
   push rdi                              ; push buffer address onto stack
   call detetartxt
   pop rdi                               ; restore buffer in rdi
   call printStrLn                       ; print the string
   call terminate                        ; exit program
_erro:
   mov rdi, errMsgWrite                  ; set error message in rdi
   call printStrLn                       ; print error message
   call terminate

; Purpose: detect a message present in a bmp image
; Input :
;   rdi - text buffer
;   rsi - address of the first image pixel
; Output :
;   rax - size (length) of the text
; Clobbers :
;   rdi, rsi, rax, rbx, r9, r8
detetartxt:
; clear registers
   xor r9, r9                            
   xor r8, r8
   xor rax, rax      
bitset: 
; reset bit counter
   xor rbx, rbx
charset:
   cmp rbx, 8                             ; check if all bits have been detected
   je charCompleto
   push r8                                ; save image byte index on stack for the test
   test r8, 0x3                           ; check if image byte index is multiple of 4
   jz skipAlpha              
   pop r8                                 ; restore image byte index
   mov al, byte [rsi + r8 - 1]            ; load image byte into al
   ror al, 1                              ; rotate right to bring LSB into position
   shl ax, 1                              ; shift to place MSB into ah
   inc r8                                 ; increment image byte counter
   inc rbx                                ; increment message bit counter
   jmp charset
charCompleto:
   mov byte [rdi], ah                     ; store ah into [rdi]
   cmp byte [rdi], 0x00                   ; check if it's null (end of string)
   je fim
   inc rdi                                ; advance rdi to next char
   inc r9                                 ; increment character counter
   jmp bitset
skipAlpha:
    pop r8                                ; pop image byte index
    inc r8                                ; increment image byte index
    jmp charset
fim:
   inc r9                                 ; increment character count (length)
   mov rax, r9                            ; place length in rax
   ret                                    ; return
