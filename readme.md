# 32-bit Iterative Signed Booth Multiplier using Verilog HDL

## Overview

This project implements an **iterative 32-bit signed Booth multiplier** using Verilog HDL.

The design uses Booth's multiplication algorithm to perform signed binary multiplication using repeated addition, subtraction, and arithmetic right-shift operations.

An FSM-based control unit manages the multiplication process over 32 iterations.

## Key Features

- 32-bit signed multiplication.
- Iterative implementation of Booth's algorithm.
- Booth encoding-based add, subtract, and no-operation selection.
- Arithmetic datapath using an ALU and shift registers.
- FSM-based control unit.
- Down counter to track multiplication iterations.
- 64-bit signed product output.

## Booth's Multiplication Algorithm

Booth's algorithm reduces the number of addition and subtraction operations required for signed binary multiplication by examining pairs of consecutive multiplier bits.

The decision is based on the two-bit combination `{Q[0], Q-1}`.

| Q[0] Q-1 | Operation |
|---|---|
| 00 | No operation |
| 01 | Add multiplicand (M) |
| 10 | Subtract multiplicand (M) |
| 11 | No operation |

After the selected arithmetic operation, an arithmetic right shift is performed on the combined registers.

The previous least significant bit of the multiplier is stored in `Q-1` and used in the next iteration.

## Architecture

The design consists of the following major components:

### 1. Arithmetic Logic Unit (ALU)

Performs the required addition and subtraction operations on the accumulator and multiplicand.

### 2. Shift Registers

Store the accumulator, multiplier, and previous multiplier bit. They support arithmetic right shifting during each iteration.

### 3. Down Counter

Tracks the number of iterations and indicates when all 32 multiplication cycles have been completed.

### 4. Finite State Machine (FSM)

Controls the overall multiplication sequence, including initialization, Booth decision logic, arithmetic operations, shifting, and completion.

## Working Principle

1. Load the multiplicand and multiplier into their respective registers.
2. Initialize the accumulator and previous multiplier bit.
3. Examine the pair `{Q[0], Q-1}` to determine the required operation.
4. Perform addition, subtraction, or no operation.
5. Apply an arithmetic right shift to the combined accumulator and multiplier registers.
6. Decrement the iteration counter.
7. Repeat the process until all 32 iterations are completed.
8. Assert the completion signal and provide the final 64-bit product.

## Simulation and Verification

The design was simulated using **AMD Vivado**.

The testbench checks the multiplier output against the expected result obtained using Verilog multiplication (`*`) as a reference model.

The verification process includes:

- Applying signed multiplicand and multiplier inputs.
- Starting the multiplication operation.
- Waiting for the completion signal.
- Comparing the DUT product with the reference product.
- Reporting PASS or FAIL based on the comparison.

## Tools and Technologies

- **Hardware Description Language:** Verilog HDL
- **Simulation Tool:** AMD Vivado
- **Design Concepts:** Booth's Algorithm, Signed Arithmetic, ALU, Shift Registers, Finite State Machine, Iterative Datapath

## Repository Structure

```text
Booth-Multiplier/
│
├── RTL/
│   └── booth_multiplier.v
│
├── Testbench/
│   └── booth_multiplier_tb.v
│
├── simulation/
│   ├── console_result.png
│   ├── waveform1.png
│   └── waveform2.png
│
└── README.md
```

## Conclusion

This project demonstrates the RTL implementation of an iterative signed Booth multiplier using Verilog HDL. It combines arithmetic datapath design, FSM-based control, shift-register operations, and signed binary multiplication.