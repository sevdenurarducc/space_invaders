`ifndef COLLISION_H
`define COLLISION_H
/*
  collision.v — sahibi: Sevde — Tur 5
  Ne yapar : Oyuncu mermisi -> uzaylı (kill, kill_index, pb_hit),
             uzaylı mermisi -> gemi (player_hit),
             uzaylılar zemine indi mi (aliens_landed).
  Girişler : clk, frame_tick, pb_active, pb_x, pb_y, form_x, form_y, alive,
             ab_active[2:0], ab_x[23:0], ab_y[23:0], player_x
  Çıkışlar : kill, kill_index, pb_hit, player_hit, aliens_landed
  Notlar   : Hücre = (pb_x - form_x) >> 4, (pb_y - form_y) >> 4 (Şefikullah'ın formülü).
             kill / pb_hit / player_hit: frame_tick'te hesaplanan 1 çevrimlik darbeler.
             Mermiler 1x4 piksel, konumları üst pikseli. Gemi 16x8, üst satırı 216.
             aliens_landed: en alttaki canlı satırın alt kenarı >= LAND_Y (230).
*/
module collision(
  input  wire        clk, frame_tick,
  input  wire        pb_active,
  input  wire [7:0]  pb_x, pb_y,
  input  wire signed [8:0] form_x,
  input  wire [7:0]  form_y,
  input  wire [31:0] alive,
  input  wire [2:0]  ab_active,        // 3 uzaylı mermisi slotu
  input  wire [23:0] ab_x, ab_y,        // slot i: [i*8 +: 8]
  input  wire [7:0]  player_x,
  output reg         kill,
  output reg  [4:0]  kill_index,
  output wire        pb_hit,
  output reg         player_hit,
  output wire        aliens_landed    // zemine inerse oyun biter
);
  localparam [8:0] SHIP_Y = 9'd216;   // player.v ile aynı olmalı
  localparam [8:0] LAND_Y = 9'd230;   // zemin çizgisi (renderer.v GROUND_Y)

  // ---------- (1) Oyuncu mermisi -> uzaylı ----------
  wire signed [10:0] rel_x = $signed({3'b000, pb_x}) -
                             $signed({{2{form_x[8]}}, form_x});
  wire [8:0] rel_y = {1'b0, pb_y} - {1'b0, form_y};

  wire in_form = (rel_x >= 11'sd0) && (rel_x < 11'sd128) && (rel_y < 9'd64);
  wire [4:0] idx = {rel_y[5:4], rel_x[6:4]};             // satır*8 + sütun
  wire pb_on_alien = pb_active && in_form && alive[idx]
                     && !rel_x[3] && !rel_y[3];          // uzaylının 8x8'i

  // ---------- (2) Uzaylı mermileri -> gemi ----------
  // Herhangi bir slotun mermisi gemiye değerse player_hit.
  function hits_ship;
    input       act;
    input [7:0] bx, by, px;
    reg   [8:0] dx;
    begin
      dx = {1'b0, bx} - {1'b0, px};
      hits_ship = act && (dx < 9'd16)
                  && ({1'b0, by} + 9'd3 >= SHIP_Y)
                  && ({1'b0, by} <= SHIP_Y + 9'd7);
    end
  endfunction

  wire ab_on_ship = hits_ship(ab_active[0], ab_x[7:0],   ab_y[7:0],   player_x) ||
                    hits_ship(ab_active[1], ab_x[15:8],  ab_y[15:8],  player_x) ||
                    hits_ship(ab_active[2], ab_x[23:16], ab_y[23:16], player_x);

  // ---------- (1)+(2): karede bir kez, 1 çevrimlik darbe ----------
  always @(posedge clk) begin
    kill       <= 1'b0;                 // varsayılan: darbe yok
    player_hit <= 1'b0;
    if (frame_tick) begin
      if (pb_on_alien) begin
        kill       <= 1'b1;
        kill_index <= idx;
      end
      if (ab_on_ship)
        player_hit <= 1'b1;
    end
  end

  assign pb_hit = kill;                 // mermi bir uzaylıya çarptı -> mermi kaybolur

  // ---------- (3) Uzaylılar zemine indi mi? ----------
  wire [3:0] row_alive = { |alive[31:24], |alive[23:16], |alive[15:8], |alive[7:0] };
  wire [8:0] bottom_off = row_alive[3] ? 9'd56 :
                          row_alive[2] ? 9'd40 :
                          row_alive[1] ? 9'd24 :
                          row_alive[0] ? 9'd8  : 9'd0;
  assign aliens_landed = (row_alive != 4'd0) &&
                         ({1'b0, form_y} + bottom_off >= LAND_Y);
endmodule
`endif
