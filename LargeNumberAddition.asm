; Description:
; This program adds two large numbers, each with up to 10,000 digits.
; The numbers are read as strings of digits, stored in memory as arrays of single-digit numbers,
; and then added digit by digit, from right to left, handling carries.
; The result is then printed to the console.
;
; The program uses the LC-3 instruction set.

.ORIG x3000

    ; Main program logic
    
    ; --- Load First Number ---
    LEA R1, FD              ; R1 = Address of the first number array (FD)
    ST  R1, FD_START        ; Store the starting address of FD
    LEA R2, FD_PTR          ; R2 = Address to store the end pointer of FD
    LEA R3, FD_LEN          ; R3 = Address to store the length of FD
    JSR GET_DIGIT           ; Call subroutine to get the first number from the user

    ; --- Load Second Number ---
    LEA R1, FD              ; Start with the base address of FD
    LD  R2, CONST_10K       ; Load the offset to get to the second number array (SD)
    ADD R1, R1, R2          ; R1 = Address of the second number array (SD)
    
    ST  R1, SD_START        ; Store the starting address of SD
    LEA R2, SD_PTR          ; R2 = Address to store the end pointer of SD
    LEA R3, SD_LEN          ; R3 = Address to store the length of SD
    JSR GET_DIGIT           ; Call subroutine to get the second number from the user
    
    ; --- Remove Leading Zeros ---
    LD  R6, FD_START        ; R6 = Starting address of FD
    LD  R5, FD_LEN          ; R5 = Length of FD
    JSR RM_LDNG_0           ; Remove leading zeros from the first number
    ST  R6, FD_START        ; Update the starting address of FD
    ST  R5, FD_LEN          ; Update the length of FD
    
    LD  R6, SD_START        ; R6 = Starting address of SD
    LD  R5, SD_LEN          ; R5 = Length of SD
    JSR RM_LDNG_0           ; Remove leading zeros from the second number
    ST  R6, SD_START        ; Update the starting address of SD
    ST  R5, SD_LEN          ; Update the length of SD
    
    ; --- Addition ---
    JSR MAKE_FD_GREATER     ; Ensure that the first number (FD) is longer or equal in length to the second (SD)
    
    LEA R0, FD              ; R0 = Base address of FD
    LD  R1, CONST_10K
    ADD R0, R0, R1          ; R0 -> SD
    ADD R0, R0, R1          ; R0 -> RD (Result Array)
    ST  R0, RD_START        ; Store the starting address of the result array (RD)
    ST  R0, RD_PTR          ; Initialize the result pointer
    
    JSR ADD_FD_SD           ; Add the two numbers for the length of the shorter number. R3 holds the carry.
    
    LD  R0, FD_LEN
    LD  R6, SD_LEN
    NOT R6, R6
    ADD R6, R6, #1
    ADD R0, R0, R6          ; R0 = len(FD) - len(SD)
    BRnz #1                 ; Skip if len(FD) <= len(SD)
    JSR FINISH_ADD          ; Complete the addition for the remaining digits of the longer number
    
    ; --- Handle Final Carry ---
    ADD R3, R3, #0          ; Check if there is a carry left over from the last addition
    BRz #4                  ; If no carry, skip
    LD  R6, RD_PTR          ; Load the result pointer
    STR R3, R6, #0          ; Store the carry as the most significant digit of the result
    ADD R6, R6, #1          ; Increment the result pointer

    ST  R6, RD_PTR
    
    ; --- Print Result ---
    JSR PRINT_RD            ; Print the result stored in the RD array
    
    HALT                    ; End of program

; Subroutine: PRINT_RD
; Description: Prints the result of the addition stored in the RD array.
PRINT_RD    LD  R6, RD_PTR      ; R6 = Pointer to the end of the result array
            LD  R5, RD_START    ; R5 = Pointer to the start of the result array
            NOT R5, R5
            ADD R5, R5, #1      ; R5 = -RD_START
            LD  R4, CONST_48    ; R4 = ASCII offset for digits
            
    ITER_RD ADD R6, R6, #-1     ; Decrement pointer to get the next digit (printing from MSB to LSB)
            LDR R0, R6, #0      ; Load the digit
            ADD R0, R4, R0      ; Convert to ASCII character
            PUTC                ; Print the character
            
            ADD R2, R6, R5      ; Check if we have printed all digits
            BRp ITER_RD         ; If not, loop
            
            LD R0, CONST_10     ; Load newline character
            PUTC                ; Print newline
            RET

; Subroutine: FINISH_ADD
; Description: Continues the addition for the remaining digits of the longer number (FD),
;              propagating the carry.
FINISH_ADD  LD  R6, RD_PTR      ; R6 = Next free location for the result
            LD  R5, FD_PTR      ; R5 = Pointer to the end of the longer number (FD)
            LD  R4, FD_START    ; R4 = Start of the longer number
            NOT R4, R4
            ADD R4, R4, #1      ; R4 = -FD_START
            
    ITER_FD ADD R5, R5, #-1     ; Decrement FD pointer to get the next digit
            
            LDR R0, R5, #0      ; Load the next digit from FD
            ADD R0, R3, R0      ; Add the carry from the previous addition
            AND R3, R3, #0      ; Clear the carry
            
            ADD R2, R0, #-10    ; Check if the result is >= 10
            BRn #2              ; If not, no new carry
            
            ADD R0, R2, #0      ; R0 = result - 10 (the last digit of the sum)
            ADD R3, R3, #1      ; Set the carry for the next addition
            
            STR R0, R6, #0      ; Store the resulting digit
            ADD R6, R6, #1      ; Increment the result pointer
            ADD R2, R5, R4      ; Check if we have processed all digits of FD
            BRp ITER_FD
            
            ST R6, RD_PTR       ; Update the result pointer
            RET

