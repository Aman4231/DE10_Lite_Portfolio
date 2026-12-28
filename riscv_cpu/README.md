# Single-Cycle RV32I RISC-V CPU (DE10-Lite)

A clean, readable **32-bit single-cycle RV32I RISC-V processor** built from scratch in Verilog, executing a real **hand-assembled Fibonacci program** live on the **Terasic DE10-Lite (`10M50DAF484C7G`)** and verified against a **golden reference model** in ModelSim.

## Files
```text
riscv_cpu/
├── rtl/
│   ├── reg_file.v     # 32 x 32-bit register file (x0 hardwired to 0)
│   ├── alu.v          # ADD, SUB, AND, OR, XOR, SLT, SLL, SRL, SRA
│   ├── imem.v         # Instruction ROM (RV32I Fibonacci program)
│   ├── dmem.v         # 64-word data RAM (LW / SW)
│   ├── cpu_core.v     # Fetch / Decode / Execute / Memory / Writeback + next-PC
│   └── riscv_top.v    # DE10-Lite wrapper (auto-run or KEY[1] single-step)
├── tb/
│   └── riscv_tb.sv    # Golden Fibonacci checker + x0 invariant + JAL loop check
├── fpga/
│   ├── riscv_cpu.qpf
│   ├── riscv_cpu.qsf
│   └── riscv_cpu.sdc
├── docs/
│   └── riscv_cpu_guide.pdf
└── README.md
```

## DE10-Lite Controls
- **`SW[0] = DOWN`:** **Auto-run** (~12 instructions/s ≈ 1 Fibonacci number/s).
- **`SW[0] = UP`:** **Single-step** (press **`KEY[1]`** to execute 1 instruction per press).
- **`KEY[0]`:** Reset CPU to `PC = 0x00`.
- **`HEX5–HEX4`:** Current `PC` (`00`–`2C`).
- **`HEX3–HEX0`:** Register `x10` (`a0`) Fibonacci sequence (`0000 → 0001 → 0001 → 0002 → 0003 → 0005 → 0008 → 000d → 0015 → 0022 → 0037 → 0059 → 0090 → 00e9 → 0179 → 0262 → 03db`).
- **`LEDR[0]`:** `mem_ok` (`LW` reloaded exact value stored by `SW`).

## Verification
- **ModelSim (`riscv_tb.sv`):** **`20 PASSED, 0 FAILED`** (`0 Errors, 0 Warnings`) — all 17 Fibonacci numbers, `SW`/`LW` roundtrips, `JAL` wraparound, and `x0 == 0` invariant.
