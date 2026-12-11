`ifndef BULLET_H
`define BULLET_H
/*
  bullet.v — sahibi: Mine — Tur 6
  Ne yapar : Oyuncu mermisinin durumunu, konumunu ve çizimini yönetir.
  Notlar   : active = 0 (READY), active = 1 (FLYING).
             Mermi 1x4 pikseldir. (x, y) merminin üst pikselidir.
*/
module bullet(
  input  wire       clk, reset, frame_tick,
  input  wire       playing,
  input  wire       fire_pulse, hit,
  input  wire [7:0] player_x,
  input  wire [8:0] hpos, vpos,
  output reg        active,
  output reg  [7:0] x, y,
  output wire       bullet_on
);
  localparam [7:0] START_Y = 8'd212;  // Gemi 216. satırda başlar.
  localparam [7:0] X_OFF   = 8'd7;    // Geminin ucundaki sol piksel.
  localparam [7:0] SPEED   = 8'd4;    // Kare başına 4 piksel.

  always @(posedge clk) begin
    if (reset || !playing || hit)
      active <= 1'b0;
    else if (!active) begin
      if (fire_pulse) begin
        active <= 1'b1;
        x      <= player_x + X_OFF;
        y      <= START_Y;
      end
    end else if (frame_tick) begin
      if (y < SPEED)
        active <= 1'b0;
      else
        y <= y - SPEED;
    end
  end

  wire [8:0] dy = vpos - {1'b0, y};
  assign bullet_on = active && (hpos == {1'b0, x}) && (dy < 9'd4);
endmodule
`endif
