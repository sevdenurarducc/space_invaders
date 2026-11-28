`ifndef EDGE_DETECT_H
`define EDGE_DETECT_H
/*
 edge_detect.v — sahibi: Mine — Tur 2
 Ne yapar : Giriş 0'dan 1'e geçtiğinde 1 saat vuruşu süren darbe üretir.
 Girişler : clk, in
 Çıkışlar : pulse
*/
module edge_detect(
 input wire clk,
 input wire in,
 output wire pulse
);
 reg in_d; // girişin bir önceki değeri
 initial in_d = 1'b0;
 always @(posedge clk)
 in_d <= in;
 assign pulse = in & ~in_d; // şimdi 1, önceden 0 → yeni basış
endmodule
`endif