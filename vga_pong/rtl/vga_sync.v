// Generates 640x480 @ 60 Hz VGA timing signals from a 25 MHz pixel clock.
// Total frame: 800 pixels wide x 525 lines tall.
module vga_sync (
    input  wire       pix_clk,
    input  wire       reset,
    output reg  [9:0] h_pos,
    output reg  [9:0] v_pos,
    output wire       hsync,
    output wire       vsync,
    output wire       visible,
    output wire       frame_tick   // pulses HIGH once per frame (start of blanking)
);

    localparam H_VISIBLE = 640;
    localparam H_FRONT   = 16;
    localparam H_SYNC    = 96;
    localparam H_BACK    = 48;
    localparam H_TOTAL   = 800;

    localparam V_VISIBLE = 480;
    localparam V_FRONT   = 10;
    localparam V_SYNC    = 2;
    localparam V_BACK    = 33;
    localparam V_TOTAL   = 525;

    always @(posedge pix_clk or posedge reset) begin
        if (reset) begin
            h_pos <= 0;
            v_pos <= 0;
        end else if (h_pos == H_TOTAL - 1) begin
            h_pos <= 0;
            if (v_pos == V_TOTAL - 1)
                v_pos <= 0;
            else
                v_pos <= v_pos + 10'd1;
        end else begin
            h_pos <= h_pos + 10'd1;
        end
    end

    // VGA sync pulses are active-LOW
    assign hsync      = ~((h_pos >= H_VISIBLE + H_FRONT) && (h_pos < H_VISIBLE + H_FRONT + H_SYNC));
    assign vsync      = ~((v_pos >= V_VISIBLE + V_FRONT) && (v_pos < V_VISIBLE + V_FRONT + V_SYNC));
    assign visible    = (h_pos < H_VISIBLE) && (v_pos < V_VISIBLE);
    assign frame_tick = (h_pos == 0) && (v_pos == V_VISIBLE);

endmodule
