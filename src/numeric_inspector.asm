            

MULTIPLIER equ 3             

section .data
    byte_value    db 0x2A                  
    word_value    dw 0x1234                
    dword_value   dd 0x12345678           
    qword_value   dq 0x1122334455667788    
    first_number  dq 125                   
    second_number dq 8                     
    signed_number dq -37                   


section .bss
    stored_byte   resq 1        ; resq 1 = reserve 1 quadword (8 bytes)
    stored_word   resq 1
    stored_dword  resq 1
    stored_qword  resq 1
    stored_first  resq 1
    stored_second resq 1

section .text
global main

main:
    mov rbp, rsp    

    
    movzx rax, byte [byte_value]    ; zero-extend 8 bits to 64 bits
    movzx rbx, word [word_value]    ; zero-extend 16 bits to 64 bits
    mov   ecx, [dword_value]        ; writing to ECX automatically clears upper 32 bits of RCX
    mov   rdx, [qword_value]        ; full 64-bit load
    mov   r8,  [first_number]
    mov   r9,  [second_number]

    
    mov [stored_byte],   rax
    mov [stored_word],   rbx
    mov [stored_dword],  rcx
    mov [stored_qword],  rdx
    mov [stored_first],  r8
    mov [stored_second], r9

 

    xor rax, rax                
    ret
