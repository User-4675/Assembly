; Description:
; This program demonstrates the basic functionality of a stack data structure (LIFO - Last-In, First-Out).
; It initializes a stack in memory, pushes three characters (read from standard input) onto the stack,
; and then pops them off the stack, printing them to the console.
; The characters will be printed in the reverse order of their input, illustrating the LIFO principle.
;
; The program is written for the LC-3 architecture.

.ORIG x3000

    ; --- Main Program Logic ---
    JSR INIT_STACK          ; Initialize the stack

    ; --- Push three characters onto the stack ---
    LD  R1, Cnst_N_48       ; Load -48 for ASCII to integer conversion

    GETC                    ; Read a character
    PUTC                    ; Echo it to the console
    ADD R0, R0, R1          ; Convert from ASCII to integer
    JSR PUSH                ; Push the value onto the stack

    GETC
    PUTC
    ADD R0, R0, R1
    JSR PUSH

    GETC
    PUTC
    ADD R0, R0, R1
    JSR PUSH

    ; --- Pop three characters from the stack and print them ---
    JSR POP
    JSR POP
    JSR POP

    HALT                    ; End of the program

; Subroutine: POP
; Description: Pops a value from the top of the stack and prints it to the console.
POP     ST  R1, Save_R1       ; Save R1 because it will be used
        LD  R1, Cnst_48       ; Load 48 for integer to ASCII conversion

        LD  R0, StackPtr      ; Load the stack pointer
        ADD R0, R0, #-1       ; Decrement the stack pointer to point to the top element
        ST  R0, StackPtr      ; Store the updated stack pointer

        LDI R0, StackPtr      ; Load the value from the top of the stack
        ADD R0, R1, R0        ; Convert the value to its ASCII character representation
        PUTC                  ; Print the character

        LD  R1, Save_R1       ; Restore R1
        RET

; Subroutine: PUSH
; Description: Pushes the value in R0 onto the top of the stack.
PUSH    ST  R1, Save_R1       ; Save R1

        STI R0, StackPtr      ; Store the value in R0 at the memory location pointed to by StackPtr
        LD  R1, StackPtr      ; Load the stack pointer
        ADD R1, R1, #1        ; Increment the stack pointer to the next free spot
        ST  R1, StackPtr      ; Store the updated stack pointer

        LD  R1, StackLen      ; Load the stack length
        ADD R1, R1, #1        ; Increment the stack length
        ST  R1, StackLen      ; Store the updated stack length

        LD  R1, Save_R1       ; Restore R1
        RET

Save_R1 .FILL #0

; Subroutine: INIT_STACK
; Description: Initializes the stack by setting the stack pointer to the start of the stack memory area.
INIT_STACK  LEA R0, Stack       ; R0 = Address of the start of the stack memory
            ST  R0, StackPtr    ; Set the stack pointer to this address
            RET

; --- Constants and Variables ---
Cnst_N_48   .FILL #-48          ; Constant for converting ASCII to integer ('0' is ASCII 48)
Cnst_48     .FILL #48           ; Constant for converting integer to ASCII

StackLen    .FILL #0            ; Variable to store the number of elements in the stack
StackPtr    .FILL #0            ; Pointer to the top of the stack
Stack       .BLKW #10           ; 10 words of memory reserved for the stack
.END