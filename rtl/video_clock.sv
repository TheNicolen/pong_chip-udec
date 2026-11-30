module video_clock(
    input logic clk_100,
    output logic pixel_clk, serial_clk, pixel_reset
);
    timeunit 1ns;
    timeprecision 1ps;
    logic feedback_raw, feedback, pixel_raw, serial_raw, locked;
    (* ASYNC_REG = "TRUE" *) logic [3:0] release_pipe = '1;

    // VCO: 100 * 31.5 / 5 = 630 MHz.
    // 25.2 MHz para 800 x 525 totales; reloj DDR 5x para TMDS.
    MMCME2_BASE #(
        .CLKIN1_PERIOD(10.0), .DIVCLK_DIVIDE(5), .CLKFBOUT_MULT_F(31.5),
        .CLKOUT0_DIVIDE_F(5.0), .CLKOUT1_DIVIDE(25)
    ) mmcm (
        .CLKIN1(clk_100), .CLKFBIN(feedback), .CLKFBOUT(feedback_raw),
        .CLKOUT0(serial_raw), .CLKOUT1(pixel_raw), .LOCKED(locked),
        .PWRDWN(1'b0), .RST(1'b0)
    );
    BUFG fb_buf(.I(feedback_raw), .O(feedback));
    BUFG serial_buf(.I(serial_raw), .O(serial_clk));
    BUFG pixel_buf(.I(pixel_raw), .O(pixel_clk));

    always_ff @(posedge pixel_clk or negedge locked) begin
        if (!locked) release_pipe <= '1;
        else         release_pipe <= {release_pipe[2:0], 1'b0};
    end
    always_comb pixel_reset = release_pipe[3];
endmodule

