# UART TX/RX + RX FIFO (115200 baud, 8N1 — DE10-Lite)

A complete **8N1 UART transceiver** (`uart_tx.v` + `uart_rx.v`) paired with a **16-byte synchronous RX FIFO** (`sync_fifo.v`), running on the **Terasic DE10-Lite (`10M50DAF484C7G`)** with instant **internal loopback** (no extra cables needed) and optional external GPIO mode (`ARDUINO_IO[1:0]`).

## Files

```text
uart_fifo/
├── rtl/
│   ├── uart_tx.v       # 8N1 UART transmitter (115200 baud @ 50 MHz)
│   ├── uart_rx.v       # 8N1 UART receiver (2-FF sync, mid-bit sample, glitch & framing error check)
│   ├── sync_fifo.v     # Parameterized synchronous FIFO (16 x 8-bit)
│   └── uart_top.v      # DE10-Lite demo (debounced KEY[1] send, loopback/external mux)
├── tb/
│   └── uart_tb.sv      # Self-checking testbench (loopback, 8B burst, glitch, framing error)
├── fpga/
│   ├── uart_fifo.qpf
│   ├── uart_fifo.qsf
│   └── uart_fifo.sdc
├── docs/
│   └── uart_fifo_guide.pdf   # Architecture diagram + operation + problems & interview Q&A
└── README.md
```

## DE10-Lite Controls

| Control / Display | Function |
| :--- | :--- |
| **`SW[7:0]`** | 8-bit byte to transmit (shown on `HEX5–HEX4`) |
| **`KEY[1]`** | Press once to send `SW[7:0]` (debounced single-shot) |
| **`SW[9] = 0`** | Internal loopback (`tx_line → rx_line`, no wires needed!) |
| **`SW[9] = 1`** | External UART (`ARDUINO_IO[1]` = TX, `ARDUINO_IO[0]` = RX) |
| **`KEY[0]`** | Reset (active-LOW, 2-FF synchronized) |
| **`HEX5–HEX4`** | Byte to send (`SW[7:0]`) |
| **`HEX3–HEX2`** | Last byte received (through RX + FIFO) |
| **`HEX1–HEX0`** | Total valid bytes received (`00`–`FF`) |
| **`LEDR[0]`** | **MATCH PASS** (last received byte == `SW[7:0]`) |
| **`LEDR[1]`** | Sticky framing error flag |
| **`LEDR[2]`** / **`LEDR[3]`** | TX Busy / RX FIFO Full |
| **`LEDR[9]`** | `1 Hz` heartbeat |

## Verification
- **ModelSim (`uart_tb.sv`):** **`18 PASSED, 0 FAILED`** (`0 Errors, 0 Warnings`).
