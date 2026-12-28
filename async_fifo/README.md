# Project 02 — Dual-Clock Async FIFO (CDC + Gray Code, DE10-Lite)

A parameterized **asynchronous (dual-clock) FIFO** built for safe **Clock Domain Crossing (CDC)** using **Gray-code pointers** and **2-flip-flop synchronizers** (Cummings style), with a self-checking SystemVerilog testbench and a live dual-clock hardware demo on the **Terasic DE10-Lite (`10M50DAF484C7G`)**.

## Why This Matters
Passing multi-bit data directly across unrelated clocks causes **metastability and corrupted reads**. This design solves it properly:
1. Converts binary pointers to **Gray code** (only **1 bit changes** per step).
2. Synchronizes each pointer through a **2-FF synchronizer** in the opposite clock domain.
3. Constrains both domains in Quartus using **`create_generated_clock`** and **`set_clock_groups -asynchronous`**.

## Files

```text
async_fifo/
├── rtl/
│   ├── async_fifo.v    # Parameterized dual-clock FIFO (default 8 x 8-bit)
│   └── fifo_top.v      # DE10-Lite demo (50 MHz write <-> 12.5 MHz read)
├── tb/
│   └── fifo_tb.sv      # Self-checking testbench + scoreboard + Gray-code check
├── fpga/
│   ├── async_fifo.qpf  # Quartus project file
│   ├── async_fifo.qsf  # DE10-Lite pin assignments
│   └── async_fifo.sdc  # Async CDC clock group constraints
└── README.md
```

## DE10-Lite Controls

| Control | Function |
| :--- | :--- |
| **`SW[0] = 0`** | **Fast BIST Mode:** writes (`50 MHz`) & reads (`12.5 MHz`) continuously and checks every byte against expected sequence |
| **`SW[0] = 1`** | **Slow Visual Mode:** `SW[1]=1` pushes every `0.5 s`, `SW[2]=1` pops every `1.0 s` |
| **`KEY[0]`** | Reset (active-LOW) |

## Display & LEDs

| Indicator | Meaning |
| :--- | :--- |
| **`HEX5..HEX4`** | Error count (**`00`** = zero CDC errors!) |
| **`HEX3..HEX2`** | Last byte read out of the FIFO |
| **`HEX0`** | Current FIFO fill level (`0`–`8`) |
| **`LEDR[9]`** | `1 Hz` heartbeat |
| **`LEDR[8:5]`** | Fill level in binary (`0`–`8`) |
| **`LEDR[3]`** | `FULL` flag |
| **`LEDR[2]`** | `EMPTY` flag |
| **`LEDR[1]`** | `ERROR` flag |
| **`LEDR[0]`** | `PASS` flag (solid ON when `err_cnt == 0`) |

## Verification & Synthesis Summary
- **ModelSim (`fifo_tb.sv`):** **`66 PASSED, 0 FAILED`** (`0 Errors, 0 Warnings`) across unrelated clocks (`50 MHz` vs `18.5 MHz`), including overflow blocking, full/empty sync, random stress, and zero Gray-code single-bit violations.
- **Quartus Prime `24.1std` (`10M50DAF484C7G`):**
  - Logic Elements: `355 / 49,760` (`< 1%`), Registers: `209`
  - **Metastability Report:** **`14` synchronizer chains detected** (8 Gray-code pointer + 4 switch + 2 reset synchronizers; shortest chain: `2` registers, worst-case settling time: **`37.045 ns`**)
  - Timing Analyzer: `0 errors, 0 warnings` (fully constrained for setup & hold on both `wr_clk` and `rd_clk`)
  - Slow `1200mV 0C` Setup Slack: `wr_clk` **`+14.503 ns`**, `rd_clk` **`+70.953 ns`**
