extern readTextFile, terminate, writeImageFile, readImageFile, printStrLn
section .data
    max_length_text equ 1024
    max_length_image equ 409600
    errMsgWrite      db "Erro, devem ser inseridos 3 argumentos válidos"
section .bss
    buffer_texto: resb max_length_text
    buffer_imagem: resb max_length_image
section .text
    global _start

_start:
  cmp byte [rsp] , 5
  jne _erro
  mov r9 , [rsp + 16]
  mov rdi, [rsp + 24]       ; address of the txt filename
  mov rsi, [rsp + 32]       ; address of the bmp filename
  mov rbp, [rsp + 40]
  
  ; rdi contains the txt filename
  ; rsi contains the bmp filename
  push rsi                  ; push bmp filename onto stack
  mov rsi, buffer_texto     ; set rsi to text buffer for the call
  push rsi                  ; push address of the buffer onto the stack
  call readTextFile         ; may clobber rdi
  pop rsi 
  pop rdi 
  push rsi 
  push rax
  mov rsi, buffer_imagem    ; set rsi to image buffer
  push rsi                  ; save image buffer address on the stack
  call readImageFile        ; read image into buffer
  pop rsi                   ; restore image buffer address into rsi
  pop rdx                   ; get number of bytes read into rdx
  xor rcx, rcx
  mov ecx, dword [rsi + 10] ; set ecx to the offset
  pop rdi                   ; restore text buffer address into rdi
  push rax                  ; push number of bytes read from file
  push rsi                  ; push image buffer address
  cmp byte [r9] , 0x73      ; check if first argument is 's'
  jne _r                        
_s:  
  call modificarImagemS     
_continuar:  
  pop rsi                   ; rsi = address of modified image
  pop rdx                   ; rdx = number of bytes read from file
  mov rdi, rbp              ; rdi = output image filename
  call writeImageFile
  call terminate
_r: 
  cmp byte [r9], 0x72       ; check if first argument is 'r'
  jne _erro
  mov r9, [rsi + 2]         ; r9 = image size
  call modificarImagem_r
  jmp _continuar
_erro:
  mov rdi, errMsgWrite
  call printStrLn
  call terminate



; Purpose: function that embeds a message into an image
; Input:
;    rdx - number of bytes of the string
;    rdi - address of the string
;    rsi - address of the image
;    rcx - bits offset to add to the image buffer
; Output: none
; Clobbers:
;    rdi, rsi, rdx, rcx, r9, rbx, r8

modificarImagemS:
    xor r9, r9
    xor rbx, rbx
    xor r8, r8
    add rsi, rcx                      ; advance rsi to the first pixel address
verChar:                   
    ; r9 -> message byte index
    ; bl -> bit index within the current message char
    ; r8 -> image byte index
    ; loop ends when r9 equals message length (rdx)
    
    xor bl, bl                        ; reset the bit counter
    cmp r9, rdx                       ; check if all characters were placed
    ja fim
    mov cl, [rdi + r9]                ; load one message byte into cl
colocarChar:
    cmp bl, 8                         ; check if current message byte has been processed (8 bits)
    je mudarChar
    push r8                           ; save r8 on stack
    test r8, 0x3                      ; check if image byte index is multiple of 4 (alpha channel)
    jz skipAlpha              
    pop r8                            ; restore r8
    and byte [rsi + r8- 1], 0XFE      ; clear the image byte's least significant bit
    clc                               ; clear carry flag
    shl cl, 1                         ; shift cl left to place MSB into carry
    adc byte [rsi + r8 - 1], 0        ; add carry into image byte
    inc r8                            ; increment image byte index
    inc bl                            ; increment bit counter
    jmp colocarChar                   
mudarChar:
    inc r9                            ; advance to next message byte
    jmp verChar    
skipAlpha:
    pop r8                            ; restore r8
    inc r8                            ; skip alpha or reserved byte
    jmp colocarChar    
fim:
    ret    




; Purpose: function that repeatedly embeds a message into an image
; Input:
;    rdx - number of bytes of the string
;    rdi - address of the string
;    rsi - address of the image
;    rcx - bits offset to add to the image buffer
;    r9  - image size
; Output: none
; Clobbers: 
;    rdi, rsi, rdx, rcx, rbx, r10, r9, r8

modificarImagem_r:
    xor r10, r10
    xor rbx, rbx
    xor r8, r8
    add rsi, rcx
verChar_r:                   
    ; r10 -> message byte index
    ; bl  -> bit index within the current message char
    ; r8  -> image byte index
    ; loop ends when r8 equals image size (r9)

    xor bl, bl                        ; reset bit counter
    cmp r8, r9                        ; check if all image bytes have been traversed
    je fim_r       
    cmp r10, rdx                      ; check if all message bytes have been placed
    ja verString_r                    
    mov cl, [rdi + r10]               ; load one message byte into cl
colocarChar_r:
    cmp bl, 8                         ; check if current message byte has been processed (8 bits)
    je mudarChar_r
    push r8                           ; save r8 on stack
    test r8, 0x3                      ; check if image byte index is multiple of 4 (alpha channel)
    jz skipAlpha_r             
    pop r8                            ; restore r8
    and byte [rsi + r8- 1], 0XFE      ; clear the image byte's least significant bit
    clc                               ; clear carry flag
    shl cl, 1                         ; shift cl left to place MSB into carry
    adc byte [rsi + r8 - 1], 0        ; add carry into image byte
    inc r8                            ; increment image byte index
    inc bl                            ; increment bit counter for current char
    jmp colocarChar_r
mudarChar_r:
    inc r10                           ; advance to next message byte
    jmp verChar_r    
skipAlpha_r:
    pop r8                            ; restore r8
    inc r8                            ; skip alpha or reserved byte
    jmp colocarChar_r    
verString_r:
   xor r10, r10                       ; reset message byte counter
   jmp verChar_r
fim_r:
   ret
          
          
                          
