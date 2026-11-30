module pos_fsm(
    input logic clk, rst, load_L, load_R, inc, dec,
    output logic [15:0] led_pos,
    output logic at0, at1, at2, at13, at14, at15
);
    timeunit 1ns;
    timeprecision 1ps;

    // BORRAR PARA ALUMNOS: INICIO de la implementación de referencia.
    typedef enum logic [15:0] {
        P0 = 16'h0001,
        P1 = 16'h0002,
        P2 = 16'h0004,
        P3 = 16'h0008,
        P4 = 16'h0010,
        P5 = 16'h0020,
        P6 = 16'h0040,
        P7 = 16'h0080,
        P8 = 16'h0100,
        P9 = 16'h0200,
        P10 = 16'h0400,
        P11 = 16'h0800,
        P12 = 16'h1000,
        P13 = 16'h2000,
        P14 = 16'h4000,
        P15 = 16'h8000
    } state_t;
    state_t state = P15;
    state_t next_state;

    always_ff @(posedge clk) begin
        if (rst) state <= P15;
        else     state <= next_state;
    end

    always_comb begin
        next_state = state;
        if (load_L)      next_state = P15;
        else if (load_R) next_state = P0;
        else begin
            case (state)
                P0: if (inc) next_state = P1; else if (dec) next_state = P0;
                P1: if (inc) next_state = P2; else if (dec) next_state = P0;
                P2: if (inc) next_state = P3; else if (dec) next_state = P1;
                P3: if (inc) next_state = P4; else if (dec) next_state = P2;
                P4: if (inc) next_state = P5; else if (dec) next_state = P3;
                P5: if (inc) next_state = P6; else if (dec) next_state = P4;
                P6: if (inc) next_state = P7; else if (dec) next_state = P5;
                P7: if (inc) next_state = P8; else if (dec) next_state = P6;
                P8: if (inc) next_state = P9; else if (dec) next_state = P7;
                P9: if (inc) next_state = P10; else if (dec) next_state = P8;
                P10: if (inc) next_state = P11; else if (dec) next_state = P9;
                P11: if (inc) next_state = P12; else if (dec) next_state = P10;
                P12: if (inc) next_state = P13; else if (dec) next_state = P11;
                P13: if (inc) next_state = P14; else if (dec) next_state = P12;
                P14: if (inc) next_state = P15; else if (dec) next_state = P13;
                P15: if (inc) next_state = P15; else if (dec) next_state = P14;
                default: next_state = P15;
            endcase
        end
    end

    // Moore: ni los botones ni las habilitaciones cambian estas salidas
    // hasta que el registro de estado capture la próxima posición.
    always_comb begin
        led_pos = state;
        {at15, at14, at13, at2, at1, at0} = {state[15:13], state[2:0]};
    end
    // BORRAR PARA ALUMNOS: FIN de la implementación de referencia.
endmodule

