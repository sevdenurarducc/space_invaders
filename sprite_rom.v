`ifndef SPRITE_ROM_H
`define SPRITE_ROM_H
/*
  sprite_rom.v — owner: Alperen — Round 4, 8
  What it does: Alien patterns (3 types, 8x8). font_rom: 5x7 digits and letters (Round 8).
  Inputs: alien_type (top row 0, second row 1, bottom two rows 2), row, frame_select
  Outputs: bits (the 8-bit pattern for that row)
*/
module sprite_rom(
  input  wire [1:0] alien_type,
  input  wire [2:0] row,
  input  wire       frame_select,
  output reg  [7:0] bits
);
  // In each pattern row, bit 7 corresponds to the leftmost pixel, and bit 0 corresponds to the rightmost pixel.
  always @* begin
    case ({alien_type, row})
      // Top row: with antenna
      5'b00_000: bits = 8'b01000010;
      5'b00_001: bits = 8'b00100100;
      5'b00_010: bits = 8'b00111100;
      5'b00_011: bits = 8'b01111110;
      5'b00_100: bits = 8'b11011011;
      5'b00_101: bits = 8'b11111111;
      5'b00_110: bits = frame_select ? 8'b01100110 : 8'b00100100;
      5'b00_111: bits = frame_select ? 8'b00011000 : 8'b01000010;
      // Second row: with clamps
      5'b01_000: bits = 8'b00111100;
      5'b01_001: bits = 8'b01111110;
      5'b01_010: bits = 8'b11011011;
      5'b01_011: bits = 8'b01111110;
      5'b01_100: bits = 8'b10111101;
      5'b01_101: bits = 8'b11011011;
      5'b01_110: bits = frame_select ? 8'b10000001 : 8'b01000010;
      5'b01_111: bits = frame_select ? 8'b01000010 : 8'b00100100;
      // Bottom two rows: winged
      5'b10_000: bits = 8'b00011000;
      5'b10_001: bits = 8'b10011001;
      5'b10_010: bits = 8'b10111101;
      5'b10_011: bits = 8'b11111111;
      5'b10_100: bits = 8'b01100110;
      5'b10_101: bits = 8'b00111100;
      5'b10_110: bits = frame_select ? 8'b10100101 : 8'b01011010;
      5'b10_111: bits = frame_select ? 8'b01000010 : 8'b10000001;
      default:   bits = 8'b00000000;
    endcase
  end
endmodule
// ---- Round 8: character codes and 5x7 font ----
`define CH_A 5'd10
`define CH_C 5'd11
`define CH_E 5'd12
`define CH_G 5'd13
`define CH_I 5'd14
`define CH_L 5'd15
`define CH_M 5'd16
`define CH_O 5'd17
`define CH_P 5'd18
`define CH_R 5'd19
`define CH_S 5'd20
`define CH_V 5'd21
`define CH_SP 5'd31

module font_rom(
  input wire [4:0] code,
  input wire [2:0] row, col,
  output wire pixel
);
  // 8bitworkshop 32 bitten genis tablolari desteklemedigi icin
  // her karakter ikiye bolundu: top = satir 0-3, bot = satir 4-6.
  reg [19:0] top;
  reg [14:0] bot;
  always @* begin
    case (code)
      5'd0:  begin top = 20'b01110_10001_10011_10101; bot = 15'b11001_10001_01110; end
      5'd1:  begin top = 20'b00100_01100_00100_00100; bot = 15'b00100_00100_01110; end
      5'd2:  begin top = 20'b01110_10001_00001_00010; bot = 15'b00100_01000_11111; end
      5'd3:  begin top = 20'b11111_00010_00100_00010; bot = 15'b00001_10001_01110; end
      5'd4:  begin top = 20'b00010_00110_01010_10010; bot = 15'b11111_00010_00010; end
      5'd5:  begin top = 20'b11111_10000_11110_00001; bot = 15'b00001_10001_01110; end
      5'd6:  begin top = 20'b00110_01000_10000_11110; bot = 15'b10001_10001_01110; end
      5'd7:  begin top = 20'b11111_00001_00010_00100; bot = 15'b01000_01000_01000; end
      5'd8:  begin top = 20'b01110_10001_10001_01110; bot = 15'b10001_10001_01110; end
      5'd9:  begin top = 20'b01110_10001_10001_01111; bot = 15'b00001_00010_01100; end
      `CH_A: begin top = 20'b01110_10001_10001_11111; bot = 15'b10001_10001_10001; end
      `CH_C: begin top = 20'b01110_10001_10000_10000; bot = 15'b10000_10001_01110; end
      `CH_E: begin top = 20'b11111_10000_10000_11110; bot = 15'b10000_10000_11111; end
      `CH_G: begin top = 20'b01110_10001_10000_10111; bot = 15'b10001_10001_01111; end
      `CH_I: begin top = 20'b01110_00100_00100_00100; bot = 15'b00100_00100_01110; end
      `CH_L: begin top = 20'b10000_10000_10000_10000; bot = 15'b10000_10000_11111; end
      `CH_M: begin top = 20'b10001_11011_10101_10101; bot = 15'b10001_10001_10001; end
      `CH_O: begin top = 20'b01110_10001_10001_10001; bot = 15'b10001_10001_01110; end
      `CH_P: begin top = 20'b11110_10001_10001_11110; bot = 15'b10000_10000_10000; end
      `CH_R: begin top = 20'b11110_10001_10001_11110; bot = 15'b10100_10010_10001; end
      `CH_S: begin top = 20'b01111_10000_10000_01110; bot = 15'b00001_00001_11110; end
      `CH_V: begin top = 20'b10001_10001_10001_10001; bot = 15'b10001_01010_00100; end
      default: begin top = 20'd0; bot = 15'd0; end
    endcase
  end

  // Istenen satirin 5 bitini sec (satir 7 bos kalir).
  reg [4:0] line;
  always @* begin
    case (row)
      3'd0: line = top[19:15];
      3'd1: line = top[14:10];
      3'd2: line = top[9:5];
      3'd3: line = top[4:0];
      3'd4: line = bot[14:10];
      3'd5: line = bot[9:5];
      3'd6: line = bot[4:0];
      default: line = 5'd0;
    endcase
  end

  // 5 piksel 8'lik hucreye ortalanir: 1 bos + 5 piksel + 2 bos.
  wire [7:0] bits8 = {1'b0, line, 2'b00};
  assign pixel = bits8[3'd7 - col];
endmodule

`endif
