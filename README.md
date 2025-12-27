# LC-3 Assembly Language Projects

## Overview

This repository contains a collection of assembly language programs written for the LC-3 (Little Computer 3) architecture. These projects were developed to gain a deeper understanding of low-level programming, computer architecture, and the fundamental operations of a CPU.

## Projects

This collection includes the following programs:

### 1. Large Number Addition (`LargeNumberAddition.asm`)

This program adds two large numbers, each with up to 10,000 digits. Since the numbers are too large to fit into a single register, they are stored as arrays of digits in memory. The addition is performed digit by digit, from right to left, with carry handling, similar to how it's done by hand.

### 2. Range Printer (`RangePrinter.asm`)

This program takes two integer bounds (a lower and an upper bound) as input and prints all the numbers in that inclusive range. It involves parsing multi-digit decimal numbers from user input, converting them to their binary representation for processing, and then converting them back to ASCII for printing.

### 3. Stack Demonstration (`Stack.asm`)

This program implements a basic stack data structure (LIFO - Last-In, First-Out). It includes `PUSH` and `POP` operations. The main program demonstrates the stack's functionality by pushing three characters from user input onto the stack and then popping them, which prints them in reverse order.

## Learning Outcomes

Working on these projects provides insights into the low-level programming. The key learning outcomes include:

*   **Understanding of Computer Architecture:** Gaining a practical understanding of how a CPU works at a low level, including the role of registers, memory, and the instruction set architecture (ISA).
*   **Memory Management:** Learning how to directly manage memory, including allocating space for data, using pointers, and performing address arithmetic.
*   **Data Representation:** Understanding how data, such as integers and characters, is represented in binary and how to convert between different representations (e.g., ASCII to integer).
*   **Algorithm Implementation:** Implementing algorithms and data structures from scratch, such as multi-digit addition and stacks, which are often taken for granted in high-level languages.
*   **Bridging High-Level and Low-Level Concepts:** Seeing firsthand how high-level programming constructs (like loops, functions, and data structures) are implemented at the assembly level.

These projects demonstrate a solid foundation in computer science principles and a strong aptitude for problem-solving in a low-level environment.

## How to Run the Programs

To run these programs, you will need an LC-3 simulator, such as `LC3Edit` or the command-line `lc3-as` and `lc3-sim`.

1.  **Assemble the code:**
    ```bash
    lc3-as YourProgram.asm
    ```
2.  **Run the assembled object file in the simulator:**
    ```bash
    lc3-sim YourProgram.obj
    ```
