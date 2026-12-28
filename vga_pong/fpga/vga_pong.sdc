# Primary 50 MHz oscillator
create_clock -name MAX10_CLK1_50 -period 20.000 [get_ports {MAX10_CLK1_50}]

# Derived 25 MHz VGA pixel clock
create_generated_clock -name pix_clk -source [get_ports {MAX10_CLK1_50}] -divide_by 2 [get_registers {pix_clk}]

derive_clock_uncertainty

set_false_path -from [get_ports {KEY[*] SW[*]}]
set_false_path -to   [get_ports {LEDR[*] HEX0[*] HEX1[*] HEX2[*] HEX3[*] HEX4[*] HEX5[*] VGA_*}]
