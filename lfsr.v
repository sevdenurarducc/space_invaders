
`ifndef LFSR_H
`define LFSR_H

/*
  lfsr.v — sahibi: Şefikullah — Tur 7
  Ne yapar : 8 bitlik LFSR ile sözde rastgele
             sayı üretir.
  Girişler : clk, reset
  Çıkışlar : rnd
  Notlar   : Polinom x^8 + x^6 + x^5 + x^4 + 1.
             255 farklı sıfır dışı değer üretir.
*/

module lfsr(
    input wire clk, reset,
    output reg [7:0] rnd
);

    localparam [7:0] SEED = 8'hA5;

    always @(posedge clk) begin

        if (reset || rnd == 8'd0)
            rnd <= SEED;

        else
            rnd <= {rnd[6:0],
                    rnd[7] ^ rnd[5] ^ rnd[4] ^ rnd[3]};

    end

endmodule

`endif
