# DE10-Lite FPGA & Design Verification Portfolio

Five clean, modular, self-checking Verilog/SystemVerilog projects built for the **Terasic DE10-Lite (`MAX 10 • 10M50DAF484C7G`)**, each verified in **ModelSim**, constrained with **`.sdc` timing closure in Quartus Prime Lite `24.1std`**, and documented with an **interview guide PDF** (block diagrams, FSM/CDC flows, real problems faced & solutions, and Q&A).

## Projects

| Project | Key Concepts | ModelSim | Interview Guide PDF |
| :--- | :--- | :---: | :--- |
| [tilt_sensor](tilt_sensor/) | 3-wire SPI Mode 3 master, ADXL345 bring-up FSM, 50 Hz burst read, digital spirit-level LEDs | `18/18 PASS` | [tilt_sensor_guide.pdf](tilt_sensor/docs/tilt_sensor_guide.pdf) |
| [async_fifo](async_fifo/) | Dual-clock CDC (`50 MHz ↔ 12.5 MHz`), Gray-code pointers, 2-FF syncs, reset syncs, live BIST | `66/66 PASS` | [async_fifo_guide.pdf](async_fifo/docs/async_fifo_guide.pdf) |
| [uart_fifo](uart_fifo/) | 8N1 UART TX/RX (`115200 baud`), 2-FF sync, glitch rejection, framing error, 16B RX FIFO | `18/18 PASS` | [uart_fifo_guide.pdf](uart_fifo/docs/uart_fifo_guide.pdf) |
| [vga_pong](vga_pong/) | `640×480 @ 60 Hz` VGA controller (`25 MHz` pix_clk), 12-bit RGB renderer, AI/2P Pong | `4/4 PASS` | [vga_pong_guide.pdf](vga_pong/docs/vga_pong_guide.pdf) |
| [riscv_cpu](riscv_cpu/) | 32-bit single-cycle RV32I core, golden-model verification, live Fibonacci + single-step | `20/20 PASS` | [riscv_cpu_guide.pdf](riscv_cpu/docs/riscv_cpu_guide.pdf) |

## Folder Structure (Consistent Across Every Project)
```text
<project>/
├── rtl/      # Clean, synthesizable Verilog modules
├── tb/       # Self-checking SystemVerilog testbench
├── fpga/     # Quartus .qpf, DE10-Lite .qsf, and .sdc timing constraints
├── docs/     # Interview guide PDF & diagrams
└── README.md
```
