module reset_sync(input logic clk, btn, output logic rst);
    timeunit 1ns;
    timeprecision 1ps;

    (* ASYNC_REG = "TRUE" *) logic [1:0] sync = 2'b00;
    always_ff @(posedge clk) sync <= {sync[0], btn};
    always_comb rst = sync[1];
endmodule

