module pingpong_fsm(
    input logic clk, rst, btnC, btnL, btnR, tick, pause_done, winL, winR,
    input logic at0, at1, at2, at13, at14, at15,
    output logic score_clr, point_L, point_R, pause_start,
    output logic pos_load_L, pos_load_R, pos_inc, pos_dec,
    output logic [1:0] speed_sel,
    output logic speed_load,
    output logic [2:0] led_mode,
    output logic show_result
);
    timeunit 1ns;
    timeprecision 1ps;

    typedef enum logic [2:0] {
        IDLE, SERVE_J1, SERVE_J2, MOVE_TO_R, MOVE_TO_L, LOST_RIGHT, LOST_LEFT, GAME_OVER
    } state_t;
    typedef enum logic [3:0] {
        OFF, BALL, START, CLEAR, LOAD_L, LOAD_R, SPEED,
        STEP_INC, STEP_DEC, MISS_R, MISS_L, WAIT_MISS_R, WAIT_MISS_L, RESULT, RECEIVE_L, RECEIVE_R
    } action_t;

    state_t state = IDLE;
    state_t next_state;
    action_t action;
    logic [1:0] selected_speed;

    always_ff @(posedge clk) begin
        if (rst) state <= IDLE;
        else     state <= next_state;
    end

    // La acción identifica el arco elegido y permite decodificar las salidas
    // en otro bloque combinacional, sin calcular dos veces la prioridad.
    always_comb begin
        next_state = state;
        action = OFF;
        selected_speed = 2'd1;
        case (state)
            IDLE: if (btnC) begin next_state = SERVE_J1; action = START; end
            SERVE_J1: begin
                action = BALL;
                if (btnL) begin next_state = MOVE_TO_R; action = SPEED; end
            end
            SERVE_J2: begin
                action = BALL;
                if (btnR) begin next_state = MOVE_TO_L; action = SPEED; end
            end
            MOVE_TO_R: begin
                action = BALL;
                if (winL || winR) begin next_state = GAME_OVER; action = RESULT; end
                else if (btnR) begin
                    if (at0 || at1 || at2) begin
                        next_state = MOVE_TO_L;
                        action = RECEIVE_R;
                        if (at0)      selected_speed = 2'd3;
                        else if (at1) selected_speed = 2'd2;
                    end else begin next_state = LOST_RIGHT; action = MISS_R; end
                end else if (tick) begin
                    if (at0) begin next_state = LOST_RIGHT; action = MISS_R; end
                    else action = STEP_DEC;
                end
            end
            MOVE_TO_L: begin
                action = BALL;
                if (winL || winR) begin next_state = GAME_OVER; action = RESULT; end
                else if (btnL) begin
                    if (at13 || at14 || at15) begin
                        next_state = MOVE_TO_R;
                        action = RECEIVE_L;
                        if (at15)      selected_speed = 2'd3;
                        else if (at14) selected_speed = 2'd2;
                    end else begin next_state = LOST_LEFT; action = MISS_L; end
                end else if (tick) begin
                    if (at15) begin next_state = LOST_LEFT; action = MISS_L; end
                    else action = STEP_INC;
                end
            end
            LOST_RIGHT: begin
                action = WAIT_MISS_R;
                if (pause_done) begin next_state = SERVE_J1; action = LOAD_L; end
            end
            LOST_LEFT: begin
                action = WAIT_MISS_L;
                if (pause_done) begin next_state = SERVE_J2; action = LOAD_R; end
            end
            GAME_OVER: begin
                action = RESULT;
                if (btnC) begin next_state = IDLE; action = CLEAR; end
            end
            default: next_state = IDLE;
        endcase
    end

    always_comb begin
        {score_clr, point_L, point_R, pause_start} = '0;
        {pos_load_L, pos_load_R, pos_inc, pos_dec} = '0;
        {speed_load, led_mode, show_result} = '0;
        speed_sel = 2'd1;
        if (!rst) begin
            case (action)
                BALL:     led_mode = 3'd1;
                START:    begin led_mode = 3'd1; score_clr = 1; pos_load_L = 1; end
                CLEAR:    score_clr = 1;
                LOAD_L:   begin led_mode = 3'd1; pos_load_L = 1; end
                LOAD_R:   begin led_mode = 3'd1; pos_load_R = 1; end
                SPEED:    begin led_mode = 3'd1; speed_sel = selected_speed; speed_load = 1; end
                RECEIVE_L: begin
                    led_mode = 3'd1; speed_sel = selected_speed; speed_load = 1; point_L = 1;
                end
                RECEIVE_R: begin
                    led_mode = 3'd1; speed_sel = selected_speed; speed_load = 1; point_R = 1;
                end
                STEP_INC: begin led_mode = 3'd1; pos_inc = 1; end
                STEP_DEC: begin led_mode = 3'd1; pos_dec = 1; end
                MISS_R:  begin led_mode = 3'd2; pause_start = 1; end
                MISS_L:  begin led_mode = 3'd3; pause_start = 1; end
                WAIT_MISS_R:   led_mode = 3'd2;
                WAIT_MISS_L:   led_mode = 3'd3;
                RESULT:   begin led_mode = 3'd4; show_result = 1; end
                default:  begin end
            endcase
        end
    end

endmodule


