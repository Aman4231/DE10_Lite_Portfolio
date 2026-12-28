# VGA Pong on DE10-Lite

A 640 x 480 VGA game in Verilog with two-player controls, an automated opponent and a full-frame timing testbench.

[Original bring-up guide (PDF)](docs/vga_pong_guide.pdf) | [RTL](rtl/) | [Testbench](tb/pong_tb.sv) | [DE10-Lite portfolio](https://github.com/Aman4231/DE10_Lite_Portfolio)

## Verification plan

Sync windows, frame tick, blanking and ball movement. **7 checks passed** in the [recorded regression](https://github.com/Aman4231/DE10_Lite_Portfolio/blob/main/RESULTS.md).

## Run the simulation

From the repository root, run the following command with ModelSim on your path.

~~~sh
vsim -c -do run.do
~~~

The [simulation script](run.do) runs the default bench. For the full matrix, see the [Python runner](https://github.com/Aman4231/DE10_Lite_Portfolio/blob/main/regress.py).

## Build for the board

Open [the Quartus project](fpga/vga_pong.qpf) in Quartus Prime Lite with MAX 10 support installed. Select **Processing > Start Compilation**, then use **Tools > Programmer** to load the generated SOF onto the DE10-Lite.

## Files
```text
fpga-vga-pong/
├── rtl/
│   ├── vga_sync.v     # 800x525 HSync/VSync timing generator (active-LOW)
│   ├── pong_game.v    # Paddle physics, ball collisions, AI mode, RGB renderer
│   └── pong_top.v     # DE10-Lite top-level (25 MHz pix_clk, HEX score, VGA pins)
├── tb/
│   └── pong_tb.sv     # Full-frame 307,200-pixel timing & blanking check
├── fpga/
│   ├── vga_pong.qpf
│   ├── vga_pong.qsf   # Verified official DE10-Lite VGA pins
│   └── vga_pong.sdc   # 50 MHz + 25 MHz generated pixel clock
├── docs/
│   └── vga_pong_guide.pdf
└── README.md
```

## Controls (connect a VGA monitor to the DE10-Lite VGA port)
- **`SW[9] = UP`:** **AI Demo Mode** — both paddles track the ball automatically!
- **`SW[9] = DOWN`:** Manual 2-player (`SW[0]/SW[1]` = Left UP/DOWN, `SW[2]/SW[3]` = Right UP/DOWN).
- **`KEY[0]`:** Reset game & score.
- **`HEX1–HEX0`:** Left / Right score (`0`–`9`).


## Implementation snapshot

Quartus Prime Lite 24.1std reported **506 logic elements** and **99 registers**. Slow 85 C setup slack was **19.288 / 28.818 ns**. See the [build comparison](https://github.com/Aman4231/DE10_Lite_Portfolio#quartus-implementation) for clock order and device details.

The PDF and HTML guides record earlier bring-up experiments. Use this README and the linked regression for current resource figures and simulation results.
