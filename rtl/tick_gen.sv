module tick_gen #(parameter int DIV = 100_000_000)
    (input logic clk, rst, output logic tick);
    timeunit 1ns;
    timeprecision 1ps;

    localparam int WIDTH = (DIV > 1) ? $clog2(DIV) : 1;
    logic [WIDTH-1:0] count = '0;

    always_comb tick = (count == WIDTH'(DIV-1));
    always_ff @(posedge clk) begin
        if (rst || tick) count <= '0;
        else             count <= count + 1'b1;
    end
endmodule

