`ifndef RENDERER_H
`define RENDERER_H
/*
  renderer.v — owner: Alperen — Round 4, 8
  What it does: Combines layers to generate pixel colors.
  Inputs: hpos, vpos, display_on, in_alien, alien_row, sub_x, sub_y,
             ship_on, bullet_on, ab_on, score_bcd, lives, state
  Outputs: rgb ({b,g,r})
  Notes: Priority: bullet > alien > ship > ground > background.
             Alien color depends on formation row. Ground GROUND_Y = 230 (2 rows).
             hpos, score_bcd, lives, and state are reserved for Round 8 drawings.
*/
module renderer(
  input  wire [8:0]  hpos, vpos,
  input  wire        display_on,
  input  wire        in_alien,
  input  wire [1:0]  alien_row,
  input  wire [3:0]  sub_x, sub_y,
  input  wire        alien_frame,
  input  wire        ship_on, bullet_on, ab_on,
  input  wire [15:0] score_bcd,
  input  wire [1:0]  lives,
  input  wire [2:0]  state,
  output wire [2:0]  rgb
);
  localparam [8:0] GROUND_Y = 9'd230;

  wire [1:0] alien_type = alien_row[1] ? 2'd2 : alien_row;
  wire [7:0] alien_bits;
  sprite_rom aliens_gfx(
    .alien_type(alien_type),
    .row(sub_y[2:0]),
    .frame_select(alien_frame),
    .bits(alien_bits)
  );

  // Transparent pixels allow the layer below to show through.
  wire alien_on = in_alien && !sub_x[3] && !sub_y[3] &&
                  alien_bits[3'd7 - sub_x[2:0]];
  wire ground_on = (vpos == GROUND_Y) || (vpos == GROUND_Y + 9'd1);

  reg [2:0] alien_rgb;
  always @* begin
    case (alien_row)
      2'd0:    alien_rgb = 3'b101;  // Purple
      2'd1:    alien_rgb = 3'b110;  // Cyan
      2'd2:    alien_rgb = 3'b011;  // Yellow
      default: alien_rgb = 3'b001;  // Red
    endcase
  end

  assign rgb = !display_on          ? 3'b000 :
               (bullet_on || ab_on) ? 3'b111 :
               alien_on             ? alien_rgb :
               ship_on              ? 3'b010 :
               ground_on            ? 3'b010 :
                                      3'b000;
endmodule
`endif