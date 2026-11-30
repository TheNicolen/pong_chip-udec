module tb_video;
    timeunit 1ns;
    timeprecision 1ps;

    logic clk = 0;
    logic reset = 1;
    logic [9:0] x, y, draw_x, draw_y, symbol;
    logic active, hsync, vsync, frame_end, active_tmds = 0;
    logic [23:0] rgb;
    logic [7:0] data = 0;
    logic [1:0] control = 0;
    logic [15:0] position = 16'h0100;
    logic [2:0] mode = 3'd1;
    logic winner_left = 1;
    int visible = 0, h_low = 0, v_low = 0, frames = 0, accumulated = 0, fd;
    string preview_path;

    initial forever #5 clk = ~clk;

    video_timing raster(.pixel_clk(clk), .reset(reset), .x(x), .y(y),
        .active_video(active), .hsync(hsync), .vsync(vsync), .frame_end(frame_end));
    arcade_screen ui_renderer(.x(draw_x), .y(draw_y), .pos(position), .led_mode(mode),
        .score_l(3'd2), .score_r(3'd3), .win_l(winner_left), .rgb(rgb));
    tmds_encode encoder(.pixel_clk(clk), .reset(reset), .active_video(active_tmds),
        .control(control), .data(data), .symbol(symbol));

    task automatic expect_rgb(input int px, py, input logic [23:0] expected);
        draw_x = 10'(px);
        draw_y = 10'(py);
        #1;
        if (rgb !== expected) $fatal(1, "Pixel (%0d,%0d): %h != %h", px, py, rgb, expected);
    endtask

    function automatic logic [7:0] decode_tmds(input logic [9:0] code);
        logic [7:0] transition_word;
        transition_word = code[9] ? ~code[7:0] : code[7:0];
        decode_tmds[0] = transition_word[0];
        for (int i = 1; i < 8; i++)
            decode_tmds[i] = transition_word[i] ^ transition_word[i-1] ^ ~code[8];
    endfunction

    logic game_rst = 1, start = 0, left = 0, right = 0, pause_done = 0;
    logic at0 = 0, at13 = 0, tick = 0;
    logic score_clr, point_l, point_r, pause_start, load_l, load_r, inc, dec;
    logic win_l, win_r, show_result, speed_load;
    logic [1:0] speed_sel;
    logic [2:0] score_l, score_r, game_mode;

    pingpong_fsm game(.clk(clk), .rst(game_rst), .btnC(start), .btnL(left), .btnR(right),
        .tick(tick), .pause_done(pause_done), .winL(win_l), .winR(win_r),
        .at0(at0), .at1(1'b0), .at2(1'b0), .at13(at13), .at14(1'b0), .at15(1'b0),
        .score_clr(score_clr), .point_L(point_l), .point_R(point_r), .pause_start(pause_start),
        .pos_load_L(load_l), .pos_load_R(load_r), .pos_inc(inc), .pos_dec(dec),
        .speed_sel(speed_sel), .speed_load(speed_load), .led_mode(game_mode), .show_result(show_result));
    score_keeper scores(.clk(clk), .rst(game_rst), .score_clr(score_clr),
        .point_L(point_l), .point_R(point_r), .scoreL(score_l), .scoreR(score_r), .winL(win_l), .winR(win_r));

    task automatic verify_game;
        @(negedge clk);
        game_rst = 0;
        start = 1;
        @(negedge clk);
        start = 0;
        left = 1;
        @(negedge clk);
        left = 0;
        right = 1;
        #1;
        if (!pause_start || point_l || point_r || game_mode != 2) $fatal(1, "Falta anticipada");
        @(negedge clk);
        right = 0;
        if (score_l != 0 || score_r != 0) $fatal(1, "La perdida no debe sumar");
        pause_done = 1;
        @(negedge clk);
        pause_done = 0;
        left = 1;
        @(negedge clk);
        left = 0;
        for (int n = 1; n <= 5; n++) begin
            right = 1; at0 = 1; tick = 1;
            #1;
            if (!point_r || point_l || !speed_load || speed_sel != 3 || inc || dec)
                $fatal(1, "Recepcion J2 o prioridad sobre tick");
            @(negedge clk);
            right = 0; at0 = 0; tick = 0;
            if (score_r != n) $fatal(1, "Marcador J2");
            if (n < 5) begin
                left = 1; at13 = 1;
                #1;
                if (!point_l || point_r || !speed_load || speed_sel != 1)
                    $fatal(1, "Recepcion J1");
                @(negedge clk);
                left = 0; at13 = 0;
                if (score_l != n) $fatal(1, "Marcador J1");
            end
        end
        @(negedge clk);
        if (!show_result || !win_r || game_mode != 4) $fatal(1, "Victoria J2");
        start = 1;
        @(negedge clk);
        start = 0;
        #1;
        if (score_l != 0 || score_r != 0 || game_mode != 0) $fatal(1, "Reinicio del marcador");
    endtask

    initial begin
        repeat (3) @(negedge clk);
        reset = 0;
        repeat (800 * 525) begin
            visible += int'(active);
            h_low += int'(!hsync);
            v_low += int'(!vsync);
            frames += int'(frame_end);
            @(negedge clk);
        end
        if (visible != 640*480 || h_low != 96*525 || v_low != 2*800 || frames != 1 || x != 0 || y != 0)
            $fatal(1, "Geometria incorrecta");

        for (int i = 0; i < 4; i++) begin
            control = 2'(i);
            @(negedge clk);
            case (i)
                0: if (symbol !== 10'b1101010100) $fatal(1, "Control 00");
                1: if (symbol !== 10'b0010101011) $fatal(1, "Control 01");
                2: if (symbol !== 10'b0101010100) $fatal(1, "Control 10");
                3: if (symbol !== 10'b1010101011) $fatal(1, "Control 11");
            endcase
        end
        active_tmds = 1;
        for (int i = 0; i < 2048; i++) begin
            data = 8'(i ^ (i >> 8));
            @(negedge clk);
            if (decode_tmds(symbol) !== data) $fatal(1, "Error de codificacion TMDS");
            accumulated += 2 * $countones(symbol) - 10;
            if (accumulated < -8 || accumulated > 8) $fatal(1, "Disparidad TMDS fuera de rango");
        end

        expect_rgb(319, 0, 24'h05392F);
        expect_rgb(112, 52, 24'hFFF3CC);
        for (int i = 0; i < 16; i++) begin
            position = 16'h8000 >> i;
            for (int j = 0; j < 16; j++)
                expect_rgb(140 + 24*j, 265, j == i ? 24'hFFE34F : 24'h10171A);
        end
        mode = 3'd2;
        expect_rgb(152, 378, 24'hFF7353); // Primera línea de la P de PAQUETE.
        verify_game();
        if ($value$plusargs("preview=%s", preview_path)) begin
            fd = $fopen(preview_path, "wb");
            if (fd == 0) $fatal(1, "No se pudo abrir la vista previa");
            $fwrite(fd, "P6\n640 480\n255\n");
            mode = 3'd1;
            position = 16'h0100;
            for (int py = 0; py < 480; py++)
                for (int px = 0; px < 640; px++) begin
                    draw_x = 10'(px);
                    draw_y = 10'(py);
                    #1;
                    $fwrite(fd, "%c%c%c", rgb[23:16], rgb[15:8], rgb[7:0]);
                end
            $fclose(fd);
        end
        $display("PASS: cuadro 640x480, TMDS, 16 posiciones, recepción, pérdida y victoria");
        $finish;
    end
endmodule


