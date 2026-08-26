; cryptography.asm
; Runs on any Cortex M
; Basic XOR encryption and decryption functions for cryptography.
; Capt Steven Beyer
; July 23 2020
; Updated by Stan Baek
; June 03 2021
;
;Simplified BSD License (FreeBSD License)
;Copyright (c) 2020, Steven Beyer, All rights reserved.
;
;Redistribution and use in source and binary forms, with or without modification,
;are permitted provided that the following conditions are met:
;
;1. Redistributions of source code must retain the above copyright notice,
;   this list of conditions and the following disclaimer.
;2. Redistributions in binary form must reproduce the above copyright notice,
;   this list of conditions and the following disclaimer in the documentation
;   and/or other materials provided with the distribution.
;
;THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
;AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
;IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
;ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS BE
;LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
;DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
;LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED
;AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
;OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE
;USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
;
;The views and conclusions contained in the software and documentation are
;those of the authors and should not be interpreted as representing official
;policies, either expressed or implied, of the FreeBSD Project.


       .thumb
       .text
       .align 2
       .global Encrypt
       .global Decrypt
       .global XOR_bytes

EOM    .byte  '#'


;------------ Encrypt ------------
; This subroutine takes the address of a plain text message and a key,
;   then encrypts the message by performing an XOR operation.
;   The encrypted result is stored at the specified memory location.
;   The encryption stops when EOM is encountered.
;
; Inputs:
;   R0 - Address of the plain text message
;   R1 - Key for XOR encryption
;   R2 - Address to store the encrypted message
;
; Return:
;   None
Encrypt:   .asmfunc
; ============ Add your code and comments below ===================

    ; Use EOM defined at line 44 for '#'
    PUSH {R4-R10, LR}

    MOV R8, R0; Saving the address at R0 into R8 so isn't lost in XOR func
    MOV R9, R1; Saving the XOR key
    MOV R5, R2 ; XOR-Bytes can modify R0-R3 so putting the address to store encrypted message into R5


    LDRB R7, EOM; Loading EOM Byte into R7

;BEGINING OF LOOP
ENCRYPT_LOOP: ; Label to get back to the top of the loop
 LDRB R3, [R8]  ;Loading one Byte of the OG WORD at the address stored in R8 temporarily putting in R3


 MOV R4, R3 ; R0-R3 can be modified so storing the byte in temp register R4 so it can't be messed with
 MOV R0, R3; Putting byte in R0 b/c R0 is first arguement of XOR
 MOV R1, R9; putting the key into R1



    ; You must use the XOR_bytes function for exclusive or!
    BL XOR_bytes        ; XOR_Bytes - return value will go into R0
    STRB R0, [R5] ; Storing the encrypted byte

; Checking to see if reached end of word

 CMP R0, R7   ; Comparing the value stored in R4 temporarily to see if it is a pound.
 BEQ ENCRYPT_DONE ; If the character is a pound will jump to the end of the encryption portion




 ; moving to the next byte by incrementing by one
 ADD R5, R5, #1
 ADD R8, R8, #1

 B ENCRYPT_LOOP ; Going back to the top of the loop

ENCRYPT_DONE: ; Label to jump to the end of the encryption portion, used in line 81


 POP {R4-R10, PC}
; =============== End of your code ================================
    .endasmfunc


;------------ Decrypt ------------
; This subroutine takes the address of an encrypted message and a key,
;   then decrypts the message by performing an XOR operation.
;   The decrypted result is stored at the specified memory location.
;   The decryption stops when the EOM is encountered.
;
; Inputs:
;   R0 - Address of the encrypted message
;   R1 - Key for XOR decryption
;   R2 - Address to store the decrypted message
;
; Return:
;   None
Decrypt:    .asmfunc
; ============ Add your code and comments below ===================

    ; Use EOM defined at line 44 for '#'

    PUSH {R4-R10, LR}
    ; Loading addresses into registers
    MOV R8, R0; Saving the address of the encrypted message at R0 into R8 so isn't lost in XOR func
    MOV R9, R1; Saving the XOR key
    MOV R5, R2 ; Saving the address of the decrypted message at R2 into R5 so isn't lost in XOR func


    LDRB R7, EOM; Loading EOM Byte into R7

    ;BEGINING OF LOOP
DECRYPT_LOOP: ; Label to get back to the top of the loop
 LDRB R3, [R8]  ;Loading one Byte of the encrypted word at the address stored in R8 temporarily putting in R3




    MOV R4, R3 ; Storing byte loaded into R3 so isn't lost in XOR func

    ; Loading registers so XOR func can be used
    MOV R0, R3 ; Putting byte in R0 b/c R0 is first arguement of XOR
    MOV R1, R9 ; putting the key into R1


    ; You must use the XOR_bytes function for exclusive or!
    BL XOR_bytes        ; XOR_Bytes
    STRB R0, [R5] ; Storing the decrypted byte

; Checking to see if reached end of word

    CMP R0, R7   ; Comparing the value stored in R4 temporarily to see if it is a pound.
    BEQ DECRYPT_DONE ; If the character is a pound will jump to the end of the encryption portion



    ; moving to the next byte by incrementing by one
    ADD R5, R5, #1
    ADD R8, R8, #1

    B DECRYPT_LOOP ; Going back to the top of the loop

DECRYPT_DONE: ; Label to jump to the end of the encryption portion, used in line 81

    POP {R4-R10, PC}



; =============== End of your code ================================
    .endasmfunc
    .end
