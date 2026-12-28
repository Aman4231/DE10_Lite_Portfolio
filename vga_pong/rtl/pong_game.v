// Classic 2-player (or AI demo) Pong game logic + 12-bit RGB pixel renderer.
module pong_game (
    input  wire       pix_clk,
    input  wire       reset,
    input  wire       frame_tick,
    input  wire       visible,
    input  wire [9:0] h_pos,
    input  wire [9:0] v_pos,
    input  wire       ai_mode,      // 1 = both paddles auto-track the ball
    input  wire       p1_up,
    input  wire       p1_down,
    input  wire       p2_up,
    input  wire       p2_down,
    output reg  [3:0] score_l,
    output reg  [3:0] score_r,
    output reg  [3:0] red,
    output reg  [3:0] green,
    output reg  [3:0] blue
);

    localparam SCREEN_W = 640;
    localparam SCREEN_H = 480;
    localparam PAD_W    = 10;
    localparam PAD_H    = 72;
    localparam PAD_L_X  = 24;
    localparam PAD_R_X  = SCREEN_W - 24 - PAD_W;
    localparam BALL_SZ  = 10;
    localparam PAD_SPD  = 5;
    localparam BALL_SPD = 4;

    reg [9:0] pad_l_y, pad_r_y;
    reg [9:0] ball_x,  ball_y;
    reg       ball_dx, ball_dy; // 1 = right/down, 0 = left/up

    // Compute next ball position
    wire [9:0] next_bx = ball_dx ? (ball_x + BALL_SPD) : (ball_x - BALL_SPD);
    wire [9:0] next_by = ball_dy ? (ball_y + BALL_SPD) : (ball_y - BALL_SPD);

    // Paddle center helper for AI mode
    wire [9:0] pad_l_mid = pad_l_y + (PAD_H / 2);
    wire [9:0] pad_r_mid = pad_r_y + (PAD_H / 2);
    wire [9:0] ball_mid  = ball_y  + (BALL_SZ / 2);

    always @(posedge pix_clk or posedge reset) begin
        if (reset) begin
            pad_l_y <= (SCREEN_H - PAD_H) / 2;
            pad_r_y <= (SCREEN_H - PAD_H) / 2;
            ball_x  <= (SCREEN_W - BALL_SZ) / 2;
            ball_y  <= (SCREEN_H - BALL_SZ) / 2;
            ball_dx <= 1'b1;
            ball_dy <= 1'b1;
            score_l <= 4'd0;
            score_r <= 4'd0;
        end else if (frame_tick) begin
            // Move left paddle
            if (ai_mode) begin
                if (ball_mid < pad_l_mid && pad_l_y > PAD_SPD)
                    pad_l_y <= pad_l_y - PAD_SPD;
                else if (ball_mid > pad_l_mid && pad_l_y + PAD_H + PAD_SPD < SCREEN_H)
                    pad_l_y <= pad_l_y + PAD_SPD;
            end else begin
                if (p1_up && pad_l_y > PAD_SPD)
                    pad_l_y <= pad_l_y - PAD_SPD;
                else if (p1_down && pad_l_y + PAD_H + PAD_SPD < SCREEN_H)
                    pad_l_y <= pad_l_y + PAD_SPD;
            end

            // Move right paddle
            if (ai_mode) begin
                if (ball_mid < pad_r_mid && pad_r_y > PAD_SPD)
                    pad_r_y <= pad_r_y - PAD_SPD;
                else if (ball_mid > pad_r_mid && pad_r_y + PAD_H + PAD_SPD < SCREEN_H)
                    pad_r_y <= pad_r_y + PAD_SPD;
            end else begin
                if (p2_up && pad_r_y > PAD_SPD)
                    pad_r_y <= pad_r_y - PAD_SPD;
                else if (p2_down && pad_r_y + PAD_H + PAD_SPD < SCREEN_H)
                    pad_r_y <= pad_r_y + PAD_SPD;
            end

            // Bounce off top/bottom walls
            if (ball_dy && next_by + BALL_SZ >= SCREEN_H) begin
                ball_dy <= 1'b0;
                ball_y  <= SCREEN_H - BALL_SZ;
            end else if (!ball_dy && ball_y <= BALL_SPD) begin
                ball_dy <= 1'b1;
                ball_y  <= 10'd0;
            end else begin
                ball_y  <= next_by;
            end

            // Check paddle hits & scoring
            if (!ball_dx && next_bx <= PAD_L_X + PAD_W && next_bx >= PAD_L_X - BALL_SPD &&
                ball_y + BALL_SZ >= pad_l_y && ball_y <= pad_l_y + PAD_H) begin
                ball_dx <= 1'b1;
                ball_x  <= PAD_L_X + PAD_W;
            end else if (ball_dx && next_bx + BALL_SZ >= PAD_R_X && next_bx + BALL_SZ <= PAD_R_X + PAD_W + BALL_SPD &&
                ball_y + BALL_SZ >= pad_r_y && ball_y <= pad_r_y + PAD_H) begin
                ball_dx <= 1'b0;
                ball_x  <= PAD_R_X - BALL_SZ;
            end else if (!ball_dx && ball_x <= BALL_SPD) begin
                // Right player scores
                ball_x  <= (SCREEN_W - BALL_SZ) / 2;
                ball_y  <= (SCREEN_H - BALL_SZ) / 2;
                ball_dx <= 1'b1;
                score_r <= (score_r == 4'd9) ? 4'd0 : score_r + 4'd1;
            end else if (ball_dx && next_bx + BALL_SZ >= SCREEN_W) begin
                // Left player scores
                ball_x  <= (SCREEN_W - BALL_SZ) / 2;
                ball_y  <= (SCREEN_H - BALL_SZ) / 2;
                ball_dx <= 1'b0;
                score_l <= (score_l == 4'd9) ? 4'd0 : score_l + 4'd1;
            end else begin
                ball_x  <= next_bx;
            end
        end
    end

    // Draw objects
    wire in_pad_l = (h_pos >= PAD_L_X) && (h_pos < PAD_L_X + PAD_W) &&
                    (v_pos >= pad_l_y) && (v_pos < pad_l_y + PAD_H);
    wire in_pad_r = (h_pos >= PAD_R_X) && (h_pos < PAD_R_X + PAD_W) &&
                    (v_pos >= pad_r_y) && (v_pos < pad_r_y + PAD_H);
    wire in_ball  = (h_pos >= ball_x)  && (h_pos < ball_x + BALL_SZ) &&
                    (v_pos >= ball_y)  && (v_pos < ball_y + BALL_SZ);
    wire in_net   = (h_pos >= 318) && (h_pos < 322) && (v_pos[4] == 1'b0);

    always @(*) begin
        if (!visible) begin
            red   = 4'h0;
            green = 4'h0;
            blue  = 4'h0;
        end else if (in_ball) begin
            red   = 4'hF;
            green = 4'hE;
            blue  = 4'h4; // bright yellow ball
        end else if (in_pad_l) begin
            red   = 4'h4;
            green = 4'hC;
            blue  = 4'hF; // cyan left paddle
        end else if (in_pad_r) begin
            red   = 4'hF;
            green = 4'h6;
            blue  = 4'h8; // coral right paddle
        end else if (in_net) begin
            red   = 4'h4;
            green = 4'h4;
            blue  = 4'h6; // dashed center line
        end else begin
            red   = 4'h1;
            green = 4'h1;
            blue  = 4'h2; // dark navy court
        end
    end

endmodule
