`ifndef DEBOUNCE_H
`define DEBOUNCE_H

/*
    debounce.v — sahibi: Mine — Tur 2
    Ne yapar : Tuş titreşimini temizler. Giriş 16384 saat vuruşu (~3 ms)
               boyunca kesintisiz yeni değerde kalırsa çıkış o değere geçer.
    Girişler : clk, in
    Çıkışlar : out
*/

module debounce(
    input wire clk,
    input wire in,
    output reg out
);

    parameter N = 14;             // 2^14 = 16384 vuruş
    reg [N-1:0] cnt;              //counter 

    initial begin out = 1'b0; cnt = 0; end

    always @(posedge clk) begin
        if (in == out)
            cnt <= 0;             // fark yok → sayaç sıfır
        else if (cnt == {N{1'b1}}) begin
            out <= in;            // yeni değeri kabul et
            cnt <= 0;
        end else
            cnt <= cnt + 1'b1;    // farklı, saymaya devam
    end

endmodule

`endif