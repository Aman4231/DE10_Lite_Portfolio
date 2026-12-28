# FPGA design verification on DE10-Lite

**Five designs, 16 ModelSim runs and zero failed checks.** The projects below use self-checking SystemVerilog testbenches. A separate digital logic lab adds one more run to the [regression report](RESULTS.md).

For a verification review, start with the [FIFO scoreboard and SVA](https://github.com/Aman4231/async-fifo-cdc/tree/main/tb) or the [RISC-V instruction checker](https://github.com/Aman4231/riscv-single-cycle-cpu/blob/main/tb/isa_tb.sv). The companion [AXI4 read-channel lab](https://github.com/Aman4231/axi4-read-verification) demonstrates UVM, backpressure assertions and deliberate fault injection.

## Verification matrix

| Repository | Test focus | Result | Local copy |
| --- | --- | --- | --- |
| [Asynchronous FIFO](https://github.com/Aman4231/async-fifo-cdc) | Random traffic across three clock ratios, queue scoreboard and Gray transitions | 9 runs passed | [async_fifo](async_fifo/) |
| [RISC-V CPU](https://github.com/Aman4231/riscv-single-cycle-cpu) | Instruction-level reference model and Fibonacci ROM | 4 runs passed | [riscv_cpu](riscv_cpu/) |
| [SPI accelerometer](https://github.com/Aman4231/adxl345-spi-tilt-sensor) | Bidirectional line ownership, signed sensor data and configuration | 19 checks passed | [tilt_sensor](tilt_sensor/) |
| [UART and FIFO](https://github.com/Aman4231/uart-rx-fifo) | Bit-period mismatch, overflow, glitches and bad stop bits | 37 checks passed | [uart_fifo](uart_fifo/) |
| [VGA timing](https://github.com/Aman4231/fpga-vga-pong) | Sync windows, frame tick, blanking and ball movement | 7 checks passed | [vga_pong](vga_pong/) |

## Reproduce the regression

Run one project from its local directory with ModelSim on PATH.

```sh
cd async_fifo
vsim -c -do run.do
```

The [Python runner](regress.py) supports a single project or a directory of separate clones. From this portfolio root, run `python regress.py --root async_fifo` for the nine FIFO combinations. To reproduce the complete report, clone all five linked projects and [Verilog](https://github.com/Aman4231/Verilog) as siblings of this repository and run `python regress.py --all --root ..`. Python 3.9+ and ModelSim are required.

The script writes RESULTS.md and regression.html and fails on simulator errors, missing completion markers, timeouts or failed checks. Each FIFO comparison counts an accepted read. Each CPU instruction counts one comparison of architectural state. Adding these counts together would obscure the verification scope.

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

## Debugging highlights

- **FIFO reset release.** The board demo initially failed under continuous traffic. The board wrapper now uses separate reset synchronizers and a free-running clock divider. The simulation tracks data order and pointer transitions across independent clocks.
- **SPI bus ownership.** The accelerometer returned 0xFF on hardware with a four-wire assumption. A shared data line, a tri-state output and the sensor's three-wire configuration restored the expected 0xE5 ID.
- **CPU observation.** A register output port replaces a hierarchical debug reference in the synthesizable wrapper. The testbench can still inspect internal registers without making the board design depend on a simulator hierarchy.

## Contact

[Aman Kumar](https://github.com/Aman4231) | Bengaluru, India | [Email for RTL and design verification opportunities](mailto:aman.sjws@gmail.com)
