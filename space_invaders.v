/*
  space_invaders.v — sahibi: Sevde — Tur 1, 6, 9
  Ne yapar : Ana dosya, tüm modülleri bağlar. (Planda adı space_invaders_top.v.)
  Notlar   : 8bitworkshop üst modül olarak "top" adını kullanır.
             frame_tick ve game_fsm hazır (Tur 1); tek başına testi: test_game_fsm_top.v
*/

`include "hvsync_generator.v"
`include "frame_tick.v"
`include "game_fsm.v"
`include "collision.v"
`include "lives.v"
`include "edge_detect.v"
`include "debounce.v"
`include "player.v"
`include "bullet.v"
`include "alien_formation.v"
`include "alien_bullet.v"
`include "lfsr.v"
`include "sprite_rom.v"
`include "renderer.v"
`include "score.v"

module top(clk, reset, hsync, vsync, rgb, switches_p1);

  input clk, reset;
  input [7:0] switches_p1;

  output hsync, vsync;
  output [2:0] rgb;

  wire display_on;
  wire [8:0] hpos;
  wire [8:0] vpos;

  hvsync_generator hvsync_gen(
    .clk(clk),
    .reset(reset),
    .hsync(hsync),
    .vsync(vsync),
    .display_on(display_on),
    .hpos(hpos),
    .vpos(vpos)
  );

  // ---- Mine - Tur 2: frame tick bağlantısı ----

  wire frame_tick;

  frame_tick frame_tick_inst(
    .clk(clk),
    .reset(reset),
    .hpos(hpos),
    .vpos(vpos),
    .tick(frame_tick)
  );

  // ---- Mine - Tur 2: tuşlar ----

  wire btn_left  = switches_p1[0];
  wire btn_right = switches_p1[1];
  wire btn_fire  = switches_p1[4];

  // ---- Mine - Tur 2: ateş tuşu ----
  // fire_pulse Tur 5'te mermiye bağlanacak.

  wire btn_fire_db, fire_pulse;

  debounce fire_db(
    .clk(clk),
    .in(btn_fire),
    .out(btn_fire_db)
  );

  edge_detect fire_ed(
    .clk(clk),
    .in(btn_fire_db),
    .pulse(fire_pulse)
  );

  // ---- Mine - Tur 2: gemi ----

  wire [7:0] player_x;
  wire ship_on;

  player player_inst(
    .clk(clk),
    .reset(reset),
    .frame_tick(frame_tick),
    .playing(1'b1),   // GEÇİCİ: game_fsm bağlanınca .playing(playing) olacak
    .btn_left(btn_left),
    .btn_right(btn_right),
    .hpos(hpos),
    .vpos(vpos),
    .player_x(player_x),
    .ship_on(ship_on)
  );

  // TODO (Tur 2-9): modüller sırası gelince buraya bağlanacak.
  
  // ---- Şefikullah - Tur 3: uzaylı formasyonu ----
    
 
  wire signed [8:0] form_x;
  wire [7:0] form_y;
  wire [31:0] alive;
  wire [5:0] aliens_left;
  wire in_alien;
  wire [1:0] alien_row;
  wire [2:0] alien_col;
  wire [3:0] sub_x, sub_y;

  alien_formation aliens_inst(
    .clk(clk),
    .reset(reset),
    .frame_tick(frame_tick),
    .playing(1'b1),     // GEÇİCİ: Tur 6
    .new_game(1'b0),    // GEÇİCİ: Tur 6
    .next_level(1'b0),  // GEÇİCİ: Tur 6
    .kill(1'b0),        // GEÇİCİ: Tur 6
.kill_index(5'd0),
    .hpos(hpos),
    .vpos(vpos),
    .form_x(form_x),
    .form_y(form_y),
    .alive(alive),
    .aliens_left(aliens_left),
    .in_alien(in_alien),
    .alien_row(alien_row),
    .alien_col(alien_col),
    .sub_x(sub_x),
    .sub_y(sub_y)
  );


  // Zemin çizgisi: uzaylılar bu satıra inerse oyun biter (aliens_landed).
  // GEÇİCİ — Tur 4'te renderer'a taşınacak.

  localparam [8:0] GROUND_Y = 9'd230;

  wire ground_gfx = display_on &&
                    (vpos == GROUND_Y ||
                     vpos == GROUND_Y + 9'd1);

  // ---- Mine - Tur 2: gemiyi ekranda göster ----
  // GEÇİCİ — Tur 4'te renderer'a taşınacak.

  assign rgb = !display_on ? 3'b000 :
             ship_on     ? 3'b010 :
             in_alien    ? 3'b111 :
             ground_gfx  ? 3'b110 :
                           3'b000;

endmodule