module video_timing(
    input logic pixel_clk, reset,
    output logic [9:0] x, y,
    output logic active_video, hsync, vsync, frame_end
);
    timeunit 1ns;
    timeprecision 1ps;
    always_ff @(posedge pixel_clk) begin
        if (reset) begin x <= '0; y <= '0; end
        else if (x == 799) begin
            x <= '0;
            if (y == 524) y <= '0;
            else          y <= y + 1'b1;
        end else x <= x + 1'b1;
    end

    always_comb begin
        active_video = x < 640 && y < 480;
        hsync = !(x >= 656 && x < 752);
        vsync = !(y >= 490 && y < 492);
        frame_end = x == 799 && y == 524;
    end
endmodule

