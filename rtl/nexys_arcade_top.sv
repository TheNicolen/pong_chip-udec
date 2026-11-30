module nexys_arcade_top(
    input logic clk, btnC, btnL, btnR, btnU,
    output logic [2:0] hdmi_tx_p, hdmi_tx_n,
    output logic hdmi_tx_clk_p, hdmi_tx_clk_n
);
    timeunit 1ns;
    timeprecision 1ps;
    logic pixel_clk, serial_clk, video_reset, btn_reset, game_reset;
    logic pulse_c, pulse_l, pulse_r;
    logic load_l, load_r, inc, dec, at0, at1, at2, at13, at14, at15;
    logic tick, speed_load, point_l, point_r, score_clr, pause_start, pause_done;
    logic win_l, win_r, show_result;
    logic [1:0] speed_sel;
    logic [2:0] score_l, score_r, led_mode, frame_score_l, frame_score_r, frame_mode;
    logic [15:0] pos, frame_pos;
    logic frame_win_l;
    logic [9:0] x, y;
    logic active_video, hsync, vsync, frame_end;
    logic active_pipe, hsync_pipe, vsync_pipe;
    logic [23:0] rgb, rgb_pipe;

    video_clock clocking_video(.clk_100(clk), .pixel_clk(pixel_clk),
        .serial_clk(serial_clk), .pixel_reset(video_reset));

    reset_sync reset_button(.clk(pixel_clk), .btn(btnU), .rst(btn_reset));
    always_comb game_reset = video_reset || btn_reset;
    btn_pulse #(.DEB(252_000)) center(.clk(pixel_clk), .rst(game_reset), .btn(btnC), .pulse(pulse_c));
    btn_pulse #(.DEB(252_000)) left_pad(.clk(pixel_clk), .rst(game_reset), .btn(btnL), .pulse(pulse_l));
    btn_pulse #(.DEB(252_000)) right_pad(.clk(pixel_clk), .rst(game_reset), .btn(btnR), .pulse(pulse_r));

    pingpong_fsm control(
        .clk(pixel_clk), .rst(game_reset), .btnC(pulse_c), .btnL(pulse_l), .btnR(pulse_r),
        .tick(tick), .pause_done(pause_done), .winL(win_l), .winR(win_r),
        .at0(at0), .at1(at1), .at2(at2), .at13(at13), .at14(at14), .at15(at15),
        .score_clr(score_clr), .point_L(point_l), .point_R(point_r), .pause_start(pause_start),
        .pos_load_L(load_l), .pos_load_R(load_r), .pos_inc(inc), .pos_dec(dec),
        .speed_sel(speed_sel), .speed_load(speed_load), .led_mode(led_mode), .show_result(show_result)
    );
    pos_fsm position(
        .clk(pixel_clk), .rst(game_reset), .load_L(load_l), .load_R(load_r), .inc(inc), .dec(dec),
        .led_pos(pos), .at0(at0), .at1(at1), .at2(at2), .at13(at13), .at14(at14), .at15(at15)
    );
    speed_tick #(.P1(3_150_000), .P2(2_100_000), .P3(1_575_000)) ball_speed(
        .clk(pixel_clk), .rst(game_reset), .speed_sel(speed_sel), .speed_load(speed_load), .tick(tick)
    );
    score_keeper score(
        .clk(pixel_clk), .rst(game_reset), .score_clr(score_clr), .point_L(point_l), .point_R(point_r),
        .scoreL(score_l), .scoreR(score_r), .winL(win_l), .winR(win_r)
    );
    pause_timer #(.DIV(25_200_000)) point_pause(
        .clk(pixel_clk), .rst(game_reset), .pause_start(pause_start), .pause_done(pause_done)
    );

    video_timing raster(.pixel_clk(pixel_clk), .reset(video_reset), .x(x), .y(y),
        .active_video(active_video), .hsync(hsync), .vsync(vsync), .frame_end(frame_end));

    // Captura en blanking para mantener una imagen coherente durante todo el cuadro.
    always_ff @(posedge pixel_clk) begin
        if (video_reset) begin
            {frame_score_l, frame_score_r, frame_mode, frame_win_l} <= '0;
            frame_pos <= 16'h8000;
        end else if (frame_end) begin
            frame_score_l <= score_l;
            frame_score_r <= score_r;
            frame_mode <= led_mode;
            frame_win_l <= win_l;
            frame_pos <= pos;
        end

        if (video_reset) begin
            {active_pipe, hsync_pipe, vsync_pipe, rgb_pipe} <= '0;
        end else begin
            {active_pipe, hsync_pipe, vsync_pipe, rgb_pipe} <= {active_video, hsync, vsync, rgb};
        end
    end

    arcade_screen screen(.x(x), .y(y), .pos(frame_pos), .led_mode(frame_mode),
        .score_l(frame_score_l), .score_r(frame_score_r), .win_l(frame_win_l), .rgb(rgb));
    hdmi_video_out hdmi(
        .pixel_clk(pixel_clk), .serial_clk(serial_clk), .reset(video_reset),
        .active_video(active_pipe), .hsync(hsync_pipe), .vsync(vsync_pipe), .rgb(rgb_pipe),
        .hdmi_tx_p(hdmi_tx_p), .hdmi_tx_n(hdmi_tx_n),
        .hdmi_tx_clk_p(hdmi_tx_clk_p), .hdmi_tx_clk_n(hdmi_tx_clk_n)
    );
endmodule

