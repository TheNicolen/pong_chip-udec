module score_keeper(
    input logic clk, rst, score_clr, point_L, point_R,
    output logic [2:0] scoreL = 3'd0, scoreR = 3'd0,
    output logic winL, winR
);
    timeunit 1ns;
    timeprecision 1ps;

    always_comb begin
        winL = (scoreL == 3'd5);
        winR = (scoreR == 3'd5);
    end

    always_ff @(posedge clk) begin
        if (rst || score_clr) begin
            scoreL <= '0;
            scoreR <= '0;
        end else begin
            if (point_L && !winL) scoreL <= scoreL + 1'b1;
            if (point_R && !winR) scoreR <= scoreR + 1'b1;
        end
    end
endmodule

