module tmds_encode(
    input logic pixel_clk, reset, active_video,
    input logic [1:0] control,
    input logic [7:0] data,
    output logic [9:0] symbol
);
    timeunit 1ns;
    timeprecision 1ps;
    logic [8:0] q_m;
    logic signed [5:0] disparity;
    logic signed [5:0] balance, ones_in, ones_encoded;

    always_comb begin
        ones_in = '0;
        for (int i = 0; i < 8; i++) ones_in = ones_in + (data[i] ? 6'sd1 : 6'sd0);
        q_m[8] = !(ones_in > 4 || (ones_in == 4 && !data[0]));
        q_m[0] = data[0];
        for (int i = 1; i < 8; i++) q_m[i] = q_m[i-1] ^ data[i] ^ ~q_m[8];

        ones_encoded = '0;
        for (int i = 0; i < 8; i++) ones_encoded = ones_encoded + (q_m[i] ? 6'sd1 : 6'sd0);
        balance = (ones_encoded <<< 1) - 6'sd8;
    end

    // Disparidad acumulada como número de unos menos número de ceros.
    always_ff @(posedge pixel_clk) begin
        if (reset) begin
            disparity <= '0;
            symbol <= 10'b1101010100;
        end else if (!active_video) begin
            disparity <= '0;
            case (control)
                2'b00: symbol <= 10'b1101010100;
                2'b01: symbol <= 10'b0010101011;
                2'b10: symbol <= 10'b0101010100;
                2'b11: symbol <= 10'b1010101011;
            endcase
        end else if (disparity == 0 || balance == 0) begin
            symbol <= {~q_m[8], q_m[8], q_m[8] ? q_m[7:0] : ~q_m[7:0]};
            disparity <= disparity + (q_m[8] ? balance : -balance);
        end else if ((disparity > 0) == (balance > 0)) begin
            symbol <= {1'b1, q_m[8], ~q_m[7:0]};
            disparity <= disparity - balance + (q_m[8] ? 6'sd2 : 6'sd0);
        end else begin
            symbol <= {1'b0, q_m[8], q_m[7:0]};
            disparity <= disparity + balance - (q_m[8] ? 6'sd0 : 6'sd2);
        end
    end
endmodule

