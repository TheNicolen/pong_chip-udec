module hdmi_video_out(
    input logic pixel_clk, serial_clk, reset, active_video, hsync, vsync,
    input logic [23:0] rgb,
    output logic [2:0] hdmi_tx_p, hdmi_tx_n,
    output logic hdmi_tx_clk_p, hdmi_tx_clk_n
);
    timeunit 1ns;
    timeprecision 1ps;
    for (genvar lane = 0; lane < 3; lane++) begin : lanes
        logic [9:0] word_out;
        // Azul en lane 0, verde en lane 1 y rojo en lane 2.
        tmds_encode encoder(
            .pixel_clk(pixel_clk), .reset(reset), .active_video(active_video),
            .control(lane == 0 ? {vsync, hsync} : 2'b00),
            .data(rgb[8*lane +: 8]), .symbol(word_out)
        );
        tmds_serial serializer(
            .pixel_clk(pixel_clk), .serial_clk(serial_clk), .reset(reset),
            .word_in(word_out), .lane_p(hdmi_tx_p[lane]), .lane_n(hdmi_tx_n[lane])
        );
    end
    // El reloj reenviado usa la misma ruta I/O y fase que los datos.
    tmds_serial forwarded_clock(
        .pixel_clk(pixel_clk), .serial_clk(serial_clk), .reset(reset),
        .word_in(10'b0000011111), .lane_p(hdmi_tx_clk_p), .lane_n(hdmi_tx_clk_n)
    );
endmodule

