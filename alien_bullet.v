`ifndef ALIEN_BULLET_H
`define ALIEN_BULLET_H

/*
  alien_bullet.v — sahibi: Şefikullah — Tur 7

  Ne yapar : Rastgele bir sütundaki en alttaki
             canlı uzaylıdan mermi çıkarır.
             Aynı anda en fazla 3 mermi (3 slot).

  Girişler : clk, reset, frame_tick, playing,
             hit, rnd, form_x, form_y, alive,
             hpos, vpos.

  Çıkışlar : active[2:0], x[23:0], y[23:0], ab_on.

  Notlar   : Slot i: active[i], x[i*8 +: 8], y[i*8 +: 8].
             active[i] = 0: READY, 1: FLYING
             FIRE_GAP karede bir, boş slot varsa
             ilk boş slottan ateş edilir.
             hit (gemi vuruldu) tüm mermileri siler.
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

    output reg  [2:0]  active,
    output reg  [23:0] x, y,
    output wire        ab_on
);

    // 1. Sabitler

    localparam [7:0] FIRE_GAP = 8'd30;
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

    // 4. İlk boş slot

    wire       any_free = ~&active;
    wire [1:0] free_slot =
        !active[0] ? 2'd0 :
        !active[1] ? 2'd1 :
                     2'd2;

    // 5. Bekleme sayacı ve slotların hareketi

    reg [7:0] wait_cnt;
    integer i;

    always @(posedge clk) begin

        if (reset || !playing) begin
            active   <= 3'b000;
            wait_cnt <= 8'd0;
        end

        else if (hit) begin
            active <= 3'b000;
        end

        else if (frame_tick) begin

            // FLYING: her aktif mermi aşağı iner
            for (i = 0; i < 3; i = i + 1) begin
                if (active[i]) begin
                    if (y[i*8 +: 8] >= END_Y)
                        active[i] <= 1'b0;
                    else
                        y[i*8 +: 8] <= y[i*8 +: 8] + SPEED;
                end
            end

            // READY: bekleme dolunca boş slottan ateş
            if (wait_cnt < FIRE_GAP)
                wait_cnt <= wait_cnt + 8'd1;

            else if (any_free && col_alive) begin
                active[free_slot]      <= 1'b1;
                x[free_slot*8 +: 8]    <= start_x[7:0];
                y[free_slot*8 +: 8]    <= start_y;
                wait_cnt               <= 8'd0;
            end

        end
    end

    // 6. Mermilerin çizimi

    wire [8:0] dy0 = vpos - {1'b0, y[7:0]};
    wire [8:0] dy1 = vpos - {1'b0, y[15:8]};
    wire [8:0] dy2 = vpos - {1'b0, y[23:16]};

    assign ab_on =
        (active[0] && (hpos == {1'b0, x[7:0]})   && (dy0 < 9'd4)) ||
        (active[1] && (hpos == {1'b0, x[15:8]})  && (dy1 < 9'd4)) ||
        (active[2] && (hpos == {1'b0, x[23:16]}) && (dy2 < 9'd4));

endmodule

`endif
