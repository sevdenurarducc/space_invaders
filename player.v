`ifndef PLAYER_H
`define PLAYER_H

/*
    player.v — sahibi: Mine — Tur 2
    Ne yapar : Gemiyi sola/saga hareket ettirir,
               gemi pikselini uretir.
    Girisler : clk, reset, frame_tick, playing,
               btn_left, btn_right, hpos, vpos
    Cikislar : player_x, ship_on
    Notlar   : Gemi 16x8 piksel.
               Sadece frame_tick=1 ve playing=1 iken hareket eder.
               Hareket sinirlari 8..232.
*/

module player(
    input wire clk, reset, frame_tick,
    input wire playing,          // game_fsm: PLAY durumunda 1
    input wire btn_left, btn_right,
    input wire [8:0] hpos, vpos,
    output reg [7:0] player_x,
    output wire ship_on
);

    localparam [7:0] X_START = 8'd120;
    localparam [7:0] X_MIN   = 8'd8;
    localparam [7:0] X_MAX   = 8'd232;
    localparam [7:0] SPEED   = 8'd2;
    localparam [8:0] SHIP_Y  = 9'd216;

    // 1) HAREKET: karede bir kez
    always @(posedge clk) begin
        if (reset)
            player_x <= X_START;

        else if (frame_tick && playing) begin

            if (btn_left && !btn_right &&
                player_x > X_MIN)
                player_x <= player_x - SPEED;

            else if (btn_right && !btn_left &&
                     player_x < X_MAX)
                player_x <= player_x + SPEED;

            // Iki tusa birden basilirsa durur.
        end
    end

    // 2) CIZIM: Bu piksel gemide mi?

    wire [8:0] dx = hpos - {1'b0, player_x};
    wire [8:0] dy = vpos - SHIP_Y;

    wire in_box = (dx < 9'd16) && (dy < 9'd8);

    reg [15:0] row_bits;

    always @(*) begin
        case (dy[2:0])
            3'd0: row_bits = 16'b0000000110000000;
            3'd1: row_bits = 16'b0000001111000000;
            3'd2: row_bits = 16'b0000011111100000;
            3'd3: row_bits = 16'b0000011001100000;
            3'd4: row_bits = 16'b0011111111111100;
            3'd5: row_bits = 16'b0111111111111110;
            3'd6: row_bits = 16'b1111111111111111;
            default: row_bits = 16'b1111000000001111;
        endcase
    end

    assign ship_on = in_box &&
                     row_bits[4'd15 - dx[3:0]];

endmodule

`endif