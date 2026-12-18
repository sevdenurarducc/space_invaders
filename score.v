`ifndef SCORE_H
`define SCORE_H
/*
  score.v — owner: Alperen — Round 8
  Four-digit BCD score. Row 0: 30, row 1: 20, rows 2/3: 10.
  Reset or new_game clears score; overflow wraps modulo 10000.
*/
module score(
  input wire clk, reset, new_game, kill,
  input wire [1:0] alien_row,
  output wire [15:0] score_bcd
);
  reg [3:0] d3, d2, d1;
  wire [3:0] add = (alien_row == 2'd0) ? 4'd3 :
                   (alien_row == 2'd1) ? 4'd2 : 4'd1;
  wire [3:0] tens_sum = d1 + add;
  always @(posedge clk) begin
    if (reset || new_game) begin
      d3 <= 4'd0;
      d2 <= 4'd0;
      d1 <= 4'd0;
    end else if (kill) begin
      if (tens_sum >= 4'd10) begin
        d1 <= tens_sum - 4'd10;
        if (d2 == 4'd9) begin
          d2 <= 4'd0;
          d3 <= (d3 == 4'd9) ? 4'd0 : d3 + 4'd1;
        end else
          d2 <= d2 + 4'd1;
      end else
        d1 <= tens_sum;
    end
  end
  assign score_bcd = {d3, d2, d1, 4'd0};
endmodule
`endif