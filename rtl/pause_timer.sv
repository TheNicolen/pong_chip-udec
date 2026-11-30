module pause_timer #(parameter int DIV = 100_000_000)
    (input logic clk, rst, pause_start, output logic pause_done);
    timeunit 1ns;
    timeprecision 1ps;

    logic running = 1'b0;
    logic tick;

    tick_gen #(.DIV(DIV)) periodic (
        .clk(clk), .rst(rst || pause_start || !running), .tick(tick)
    );

    always_comb pause_done = running && tick;
    always_ff @(posedge clk) begin
        if (rst)              running <= 1'b0;
        else if (pause_start) running <= 1'b1;
        else if (pause_done)  running <= 1'b0;
    end
endmodule