; Subroutine: ADD_FD_SD
; Description: Adds the two numbers (FD and SD) for the length of the shorter number.
ADD_FD_SD   ST  R7, MAIN_PTR    ; Save R7 (return address)
            
            LD  R7, RD_PTR      ; R7 = Result pointer
            LD  R6, FD_PTR      ; R6 = FD pointer
            LD  R5, SD_PTR      ; R5 = SD pointer
            LD  R4, SD_LEN      ; R4 = Length of the shorter number
            AND R3, R3, #0      ; R3 = carry, initialized to 0
            
    ITER_SD ADD R6, R6, #-1     ; Decrement FD pointer
            ADD R5, R5, #-1     ; Decrement SD pointer
            
            LDR R1, R6, #0      ; Load digit from FD
            LDR R2, R5, #0      ; Load digit from SD
            
            ADD R0, R2, R1      ; Add the two digits
            ADD R0, R3, R0      ; Add the carry
            AND R3, R3, #0      ; Reset the carry
            
            ADD R2, R0, #-10    ; Check if the sum is >= 10
            BRn #2              ; If not, no carry
            ADD R0, R2, #0      ; R0 = sum - 10
            ADD R3, R3, #1      ; Set carry to 1
            
            STR R0, R7, #0      ; Store the result digit
            ADD R7, R7, #1      ; Increment result pointer
            ADD R4, R4, #-1     ; Decrement loop counter
            BRp ITER_SD
            
            ST R7, RD_PTR       ; Update result pointer
            ST R6, FD_PTR       ; Update FD pointer
            ST R5, SD_PTR       ; Update SD pointer
            LD R7, MAIN_PTR     ; Restore R7
            RET

MAIN_PTR    .FILL #0

; Subroutine: MAKE_FD_GREATER
; Description: Ensures that the first number (FD) is longer or equal in length to the second (SD).
;              If not, it swaps the pointers and lengths of FD and SD.
MAKE_FD_GREATER 
            LD  R0, FD_LEN      ; R0 = length of FD
            LD  R1, SD_LEN      ; R1 = length of SD
            
            NOT R1, R1
            ADD R1, R1, #1
            
            ADD R3, R0, R1      ; R3 = len(FD) - len(SD)
            BRzp #12            ; If len(FD) >= len(SD), skip swapping
            
            ; Swap lengths
            NOT R1, R1
            ADD R1, R1, #1
            ST  R0, SD_LEN      ; SD_LEN = FD_LEN
            ST  R1, FD_LEN      ; FD_LEN = SD_LEN
            
            ; Swap array start pointers
            LD  R0, FD_START
            LD  R1, SD_START
            ST  R0, SD_START
            ST  R1, FD_START
            
            ; Swap array end pointers
            LD  R0, FD_PTR
            LD  R1, SD_PTR
            ST  R0, SD_PTR
            ST  R1, FD_PTR
            RET

; Subroutine: RM_LDNG_0
; Description: Removes leading zeros from a number.
; Expects:
;   R6 -> Array Start
;   R5 -> Array Length
RM_LDNG_0   LDR R0, R6, #0      ; Load the first digit
            BRnp EXIT_RM        ; If not zero, exit
            ADD R4, R5, #-1     ; Check if the length of the array is 1
            BRz EXIT_RM         ; If so, exit (don't remove the only digit if it's 0)
            
    WHILE_0 ADD R6, R6, #1      ; Move the start of the array to the right
            ADD R5, R5, #-1     ; Shorten the length
            ADD R4, R5, #-1     ; Exit if length becomes 1
            BRz EXIT_RM
            
            LDR R0, R6, #0      ; Load the next digit
            BRz WHILE_0         ; If it's zero, continue
            
    EXIT_RM RET

; Subroutine: GET_DIGIT
; Description: Reads a number from the user as a string of digits and stores it in memory.
; Expects:
;   R1 -> Starting address of the array to store the digits
;   R2 -> Address to store the pointer to the end of the array
;   R3 -> Address to store the number of digits
GET_DIGIT   LD  R4, CONST_NEG_48 ; R4 = -48 (ASCII '0' is 48)
            AND R5, R5, #0      ; R5 = digit counter, initialized to 0
            
    LOOP    GETC                ; Read a character
            PUTC                ; Echo the character to the console
            ADD R0, R0, R4      ; Convert from ASCII to integer (e.g., '0' (48) - 48 = 0)
            BRn FINISH          ; If the result is negative, it's not a digit (e.g., space or newline)
            
            STR R0, R1, #0      ; Store the digit in memory
            ADD R5, R5, #1      ; Increment digit count
            ADD R1, R1, #1      ; Increment memory pointer
            BR LOOP
        
    FINISH  STR R1, R2, #0      ; Store the end pointer of the array
            STR R5, R3, #0      ; Store the length of the number
            RET

; --- Constants and Variables ---
CONST_10K       .FILL #10000
CONST_48        .FILL #48
CONST_10        .FILL #10
CONST_NEG_48    .FILL #-48

; Pointers and lengths for the numbers
FD_START    .FILL #0
SD_START    .FILL #0
FD_PTR      .FILL #0
SD_PTR      .FILL #0
FD_LEN      .FILL #0
SD_LEN      .FILL #0

RD_START    .FILL #0
RD_PTR      .FILL #0

; Memory allocation for the numbers
FD  .BLKW #10000  ; First number (First Digit array)
SD  .BLKW #10000  ; Second number (Second Digit array)
RD  .BLKW #10001  ; Result (Result Digit array, +1 for potential carry)
.END