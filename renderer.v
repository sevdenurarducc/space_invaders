`ifndef RENDERER_H
`define RENDERER_H
/*
  renderer.v — owner: Alperen — Round 4, 8
  What it does: Combines layers and draws score, lives and state messages.
  Inputs: hpos, vpos, display_on, in_alien, alien_row, sub_x, sub_y, alien_frame,
             ship_on, bullet_on, ab_on, explosion_on, score_bcd, lives, state
  Outputs: rgb ({b,g,r})
  Notes: Priority: bullets > text > explosion > alien > ship > ground > background.
             Alien color depends on formation row. Ground GROUND_Y = 230 (2 rows).
             Text uses 8x8 cells; HUD line 1, message line 17.
*/
module renderer(
  input  wire [8:0]  hpos, vpos,
  input  wire        display_on,
  input  wire        in_alien,
  input  wire [1:0]  alien_row,
  input  wire [3:0]  sub_x, sub_y,
  input  wire        alien_frame,
  input  wire        ship_on, bullet_on, ab_on,
  input  wire        explosion_on,     // white burst where an alien was hit
  input  wire [15:0] score_bcd,
  input  wire [1:0]  lives,
  input  wire [2:0]  state,
  output wire [2:0]  rgb
);
  localparam [8:0] GROUND_Y = 9'd230;
  localparam [5:0] HUD_LINE = 6'd1;
  localparam [5:0] MSG_LINE = 6'd17;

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

  // ---- Round 8: HUD and state messages ----
  wire [4:0] text_cell = hpos[7:3];
  wire [5:0] text_line = vpos[8:3];
  reg [4:0] ch;
  always @* begin
    ch = `CH_SP;
    if (text_line == HUD_LINE) begin
      case (text_cell)
        5'd1: ch = `CH_S;
        5'd2: ch = `CH_C;
        5'd3: ch = `CH_O;
        5'd4: ch = `CH_R;
        5'd5: ch = `CH_E;
        5'd7: ch = {1'b0, score_bcd[15:12]};
        5'd8: ch = {1'b0, score_bcd[11:8]};
        5'd9: ch = {1'b0, score_bcd[7:4]};
        5'd10: ch = {1'b0, score_bcd[3:0]};
        5'd24: ch = `CH_L;
        5'd25: ch = `CH_I;
        5'd26: ch = `CH_V;
        5'd27: ch = `CH_E;
        5'd28: ch = `CH_S;
        5'd30: ch = {3'b000, lives};
        default: ch = `CH_SP;
      endcase
    end else if (text_line == MSG_LINE && state == `GS_TITLE) begin
      case (text_cell)
        5'd10: ch = `CH_P;
        5'd11: ch = `CH_R;
        5'd12: ch = `CH_E;
        5'd13: ch = `CH_S;
        5'd14: ch = `CH_S;
        5'd16: ch = `CH_S;
        5'd17: ch = `CH_P;
        5'd18: ch = `CH_A;
        5'd19: ch = `CH_C;
        5'd20: ch = `CH_E;
        default: ch = `CH_SP;
      endcase
    end else if (text_line == MSG_LINE && state == `GS_GAME_OVER) begin
      case (text_cell)
        5'd11: ch = `CH_G;
        5'd12: ch = `CH_A;
        5'd13: ch = `CH_M;
        5'd14: ch = `CH_E;
        5'd16: ch = `CH_O;
        5'd17: ch = `CH_V;
        5'd18: ch = `CH_E;
        5'd19: ch = `CH_R;
        default: ch = `CH_SP;
      endcase
    end
  end

  wire text_on;
  font_rom font(
    .code(ch), .row(vpos[2:0]), .col(hpos[2:0]), .pixel(text_on)
  );

  assign rgb = !display_on          ? 3'b000 :
               (bullet_on || ab_on) ? 3'b111 :
               text_on              ? 3'b111 :
               explosion_on         ? 3'b111 :
               alien_on             ? alien_rgb :
               ship_on              ? 3'b010 :
               ground_on            ? 3'b010 :
                                      3'b000;
endmodule
`endif