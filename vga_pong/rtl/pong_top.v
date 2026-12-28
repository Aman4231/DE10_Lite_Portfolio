// DE10-Lite Top-Level: 640x480 @ 60 Hz VGA Pong Game.
// Controls:
//   SW[9] = 1: AI demo mode (auto-plays both paddles — great for video!)
//   SW[9] = 0: Manual mode:
//              SW[0] = Left paddle UP,   SW[1] = Left paddle DOWN
//              SW[2] = Right paddle UP,  SW[3] = Right paddle DOWN
//   KEY[0]   : Reset game (active-LOW)
//   HEX1..0  : Left / Right score (0..9)
module pong_top (
    input  wire       MAX10_CLK1_50,
    input  wire [1:0] KEY,
    input  wire [9:0] SW,
    output wire [9:0] LEDR,
    output wire [7:0] HEX0,
    output wire [7:0] HEX1,
    output wire [7:0] HEX2,
    output wire [7:0] HEX3,
    output wire [7:0] HEX4,
    output wire [7:0] HEX5,
    output wire [3:0] VGA_R,
    output wire [3:0] VGA_G,
    output wire [3:0] VGA_B,
    output wire       VGA_HS,
    output wire       VGA_VS
);

    // 25 MHz pixel clock (50 MHz / 2 — works on standard 640x480@60Hz monitors)
    reg pix_clk = 1'b0;
    always @(posedge MAX10_CLK1_50)
        pix_clk <= ~pix_clk;

    // 2-FF reset synchronizer
    wire raw_rst = ~KEY[0];
    reg [1:0] rst_pipe = 2'b11;
    always @(posedge pix_clk or posedge raw_rst) begin
        if (raw_rst) rst_pipe <= 2'b11;
        else         rst_pipe <= {rst_pipe[0], 1'b0};
    end
    wire reset = rst_pipe[1];

    wire [9:0] h_pos, v_pos;
    wire       visible, frame_tick;

    vga_sync u_sync (
        .pix_clk    (pix_clk),
        .reset      (reset),
        .h_pos      (h_pos),
        .v_pos      (v_pos),
        .hsync      (VGA_HS),
        .vsync      (VGA_VS),
        .visible    (visible),
        .frame_tick (frame_tick)
    );

    wire [3:0] score_l, score_r;

    pong_game u_game (
        .pix_clk    (pix_clk),
        .reset      (reset),
        .frame_tick (frame_tick),
        .visible    (visible),
        .h_pos      (h_pos),
        .v_pos      (v_pos),
        .ai_mode    (SW[9]),
        .p1_up      (SW[0]),
        .p1_down    (SW[1]),
        .p2_up      (SW[2]),
        .p2_down    (SW[3]),
        .score_l    (score_l),
        .score_r    (score_r),
        .red        (VGA_R),
        .green      (VGA_G),
        .blue       (VGA_B)
    );

    // 1 Hz heartbeat LED
    reg [24:0] hb_cnt = 0;
    reg        hb_led = 0;
    always @(posedge pix_clk) begin
        if (hb_cnt == 25'd12_499_999) begin
            hb_cnt <= 0;
            hb_led <= ~hb_led;
        end else begin
            hb_cnt <= hb_cnt + 25'd1;
        end
    end

    assign LEDR = {hb_led, SW[9], 8'd0};

    function [7:0] hex_to_seg;
        input [3:0] n;
        begin
            case (n)
                4'h0: hex_to_seg = 8'b1100_0000;
                4'h1: hex_to_seg = 8'b1111_1001;
                4'h2: hex_to_seg = 8'b1010_0100;
                4'h3: hex_to_seg = 8'b1011_0000;
                4'h4: hex_to_seg = 8'b1001_1001;
                4'h5: hex_to_seg = 8'b1001_0010;
                4'h6: hex_to_seg = 8'b1000_0010;
                4'h7: hex_to_seg = 8'b1111_1000;
                4'h8: hex_to_seg = 8'b1000_0000;
                4'h9: hex_to_seg = 8'b1001_0000;
                default: hex_to_seg = 8'b1111_1111;
            endcase
        end
    endfunction

    assign HEX5 = 8'b1111_1111;
    assign HEX4 = 8'b1111_1111;
    assign HEX3 = 8'b1111_1111;
    assign HEX2 = 8'b1111_1111;
    assign HEX1 = hex_to_seg(score_l);
    assign HEX0 = hex_to_seg(score_r);

endmodule
