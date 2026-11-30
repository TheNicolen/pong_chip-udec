module speed_tick #(
    parameter int P1 = 25_000_000, P2 = 12_500_000, P3 = 8_333_333
)(
    input logic clk, rst,
    input logic [1:0] speed_sel,
    input logic speed_load,
    output logic tick
);
    timeunit 1ns;
    timeprecision 1ps;

    localparam int MAX12 = (P1 > P2) ? P1 : P2;
    localparam int MAX_PERIOD = (MAX12 > P3) ? MAX12 : P3;
    localparam int WIDTH = (MAX_PERIOD > 1) ? $clog2(MAX_PERIOD) : 1;
    logic [WIDTH-1:0] count = '0;
    logic [WIDTH-1:0] limit = WIDTH'(P1-1);

    // Habilitación para el flanco que completa el período.
    // No se enmascara con speed_load: el controlador usa tick para decidir sus salidas.
    always_comb tick = (count == limit);

    always_ff @(posedge clk) begin
        if (rst) begin
            count <= '0;
            limit <= WIDTH'(P1-1);
        end else if (speed_load) begin
            count <= '0;
            case (speed_sel)
                2'd2: limit <= WIDTH'(P2-1);
                2'd3: limit <= WIDTH'(P3-1);
                default: limit <= WIDTH'(P1-1);
            endcase
        end else if (tick)
            count <= '0;
        else
            count <= count + 1'b1;
    end
endmodule

