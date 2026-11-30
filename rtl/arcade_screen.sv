module arcade_screen(
    input logic [9:0] x, y,
    input logic [15:0] pos,
    input logic [2:0] led_mode, score_l, score_r,
    input logic win_l,
    output logic [23:0] rgb
);
    timeunit 1ns;
    timeprecision 1ps;
    localparam logic [71:0] TITLE = "Chip UdeC";

    function automatic logic [34:0] font(input logic [7:0] ch);
        case (ch)
            "0": font = 35'b01110_10001_10011_10101_11001_10001_01110;
            "1": font = 35'b00100_01100_00100_00100_00100_00100_01110;
            "2": font = 35'b01110_10001_00001_00010_00100_01000_11111;
            "3": font = 35'b11110_00001_00001_01110_00001_00001_11110;
            "4": font = 35'b00010_00110_01010_10010_11111_00010_00010;
            "5": font = 35'b11111_10000_10000_11110_00001_00001_11110;
            "C": font = 35'b01111_10000_10000_10000_10000_10000_01111;
            "h": font = 35'b10000_10000_10110_11001_10001_10001_10001;
            "i": font = 35'b00100_00000_01100_00100_00100_00100_01110;
            "P": font = 35'b11110_10001_10001_11110_10000_10000_10000;
            "p": font = 35'b00000_00000_11110_10001_11110_10000_10000;
            "U": font = 35'b10001_10001_10001_10001_10001_10001_01110;
            "d": font = 35'b00001_00001_01101_10011_10001_10001_01111;
            "e": font = 35'b00000_00000_01110_10001_11111_10000_01110;
            "J": font = 35'b00111_00010_00010_00010_10010_10010_01100;
            "G": font = 35'b01110_10001_10000_10111_10001_10001_01110;
            "A": font = 35'b01110_10001_10001_11111_10001_10001_10001;
            "N": font = 35'b10001_11001_10101_10011_10001_10001_10001;
            "O": font = 35'b01110_10001_10001_10001_10001_10001_01110;
            "S": font = 35'b01111_10000_10000_01110_00001_00001_11110;
            "Q": font = 35'b01110_10001_10001_10001_10101_10010_01101;
            "E": font = 35'b11111_10000_10000_11110_10000_10000_11111;
            "B": font = 35'b11110_10001_10001_11110_10001_10001_11110;
            "T": font = 35'b11111_00100_00100_00100_00100_00100_00100;
            "-": font = 35'b00000_00000_00000_11111_00000_00000_00000;
            "M": font = 35'b10001_11011_10101_10101_10001_10001_10001;
            "K": font = 35'b10001_10010_10100_11000_10100_10010_10001;
            "R": font = 35'b11110_10001_10001_11110_10100_10010_10001;
            "I": font = 35'b01110_00100_00100_00100_00100_00100_01110;
            "D": font = 35'b11110_10001_10001_10001_10001_10001_11110;
            ":": font = 35'b00000_00100_00100_00000_00100_00100_00000;
            default: font = '0;
        endcase
    endfunction

    function automatic logic font_pixel(
        input logic [7:0] ch, input logic [2:0] col, row
    );
        logic [34:0] bitmap;
        bitmap = font(ch);
        if (col < 5 && row < 7)
            return bitmap[34 - (5 * row + col)];
        return 1'b0;
    endfunction

    localparam logic [143:0] RECEIVED = "PAQUETES RECIBIDOS";
    localparam logic [143:0] IDLE_TEXT = "    BTNC START    ";
    localparam logic [143:0] SEND_TEXT = "   EN TRANSITO    ";
    localparam logic [143:0] LOSS_TEXT = "  PAQUETE PERDIDO ";
    localparam logic [143:0] WIN_TEXT = "     GANA J1      ";
    localparam logic [23:0] PCB = 24'h05392F, TRACE = 24'h976335, GOLD = 24'hDEA45D;
    localparam logic [23:0] INK = 24'h10171A, IVORY = 24'hFFF3CC;
    localparam logic [23:0] CYAN = 24'h3AF0E4, CORAL = 24'hFF7353, PACKET = 24'hFFE34F;

    logic [7:0] ch;
    logic [23:0] text_color;
    logic [9:0] dx, dy, pin_offset, edge_x, edge_y;
    logic [4:0] index, cell_x;
    logic [2:0] glyph_col, glyph_row;
    logic [3:0] slot;
    logic in_chip, left_chip;

    always_comb begin
        rgb = PCB;
        ch = " ";
        text_color = IVORY;
        dx = '0;
        dy = '0;
        index = '0;
        glyph_col = '0;
        glyph_row = '0;
        slot = '0;
        cell_x = '0;
        pin_offset = '0;

        // Pistas simétricas a 45 grados y vías cuadradas en los extremos.
        edge_x = (x < 320) ? x : 10'd639-x;
        edge_y = (y < 240) ? y : 10'd479-y;
        if ((edge_x < 42 && edge_y >= 18 && edge_y < 21) ||
            (edge_x >= 42 && edge_x < 80 &&
             edge_y >= edge_x-24 && edge_y < edge_x-21) ||
            (edge_x >= 80 && edge_x < 116 && edge_y >= 56 && edge_y < 59) ||
            (edge_x >= 112 && edge_x < 119 && edge_y >= 54 && edge_y < 61))
            rgb = TRACE;
        if (edge_x >= 114 && edge_x < 117 && edge_y >= 56 && edge_y < 59) rgb = PCB;

        // Bus de 16 celdas de 24 píxeles, conectado a ambos chips.
        if (x >= 103 && x < 537 && y >= 263 && y < 269) rgb = GOLD;
        if (x >= 128 && x < 512 && y >= 254 && y < 278) begin
            dx = x - 128;
            dy = y - 254;
            slot = 4'(dx / 24);
            cell_x = 5'(dx % 24);
            if (cell_x >= 2 && cell_x < 22) begin
                rgb = INK;
                if (cell_x == 2 || cell_x == 21 || dy == 0 || dy == 23) rgb = GOLD;
                if (cell_x >= 4 && cell_x < 20 && dy >= 2 && dy < 22 &&
                    led_mode == 3'd1 && pos[4'd15-slot]) rgb = PACKET;
            end
        end

        left_chip = x < 320;
        in_chip = (x >= 20 && x < 108) || (x >= 532 && x < 620);
        if (in_chip) begin
            dx = left_chip ? x-20 : x-532;
            pin_offset = dx % 12;
            if (((y >= 218 && y < 232) || (y >= 300 && y < 314)) &&
                dx >= 8 && dx < 80 && pin_offset >= 8) rgb = GOLD;
            if (y >= 232 && y < 300) begin
                rgb = INK;
                if ((dx < 12 || dx >= 76) && ((y < 236) || (y >= 296)))
                    rgb = left_chip ? CYAN : CORAL;
                if (dx >= 20 && dx < 68 && y >= 252 && y < 280) begin
                    dx = dx - 20;
                    dy = y - 252;
                    glyph_col = 3'((dx >> 2) % 6);
                    glyph_row = 3'(dy >> 2);
                    ch = dx < 24 ? "J" : (left_chip ? "1" : "2");
                end
            end
        end

        if (x >= 104 && x < 536 && y >= 52 && y < 108) begin
            dx = x - 104; dy = y - 52;
            index = 5'(dx / 48);
            glyph_col = 3'((dx >> 3) % 6); glyph_row = 3'(dy >> 3);
            ch = TITLE[8 * (5'd8 - index) +: 8];
        end else if (x >= 158 && x < 482 && y >= 126 && y < 147) begin
            dx = x - 158; dy = y - 126;
            index = 5'(dx / 18);
            glyph_col = 3'((dx / 3) % 6); glyph_row = 3'(dy / 3);
            ch = RECEIVED[8 * (5'd17 - index) +: 8];
            text_color = GOLD;
        end else if (x >= 164 && x < 476 && y >= 161 && y < 189) begin
            dx = x - 164; dy = y - 161;
            index = 5'(dx / 24);
            glyph_col = 3'((dx >> 2) % 6); glyph_row = 3'(dy >> 2);
            if (index < 5) text_color = CYAN;
            if (index > 7) text_color = CORAL;
            case (index)
                0, 11: ch = "J";
                1: ch = "1";
                3, 8: ch = "0";
                4: ch = "0" + {5'b0, score_l};
                6: ch = "-";
                9: ch = "0" + {5'b0, score_r};
                12: ch = "2";
                default: ch = " ";
            endcase
        end else if (x >= 104 && x < 536 && y >= 378 && y < 406) begin
            dx = x - 104; dy = y - 378;
            index = 5'(dx / 24);
            glyph_col = 3'((dx >> 2) % 6); glyph_row = 3'(dy >> 2);
            case (led_mode)
                3'd0: ch = IDLE_TEXT[8 * (5'd17-index) +: 8];
                3'd2, 3'd3: begin
                    ch = LOSS_TEXT[8 * (5'd17-index) +: 8];
                    text_color = CORAL;
                end
                3'd4: begin
                    ch = WIN_TEXT[8 * (5'd17-index) +: 8];
                    if (index == 11 && !win_l) ch = "2";
                    text_color = win_l ? CYAN : CORAL;
                end
                default: ch = SEND_TEXT[8 * (5'd17-index) +: 8];
            endcase
        end
        if (font_pixel(ch, glyph_col, glyph_row)) rgb = text_color;
    end
endmodule
