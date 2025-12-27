; Description:
; This program reads two integer bounds (a lower and an upper bound) from the standard input.
; It then prints all the numbers in the inclusive range between these two bounds.
; The program manually parses multi-digit decimal input, converts integers to their ASCII representation for printing,
; and prints them digit by digit using memory buffers and pointer arithmetic.
;
; The program is written for the LC-3 architecture.

.ORIG x3000

    ; --- Main Program Logic ---

    ; Get the lower bound from the user
    AND R3, R3, #0
    JSR GET_INPUT
    ADD R1, R3, #0      ; R1 = Lower Bound

    ; Get the upper bound from the user
    AND R3, R3, #0
    JSR GET_INPUT
    ADD R2, R3, #0      ; R2 = Upper Bound

    ; For the loop condition, we need -UPB. So, R2 = -R2
    NOT R2, R2
    ADD R2, R2, #1

    ; Print the numbers in the specified range
    JSR PRINT_DIGITS

    HALT                ; End of the program

; Subroutine: PRINT_DIGITS
; Description: Iterates from the lower bound to the upper bound and prints each number.
PRINT_DIGITS
    ST R7, PTR_TO_MAIN  ; Save the return address to main

    ADD R0, R1, R2      ; Check if Lower Bound > Upper Bound. If so, loop is skipped.
    BRp SKIP_LOOP
    ADD R0, R1, R2      ; Check if Lower Bound == Upper Bound
    BRz SKIP_LOOP       ; If they are equal, we still need to print one number, so we jump to a special case

FOR_EVERY_DIGIT
    LEA R6, DIGITS      ; R6 = starting address of the digit buffer
    ST R6, PTR_DIGITS   ; Store the pointer to the digit buffer

    ADD R3, R1, #0      ; R3 = current number to print
    JSR PRINT_R1        ; Print the number in R1

    ; Print a space after the number
    LD R0, CONST_32
    PUTC

    ADD R1, R1, #1      ; Increment the number
    ADD R0, R1, R2      ; Check if we have reached the upper bound
    BRn FOR_EVERY_DIGIT ; If R1 <= UPB, continue loop

SKIP_LOOP
    ; This part handles the case where LWB >= UPB, and prints the last number.
    LEA R6, DIGITS
    ST R6, PTR_DIGITS
    ADD R3, R1, #0
    JSR PRINT_R1

    ; Print a newline character after the last number
    AND R0, R0, #0
    ADD R0, R0, #10
    PUTC

    LD R7, PTR_TO_MAIN  ; Restore the return address
    RET

; Subroutine: PRINT_R1
; Description: Prints the decimal representation of the number in R3.
; It extracts digits by repeatedly dividing by 10 and stores them in a buffer,
; then prints them from the buffer.
PRINT_R1
    AND R4, R4, #0      ; R4 will count the number of digits

WHILE_R0_NOT_0
    ADD R4, R4, #1      ; Increment digit count
    ADD R3, R3, #-10    ; R3 = R3 - 10
    BRzp WHILE_R0_NOT_0 ; Loop until R3 < 10

    ADD R4, R4, #-1     ; Correct the digit count
    ADD R3, R3, #10     ; Get the remainder (the last digit)

    ; Store the digit in memory
    LD R6, PTR_DIGITS
    STR R3, R6, #0
    
    ; Increase the pointer for the next digit
    ADD R6, R6, #1
    ST R6, PTR_DIGITS
    
    ADD R3, R4, #0      ; R3 = remaining number to process
    BRp PRINT_R1        ; If there are more digits, recurse

    ; --- Print digits from memory ---
    LD R3, CONST_48     ; R3 = ASCII offset for '0'
    
    LEA R5, DIGITS      ; R5 = starting address of the digit buffer
    NOT R5, R5
    ADD R5, R5, #1      ; R5 = -DIGITS

WHILE_PTR_IN_BOUNDS
    ADD R6, R6, #-1     ; Decrement pointer to get the next digit
    LDR R0, R6, #0      ; Load digit from memory
    ADD R0, R3, R0      ; Convert digit to ASCII
    PUTC                ; Print the character
    ADD R4, R6, R5      ; Loop while pointer is within bounds
    BRp WHILE_PTR_IN_BOUNDS
    RET

; --- Data for PRINT_R1 ---
DIGITS      .BLKW #6    ; Buffer to store up to 6 digits of a number
PTR_DIGITS  .BLKW #1

; Subroutine: GET_INPUT
; Description: Reads a multi-digit decimal number from the input and returns it in R3.
GET_INPUT ; R3 will hold the full input number

GET_CHAR_LOOP
    GETC        ; R0 = next character from input
    PUTC    ; Echo the character to the console

    ; Check if the input is a space
    LD R4, NEG_32
    ADD R4, R4, R0
    BRz RETURN_GET_INPUT

    ; Check if the input is a newline
    LD R4, NEG_10
    ADD R4, R4, R0
    BRz RETURN_GET_INPUT

    ; Multiply R3 by 10
    ; This is done by R3 * 10 = R3 * (8 + 2) = (R3 * 8) + (R3 * 2)
    AND R4, R4, #0
    ADD R4, R3, R3      ; R4 = R3 * 2
    ADD R4, R4, R4      ; R4 = R3 * 4
    ADD R4, R4, R4      ; R4 = R3 * 8
    
    ADD R3, R3, R3      ; R3 = R3 * 2
    ADD R3, R4, R3      ; R3 = (R3 * 8) + (R3 * 2) = R3 * 10
    
    ; Convert ASCII character to digit
    LD R4, NEG_48
    ADD R4, R4, R0      ; R4 = ASCII - '0'
    ADD R3, R3, R4      ; Add the new digit to the number
    BRnzp GET_CHAR_LOOP

RETURN_GET_INPUT
    RET

; --- Constants and Variables ---
PTR_TO_MAIN .BLKW #1
NEG_32      .FILL #-32
NEG_10      .FILL #-10
NEG_48      .FILL #-48
CONST_32    .FILL #32
CONST_48    .FILL #48
.END