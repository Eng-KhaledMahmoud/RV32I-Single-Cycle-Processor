# RV32I Single-Cycle Processor

A 32-bit RISC-V RV32I Single-Cycle Processor implemented in Verilog. The project focuses on designing and verifying a processor capable of executing 23 instructions, with each instruction completed within a single clock cycle.

## Project Overview
This project implements a simplified RISC-V processor based on the RV32I instruction set architecture (ISA).
The processor follows a single-cycle design, where instruction execution is completed within one clock cycle. The implementation covers the main stages of instruction execution, including instruction fetching, decoding, execution, memory access, and write-back.
The project was developed to apply computer architecture concepts and gain practical experience in digital design using Verilog HDL.

## Key Features
- 32-bit RISC-V RV32I architecture.
- Single-cycle processor implementation.
- Support for 23 instructions.
- Verilog-based hardware description.
- Modular source-code organization.
- Dedicated testbenches for instruction-level and program-level verification.
- Simulation and verification using Questa.

## Processor Architecture
The processor follows the single-cycle execution model, in which each instruction completes its execution within one clock cycle.

The main stages of instruction execution are:
1. **Instruction Fetch (IF):** Retrieves the instruction from instruction memory.
2. **Instruction Decode (ID):** Decodes the instruction and reads the required registers.
3. **Execute (EX):** Performs arithmetic or logical operations and calculates memory addresses.
4. **Memory Access (MEM):** Handles data memory read and write operations when required.
5. **Write Back (WB):** Writes the execution or memory result back to the register file.

## Datapath Diagram

The following diagram illustrates the processor's datapath, showing the main
components and how data flows between them during instruction execution.

![RV32I Single-Cycle Processor Datapath](Documents/Data_Path.jpg)

## Verification and Testing
The processor was tested using dedicated Verilog testbenches to verify both individual instruction execution and complete programs.

### 1. Instruction-Level Testing
- All 23 supported instructions were tested.
- Total simulation: 52 clock cycles.
- Result: **0 errors**.

### 2. Program-Level Testing
The processor was tested using several programs to verify its ability to execute instruction sequences:
- Sum Calculation
- Fibonacci Sequence
- Bubble Sort
- Multiplication

**Simulation Results:**
- Total simulation: 323 clock cycles.
- Result: **0 errors**.

These tests demonstrate the processor's functionality across individual instructions and complete program execution.

## Tools & Technologies
- **Verilog HDL:** Hardware description and processor implementation.
- **Questa:** RTL simulation and verification.
- **RISC-V RV32I ISA:** Instruction set architecture.
**Project Status:** Completed

**Implementation Language:** Verilog HDL
