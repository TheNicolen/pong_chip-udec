module btn_pulse #(parameter int DEB = 1_000_000)
    (input logic clk, rst, btn, output logic pulse = 1'b0);
    timeunit 1ns;
    timeprecision 1ps;

    localparam int WIDTH = (DEB > 1) ? $clog2(DEB) : 1;
    (* ASYNC_REG = "TRUE" *) logic [1:0] sync = 2'b00;
    logic stable = 1'b0;
    logic [WIDTH-1:0] count = '0;

    always_ff @(posedge clk) begin
        sync <= {sync[0], btn};
        pulse <= 1'b0;
        if (rst) begin
            stable <= 1'b0;
            count <= '0;
        end else if (sync[1] == stable)
            count <= '0;
        else if (count == WIDTH'(DEB-1)) begin
            stable <= sync[1];
            pulse <= sync[1]; // Solo el flanco estable de subida.
            count <= '0;
        end else
            count <= count + 1'b1;
    end
endmodule

