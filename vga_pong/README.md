# VGA Pong Game (640×480 @ 60 Hz — DE10-Lite)

A hardware **640×480 @ 60 Hz VGA Pong game** built for the **Terasic DE10-Lite (`10M50DAF484C7G`)**, with a **25 MHz derived pixel clock**, **12-bit RGB rendering**, **2-player manual or AI demo mode**, live score on `HEX1–HEX0`, and a self-checking full-frame timing testbench.

## Files
```text
vga_pong/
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

## Verification
- **ModelSim (`pong_tb.sv`):** **`4 PASSED, 0 FAILED`** (`307,200` visible pixels, `96`-clock HSync, strictly zero RGB during blanking, ball physics).
