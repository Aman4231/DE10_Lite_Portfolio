`timescale 1ns/1ps

// Self-checking testbench for VGA 640x480 sync timing + Pong ball/score logic.
module pong_tb;
    logic       pix_clk = 0;
    logic       reset = 1;
    logic [9:0] h_pos, v_pos;
    logic       hsync, vsync, visible, frame_tick;
    logic [3:0] score_l, score_r, red, green, blue;

    always #20 pix_clk = ~pix_clk; // 25 MHz

    vga_sync u_sync (
        .pix_clk(pix_clk), .reset(reset),
        .h_pos(h_pos), .v_pos(v_pos),
        .hsync(hsync), .vsync(vsync),
        .visible(visible), .frame_tick(frame_tick)
    );

    pong_game u_game (
        .pix_clk(pix_clk), .reset(reset),
        .frame_tick(frame_tick), .visible(visible),
        .h_pos(h_pos), .v_pos(v_pos),
        .ai_mode(1'b0),
        .p1_up(1'b0), .p1_down(1'b0), .p2_up(1'b0), .p2_down(1'b0),
        .score_l(score_l), .score_r(score_r),
        .red(red), .green(green), .blue(blue)
    );

    int passed = 0, failed = 0;
    task automatic check(input string msg, input logic cond);
        if (cond) begin $display("[PASS] %s", msg); passed++; end
        else      begin $display("[FAIL] %s (t=%0t)", msg, $time); failed++; end
    endtask

    int vs_low=0, ticks=0, timing_errors=0;
    int vis_pixels = 0;
    int hsync_low_clks = 0;
    int blank_rgb_errs = 0;
    logic [9:0] ball_x_start, ball_y_start;

    initial begin
        $display("=== VGA Pong Testbench Started ===");
        repeat (4) @(posedge pix_clk);
        reset = 0;
        ball_x_start = u_game.ball_x;
        ball_y_start = u_game.ball_y;

        // Check one full 800x525 frame
        for (int c = 0; c < 800 * 525; c++) begin
            @(posedge pix_clk); #1;
            if (!vsync) vs_low++;
            if (frame_tick) ticks++;
            if (hsync !== !(h_pos>=656 && h_pos<752) ||
                vsync !== !(v_pos>=490 && v_pos<492) ||
                visible !== (h_pos<640 && v_pos<480)) timing_errors++;
            if (visible) vis_pixels++;
            if (v_pos == 0 && !hsync) hsync_low_clks++;
            if (!visible && (red != 0 || green != 0 || blue != 0))
                blank_rgb_errs++;
        end

        check("Visible pixels per frame == 640*480 (307200)", vis_pixels == 640 * 480);
        check("HSync pulse width == 96 pixel clocks",          hsync_low_clks == 96);
        check("RGB strictly 0 during blanking interval",       blank_rgb_errs == 0);
        check("Two VSYNC lines",vs_low==1600);
        check("One frame tick",ticks==1);
        check("Sync and active windows at every pixel",timing_errors==0);
        check("Ball moved after 1 frame tick",
              (u_game.ball_x != ball_x_start) && (u_game.ball_y != ball_y_start));

        $display("===================================");
        $display("DONE: %0d PASSED, %0d FAILED", passed, failed);
        $display("===================================");
        if (failed != 0) $fatal(1, "VGA Pong testbench failed!");
        $finish;
    end
endmodule
