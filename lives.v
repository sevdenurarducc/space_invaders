`ifndef LIVES_H
`define LIVES_H
/*
  lives.v — sahibi: Sevde — Tur 5
  Ne yapar : Can sayacı. Yeni oyunda 3, player_hit'te 1 azalır, 0'da durur.
  Girişler : clk, reset, new_game, player_hit
  Çıkışlar : lives
  Notlar   : player_hit tek çevrimlik darbe olmalı. Üst modülde sadece
             PLAY durumundaki vuruşlar gönderilir (player_hit && playing).
*/
module lives(
  input  wire       clk, reset, new_game, player_hit,
  output reg  [1:0] lives
);
  always @(posedge clk) begin
    if (reset || new_game)
      lives <= 2'd3;
    else if (player_hit && lives != 2'd0)
      lives <= lives - 2'd1;
  end
endmodule
`endif
