
`ifndef ALIEN_FORMATION_H
`define ALIEN_FORMATION_H

/*
  alien_formation.v — sahibi: Şefikullah — Tur 3, 7

  Ne yapar : 4x8 uzaylı formasyonu, hareket FSM'si,
             hızlanma ve dinamik sınır kontrolü.

  Girişler : clk, reset, frame_tick, playing,
             new_game, next_level, kill,
             kill_index, hpos, vpos.

  Çıkışlar : form_x, form_y, alive, aliens_left,
             in_alien, alien_row, alien_col,
             sub_x, sub_y.

  Notlar   : Hücre 16x16, uzaylı 8x8.
             İndeks = satır*8 + sütun.
             form_x 9 bit signed.
             Hız = aliens_left/4 + 1 karede bir adım.
             Sınırlar canlı sütunlara göre hesaplanır.
*/

module alien_formation(
    input  wire        clk, reset, frame_tick,
    input  wire        playing,
    input  wire        new_game,
    input  wire        next_level,
    input  wire        kill,
    input  wire [4:0]  kill_index,
    input  wire [8:0]  hpos, vpos,

    output reg signed [8:0] form_x,
    output reg [7:0]   form_y,
    output reg [31:0]  alive,
    output reg [5:0]   aliens_left,

    output wire        in_alien,
    output wire [1:0]  alien_row,
    output wire [2:0]  alien_col,
    output wire [3:0]  sub_x, sub_y
);

    // 1. Formasyon sabitleri

    localparam signed [8:0] START_X = 9'sd64;
    localparam        [7:0] START_Y = 8'd32;

    localparam signed [8:0] X_MIN = 9'sd8;
    localparam signed [8:0] X_MAX = 9'sd120;

    localparam signed [8:0] STEP_X = 9'sd2;
    localparam        [7:0] STEP_Y = 8'd8;

    // 2. Hareket FSM durumlari

    localparam [1:0] MOVE_RIGHT = 2'd0,
                     DOWN_R     = 2'd1,
                     MOVE_LEFT  = 2'd2,
                     DOWN_L     = 2'd3;

    reg [1:0] state;

    // 3. Canli sutunlari belirle

    wire [7:0] live_cols;

    genvar c;

    generate
        for (c = 0; c < 8; c = c + 1) begin : column_check
            assign live_cols[c] = alive[c]    |
                                  alive[8+c]  |
                                  alive[16+c] |
                                  alive[24+c];
        end
    endgenerate

    // 4. Dinamik sag ve sol sinirlar

    wire signed [8:0] right_limit =
        live_cols[7] ? 9'sd120 :
        live_cols[6] ? 9'sd136 :
        live_cols[5] ? 9'sd152 :
        live_cols[4] ? 9'sd168 :
        live_cols[3] ? 9'sd184 :
        live_cols[2] ? 9'sd200 :
        live_cols[1] ? 9'sd216 :
        live_cols[0] ? 9'sd232 :
                       X_MAX;

    wire signed [8:0] left_limit =
        live_cols[0] ?   9'sd8  :
        live_cols[1] ?  -9'sd8  :
        live_cols[2] ?  -9'sd24 :
        live_cols[3] ?  -9'sd40 :
        live_cols[4] ?  -9'sd56 :
        live_cols[5] ?  -9'sd72 :
        live_cols[6] ?  -9'sd88 :
        live_cols[7] ?  -9'sd104:
                         X_MIN;

    // 5. Piksel ve hucre hesaplamalari

    wire signed [10:0] rel_x =
        $signed({2'b00, hpos}) -
        $signed({{2{form_x[8]}}, form_x});

    wire [8:0] rel_y =
        vpos - {1'b0, form_y};

    wire in_form =
        (rel_x >= 11'sd0) &&
        (rel_x < 11'sd128) &&
        (rel_y < 9'd64);

    assign alien_col = rel_x[6:4];
    assign alien_row = rel_y[5:4];

    assign sub_x = rel_x[3:0];
    assign sub_y = rel_y[3:0];

    wire [4:0] idx = {alien_row, alien_col};

    assign in_alien = in_form &&
                      alive[idx] &&
                      !sub_x[3] &&
                      !sub_y[3];

    // 6. Hareket hizi

    wire [3:0] move_limit =
        aliens_left[5:2] + 4'd1;

    reg [3:0] move_cnt;

    wire move_tick =
        playing &&
        frame_tick &&
        (aliens_left != 6'd0) &&
        (move_cnt >= move_limit - 4'd1);

    always @(posedge clk) begin

        if (reset || new_game || next_level)
            move_cnt <= 4'd0;

        else if (playing && frame_tick &&
                 (aliens_left != 6'd0)) begin

            if (move_tick)
                move_cnt <= 4'd0;
            else
                move_cnt <= move_cnt + 4'd1;

        end
    end

    // 7. Reset, vurulma ve hareket FSM'si

    always @(posedge clk) begin

        if (reset || new_game || next_level) begin

            form_x      <= START_X;
            form_y      <= START_Y;
            alive       <= 32'hFFFF_FFFF;
            aliens_left <= 6'd32;
            state       <= MOVE_RIGHT;

        end else begin

            // Vurulan uzayliyi kaldir

            if (kill && alive[kill_index]) begin
                alive[kill_index] <= 1'b0;
                aliens_left <= aliens_left - 6'd1;
            end

            // Hareket FSM'si

            if (move_tick) begin

                case (state)

                    MOVE_RIGHT: begin

                        if (form_x == right_limit)
                            state <= DOWN_R;
                        else
                            form_x <= form_x + STEP_X;

                    end

                    DOWN_R: begin

                        form_y <= form_y + STEP_Y;
                        state <= MOVE_LEFT;

                    end

                    MOVE_LEFT: begin

                        if (form_x == left_limit)
                            state <= DOWN_L;
                        else
                            form_x <= form_x - STEP_X;

                    end

                    DOWN_L: begin

                        form_y <= form_y + STEP_Y;
                        state <= MOVE_RIGHT;

                    end

                    default:
                        state <= MOVE_RIGHT;

                endcase
            end
        end
    end

endmodule
`endif
