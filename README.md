# DE10-Lite FPGA & Design Verification Portfolio

![Target](https://img.shields.io/badge/FPGA-Intel%20MAX%2010%20(DE10--Lite)-0071C5?style=flat-square)
![HDL](https://img.shields.io/badge/HDL-Verilog%20%7C%20SystemVerilog-5B8CFF?style=flat-square)
![Tools](https://img.shields.io/badge/Tools-Quartus%2024.1%20%7C%20ModelSim%20%7C%20Vivado-2AB79A?style=flat-square)
![Tests](https://img.shields.io/badge/Self--Checking%20Tests-126%2F126%20PASS-2E9E54?style=flat-square)

These five Verilog designs target the Terasic DE10-Lite (Intel MAX 10). Their SystemVerilog testbenches passed all 126 checks in ModelSim. The timing figures below come from the original Quartus builds.

---

## Standalone repositories

Each project name opens its own repository with a ModelSim script, Quartus project and PDF guide. The folders here preserve the original portfolio snapshot.

For design verification, start with the asynchronous FIFO to explore clock-domain crossings or the RISC-V CPU to see reference-model checking. For hardware debugging, the tilt sensor shows how a shared SPI data line changed the design.

| Project | Key Engineering Concepts | ModelSim | Logic Elements | Registers | Slow 85°C Setup Slack | Guide PDF |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| [ADXL345 tilt sensor over 3-wire SPI A Verilog driver for the onboard DE10-Lite accelerometer with a shared SPI data line, device ID check and live tilt display. spi adxl345 accelerometer](https://github.com/Aman4231/adxl345-spi-tilt-sensor) | 3-wire SPI Mode 3 master, ADXL345 bring-up FSM, 50 Hz burst read, digital spirit-level LEDs | `18/18` | `527` (`1%`) | `267` | `+13.364 ns` | [PDF](tilt_sensor/docs/tilt_sensor_guide.pdf) |
| [Dual-clock asynchronous FIFO for DE10-Lite A parameterized asynchronous FIFO with Gray-code pointers, two-stage synchronizers and independent read and write clocks. fifo clock-domain-crossing gray-code](https://github.com/Aman4231/async-fifo-cdc) | Dual-clock CDC (`50 ↔ 12.5 MHz`), Gray-code pointers, 14 2-FF sync chains, live BIST | `66/66` | `363` (`<1%`) | `225` | `+14.223 ns` / `+71.340 ns` | [PDF](async_fifo/docs/async_fifo_guide.pdf) |
| [UART transceiver with receive FIFO An 8N1 UART at 115200 baud with a 16-byte receive FIFO, internal loopback and external GPIO mode on DE10-Lite. uart fifo serial-communication](https://github.com/Aman4231/uart-rx-fifo) | 8N1 UART TX/RX (`115200 baud`), 2-FF sync, glitch rejection, framing error, 16B RX FIFO | `18/18` | `484` (`<1%`) | `288` | `+14.084 ns` | [PDF](uart_fifo/docs/uart_fifo_guide.pdf) |
| [VGA Pong on DE10-Lite A 640 x 480 VGA game in Verilog with two-player controls, an automated opponent and a full-frame timing testbench. vga pong video-timing](https://github.com/Aman4231/fpga-vga-pong) | `640×480 @ 60 Hz` VGA controller (`25 MHz` pix_clk), 12-bit RGB, AI/2P Pong | `4/4` | `506` (`1%`) | `99` | `+19.288 ns` / `+28.818 ns` | [PDF](vga_pong/docs/vga_pong_guide.pdf) |
| [Single-cycle RISC-V CPU for DE10-Lite A Verilog CPU implementing an RV32I subset with a Fibonacci demo, single-step execution and a SystemVerilog reference model. risc-v rv32i cpu-design](https://github.com/Aman4231/riscv-single-cycle-cpu) | 32-bit single-cycle RV32I subset, golden-model verification, live Fibonacci + single-step | `20/20` | `3,629` (`7%`) | `2,643` | `+0.373 ns` | [PDF](riscv_cpu/docs/riscv_cpu_guide.pdf) |

> **All 5 projects:** `0 Errors` in Quartus Synthesis, Fitter, Assembler, and Timing Analyzer (`TNS = 0.000` setup & hold), **`126 / 126` self-checking testbench assertions passing**.

---

## Hardware debugging notes

- **`tilt_sensor` (3-wire vs 4-wire SPI):** Simulation passed 18/18 with a 4-wire model, but real DE10-Lite hardware returned `DEVID = 0xFF`. Checking Terasic's official schematic revealed the ADXL345 uses **3-wire bidirectional SPI** (`DATA_FORMAT = 0x48` over shared `GSENSOR_SDI`). Rebuilt with a tri-state `inout sdio` line and reordered init → instant **`0xE5`** + live X/Y/Z!
- **`async_fifo` (Async Reset Glitch Across Clock Domains):** Fast CDC BIST failed on silicon despite passing 66/66 in simulation because `KEY[0]` asynchronously reset the `rd_clk` divider and released both domains without synchronizers. Fixed with separate `wr_rst`/`rd_rst` ports, free-running `rd_div`, 2-FF reset & switch synchronizers → **14 verified sync chains** and zero CDC errors.
- **`riscv_cpu` (Synthesizable RTL Hygiene):** Removed a hierarchical `u_rf.regs[6]` debug reference caught by Quartus by adding an explicit `x6_out` port on `reg_file.v`, keeping the entire core cleanly single-clock with a `step_en` clock-enable for human-visible execution and `KEY[1]` single-stepping.

---

## Consistent Folder Structure

```text
<project>/
├── rtl/      # Clean, synthesizable Verilog modules
├── tb/       # Self-checking SystemVerilog testbench
├── fpga/     # Quartus .qpf, DE10-Lite .qsf, and .sdc timing constraints
├── docs/     # Interview guide PDF & diagrams
└── README.md # Controls, switch/LED/HEX map, and verification summary
```

## Quick Start (Quartus Prime Lite)
1. Open `<project>/fpga/<project>.qpf` in **Quartus Prime Lite** (with **MAX 10** device support).
2. Run **Processing → Start Compilation**.
3. Open **Tools → Programmer** → select **`USB-Blaster [USB-0]`** → flash `output_files/<project>.sof`.

## Run a ModelSim testbench

From the repository root, run these commands in a terminal with ModelSim on your path. This example runs the asynchronous FIFO testbench.

```sh
cd async_fifo
vlib work
vlog rtl/*.v tb/*.sv
vsim -c work.fifo_tb -do "run -all; quit -f"
```

For a different project, change both the directory and the simulation top. Use a separate work library in each project directory.

| Directory | Simulation top |
| --- | --- |
| [Dual-clock asynchronous FIFO for DE10-Lite A parameterized asynchronous FIFO with Gray-code pointers, two-stage synchronizers and independent read and write clocks. fifo clock-domain-crossing gray-code](https://github.com/Aman4231/async-fifo-cdc) | `fifo_tb` |
| [Single-cycle RISC-V CPU for DE10-Lite A Verilog CPU implementing an RV32I subset with a Fibonacci demo, single-step execution and a SystemVerilog reference model. risc-v rv32i cpu-design](https://github.com/Aman4231/riscv-single-cycle-cpu) | `riscv_tb` |
| [ADXL345 tilt sensor over 3-wire SPI A Verilog driver for the onboard DE10-Lite accelerometer with a shared SPI data line, device ID check and live tilt display. spi adxl345 accelerometer](https://github.com/Aman4231/adxl345-spi-tilt-sensor) | `tilt_tb` |
| [UART transceiver with receive FIFO An 8N1 UART at 115200 baud with a 16-byte receive FIFO, internal loopback and external GPIO mode on DE10-Lite. uart fifo serial-communication](https://github.com/Aman4231/uart-rx-fifo) | `uart_tb` |
| [VGA Pong on DE10-Lite A 640 x 480 VGA game in Verilog with two-player controls, an automated opponent and a full-frame timing testbench. vga pong video-timing](https://github.com/Aman4231/fpga-vga-pong) | `pong_tb` |
