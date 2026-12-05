`ifndef SPRITE_ROM_H
`define SPRITE_ROM_H
/*
  sprite_rom.v — owner: Alperen — Round 4, 8
  What it does: Alien patterns (3 types, 8x8). Numbers (0–9) will be added in Round 8.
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
`endif