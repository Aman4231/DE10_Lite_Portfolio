# DE10-Lite FPGA design and verification

I implemented and ran these five Verilog projects on a Terasic DE10-Lite board. Each project includes RTL, a SystemVerilog testbench, Quartus project files and a board guide.

## Simulation results

The five original testbenches completed **126 checks with zero failures** in ModelSim. Checks include individual data comparisons. The FIFO count can vary with random traffic.

| Project | What the testbench checks | Checks passed | Source folder |
| --- | --- | ---: | --- |
| [Dual-clock FIFO](https://github.com/Aman4231/async-fifo-cdc) | Queue scoreboard, full and empty flags, Gray-code transitions | 66 | [async_fifo](async_fifo/) |
| [RISC-V CPU](https://github.com/Aman4231/riscv-single-cycle-cpu) | Fibonacci reference sequence, memory round trips and loop restart | 20 | [riscv_cpu](riscv_cpu/) |
| [ADXL345 tilt sensor](https://github.com/Aman4231/adxl345-spi-tilt-sensor) | Three-wire SPI, register configuration and signed acceleration | 18 | [tilt_sensor](tilt_sensor/) |
| [UART and receive FIFO](https://github.com/Aman4231/uart-rx-fifo) | Loopback, burst ordering, glitch rejection and framing errors | 18 | [uart_fifo](uart_fifo/) |
| [VGA Pong](https://github.com/Aman4231/fpga-vga-pong) | Visible pixels, horizontal sync, blanking and ball motion | 4 | [vga_pong](vga_pong/) |

Open a source folder for the simulation commands and board controls. For the FPGA build, open the corresponding QPF file in Quartus Prime Lite with MAX 10 support.

## Quartus implementation


The figures below come from the saved Quartus Prime Lite 24.1std fitter and timing summaries for the MAX 10 10M50DAF484C7G. Slack is setup slack in ns at the slow 1200 mV, 85 C corner. The FIFO clocks are write/read and the VGA clocks are board/pixel.

| Design | Logic elements | Registers | Setup slack (ns) |
| --- | ---: | ---: | ---: |
| Asynchronous FIFO | 363 | 225 | 14.223 / 71.340 |
| RISC-V CPU | 3,629 | 2,643 | 0.373 |
| SPI accelerometer | 527 | 267 | 13.364 |
| UART and FIFO | 484 | 288 | 14.084 |
| VGA timing | 506 | 99 | 19.288 / 28.818 |

The PDF and HTML guides in each docs folder preserve earlier board bring-up experiments. Use the table above for the consistent implementation snapshot.


## Contact

[Aman Kumar](https://github.com/Aman4231) · Bengaluru, India · [Email](mailto:aman.sjws@gmail.com)
