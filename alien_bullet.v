
`ifndef ALIEN_BULLET_H
`define ALIEN_BULLET_H

/*
  alien_bullet.v — sahibi: Şefikullah — Tur 7

  Ne yapar : Rastgele bir sütundaki en alttaki
             canlı uzaylıdan mermi çıkarır.

  Girişler : clk, reset, frame_tick, playing,
             hit, rnd, form_x, form_y, alive,
             hpos, vpos.

  Çıkışlar : active, x, y, ab_on.

  Notlar   : Aynı anda tek mermi.
             active = 0: READY
             active = 1: FLYING
             Mermi 1x4 piksel.
             Karede 2 piksel aşağı iner.
*/

module alien_bullet(
    input wire         clk, reset, frame_tick,
    input wire         playing,
    input wire         hit,
    input wire [7:0]   rnd,
    input wire signed [8:0] form_x,
    input wire [7:0]   form_y,
    input wire [31:0]  alive,
    input wire [8:0]   hpos, vpos,

    output reg         active,
    output reg [7:0]   x, y,
    output wire        ab_on
);

    // 1. Sabitler

    localparam [7:0] FIRE_GAP = 8'd60;
    localparam [7:0] SPEED    = 8'd2;
    localparam [7:0] END_Y    = 8'd226;

    // 2. Rastgele sütun seçimi

    wire [2:0] col = rnd[2:0];

    wire r0 = alive[{2'd0, col}];
    wire r1 = alive[{2'd1, col}];
    wire r2 = alive[{2'd2, col}];
    wire r3 = alive[{2'd3, col}];

    wire col_alive = r0 | r1 | r2 | r3;

    // En alttaki canlı uzaylı

    wire [1:0] low_row =
        r3 ? 2'd3 :
        r2 ? 2'd2 :
        r1 ? 2'd1 :
             2'd0;

    // 3. Merminin başlangıç konumu

    wire [8:0] start_x =
        form_x + {2'b00, col, 4'd4};

    wire [7:0] start_y =
        form_y + {2'b00, low_row, 4'd8};

    // 4. Bekleme sayacı ve hareket FSM'si

    reg [7:0] wait_cnt;

    always @(posedge clk) begin

        if (reset || !playing) begin
            active   <= 1'b0;
            wait_cnt <= 8'd0;
        end

        else if (hit) begin
            active <= 1'b0;
        end

        // READY

        else if (!active) begin

            if (frame_tick) begin

                if (wait_cnt < FIRE_GAP)
                    wait_cnt <= wait_cnt + 8'd1;

                else if (col_alive) begin
                    active   <= 1'b1;
                    x        <= start_x[7:0];
                    y        <= start_y;
                    wait_cnt <= 8'd0;
                end

            end
        end

        // FLYING

        else if (frame_tick) begin

            if (y >= END_Y)
                active <= 1'b0;

            else
                y <= y + SPEED;

        end
    end

    // 5. Merminin çizimi

    wire [8:0] dy = vpos - {1'b0, y};

    assign ab_on =
        active &&
        (hpos == {1'b0, x}) &&
        (dy < 9'd4);

endmodule

`endif
