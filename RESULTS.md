# ModelSim regression

Each row is one simulation. FIFO comparisons depend on accepted reads. CPU ISA checks count instructions. These counts are not functional coverage percentages.

Bench | Seed | Write/read period (ns) | Checks passed | Event counts
--- | --- | --- | --- | ---
fifo_tb | 17 | 20/54 | 72 | writes=63 reads=63 blocked_w=83 blocked_r=77 wraps=3
fifo_tb | 43 | 20/54 | 66 | writes=57 reads=57 blocked_w=79 blocked_r=76 wraps=3
fifo_tb | 101 | 20/54 | 62 | writes=53 reads=53 blocked_w=90 blocked_r=71 wraps=3
fifo_tb | 17 | 54/20 | 71 | writes=62 reads=62 blocked_w=84 blocked_r=87 wraps=3
fifo_tb | 43 | 54/20 | 73 | writes=64 reads=64 blocked_w=72 blocked_r=78 wraps=4
fifo_tb | 101 | 54/20 | 80 | writes=71 reads=71 blocked_w=72 blocked_r=62 wraps=4
fifo_tb | 17 | 20/22 | 134 | writes=125 reads=125 blocked_w=21 blocked_r=15 wraps=7
fifo_tb | 43 | 20/22 | 126 | writes=117 reads=117 blocked_w=19 blocked_r=16 wraps=7
fifo_tb | 101 | 20/22 | 117 | writes=108 reads=108 blocked_w=35 blocked_r=16 wraps=6
riscv_tb | - | - | 20 | -
isa_tb | 17 | - | 268 | -
isa_tb | 43 | - | 268 | -
isa_tb | 101 | - | 268 | -
tilt_tb | - | - | 19 | -
uart_tb | - | - | 37 | -
pong_tb | - | - | 7 | -
logic_check | - | - | 24 | -
