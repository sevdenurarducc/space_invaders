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
  reg [34:0] glyph;
  always @* begin
    case (code)
      5'd0: glyph = 35'b01110_10001_10011_10101_11001_10001_01110;
      5'd1: glyph = 35'b00100_01100_00100_00100_00100_00100_01110;
      5'd2: glyph = 35'b01110_10001_00001_00010_00100_01000_11111;
      5'd3: glyph = 35'b11111_00010_00100_00010_00001_10001_01110;
      5'd4: glyph = 35'b00010_00110_01010_10010_11111_00010_00010;
      5'd5: glyph = 35'b11111_10000_11110_00001_00001_10001_01110;
      5'd6: glyph = 35'b00110_01000_10000_11110_10001_10001_01110;
      5'd7: glyph = 35'b11111_00001_00010_00100_01000_01000_01000;
      5'd8: glyph = 35'b01110_10001_10001_01110_10001_10001_01110;
      5'd9: glyph = 35'b01110_10001_10001_01111_00001_00010_01100;
      `CH_A: glyph = 35'b01110_10001_10001_11111_10001_10001_10001;
      `CH_C: glyph = 35'b01110_10001_10000_10000_10000_10001_01110;
      `CH_E: glyph = 35'b11111_10000_10000_11110_10000_10000_11111;
      `CH_G: glyph = 35'b01110_10001_10000_10111_10001_10001_01111;
      `CH_I: glyph = 35'b01110_00100_00100_00100_00100_00100_01110;
      `CH_L: glyph = 35'b10000_10000_10000_10000_10000_10000_11111;
      `CH_M: glyph = 35'b10001_11011_10101_10101_10001_10001_10001;
      `CH_O: glyph = 35'b01110_10001_10001_10001_10001_10001_01110;
      `CH_P: glyph = 35'b11110_10001_10001_11110_10000_10000_10000;
      `CH_R: glyph = 35'b11110_10001_10001_11110_10100_10010_10001;
      `CH_S: glyph = 35'b01111_10000_10000_01110_00001_00001_11110;
      `CH_V: glyph = 35'b10001_10001_10001_10001_10001_01010_00100;
      default: glyph = 35'd0;
    endcase
  end
  // Top row [34:30], left-to-right centered in the 8x8 cell.
  wire [34:0] shifted = glyph << (row * 5);
  wire [7:0] bits8 = {1'b0, shifted[34:30], 2'b00};
  assign pixel = bits8[3'd7 - col];
endmodule

`endif
