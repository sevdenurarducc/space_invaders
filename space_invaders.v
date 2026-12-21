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
`include "explosion.v"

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

  // ---- Sevde - Tur 5: oyun durumu, can ve çarpışma sinyalleri ----
  wire [2:0] state;
  wire       new_game, playing, next_level;
  wire [1:0] lives;
  wire       kill;
  wire [4:0] kill_index;
  wire       pb_hit, player_hit, aliens_landed;

  // ---- Mine - Tur 2: tuşlar ----

  wire btn_left  = switches_p1[0];
  wire btn_right = switches_p1[1];
  wire btn_fire  = switches_p1[4];

  // ---- Mine - Tur 2: ateş tuşu ----
  // fire_pulse başlık ekranında oyunu başlatır, PLAY durumunda ateş eder.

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
    .playing(playing),
    .btn_left(btn_left),
    .btn_right(btn_right),
    .hpos(hpos),
    .vpos(vpos),
    .player_x(player_x),
    .ship_on(ship_on)
  );

  // ---- Mine - Tur 6: oyuncu mermisi ----
  wire       pb_active;
  wire [7:0] pb_x, pb_y;
  wire       bullet_on;

  bullet bullet_inst(
    .clk(clk), .reset(reset), .frame_tick(frame_tick),
    .playing(playing),
    .fire_pulse(fire_pulse),
    .hit(pb_hit),
    .player_x(player_x),
    .hpos(hpos), .vpos(vpos),
    .active(pb_active), .x(pb_x), .y(pb_y),
    .bullet_on(bullet_on)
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
    .playing(playing),
    .new_game(new_game),
    .next_level(next_level),
    .kill(kill),
    .kill_index(kill_index),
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

  // ---- Sevde - Tur 5: ana oyun FSM'si ----
    // ---- Şefikullah - Tur 7: rastgele sayı ve uzaylı mermisi ----

  wire [7:0] rnd;
  wire [2:0]  ab_active;              // 3 slot
  wire [23:0] ab_x, ab_y;             // slot i: [i*8 +: 8]
  wire       ab_on;

  lfsr lfsr_inst(
    .clk(clk),
    .reset(reset),
    .rnd(rnd)
  );

  alien_bullet alien_bullet_inst(
    .clk(clk),
    .reset(reset),
    .frame_tick(frame_tick),
    .playing(playing),
    .hit(player_hit),
    .rnd(rnd),
    .form_x(form_x),
    .form_y(form_y),
    .alive(alive),
    .hpos(hpos),
    .vpos(vpos),
    .active(ab_active),
    .x(ab_x),
    .y(ab_y),
    .ab_on(ab_on)
  );

  
  game_fsm fsm_inst(
    .clk(clk), .reset(reset), .frame_tick(frame_tick),
    .start_btn(fire_pulse),             // Space: başlık ekranında oyunu başlatır
    .player_hit(player_hit),
    .aliens_landed(aliens_landed),
    .aliens_left(aliens_left),
    .lives(lives),
    .state(state), .new_game(new_game),
    .playing(playing), .next_level(next_level)
  );

  // ---- Sevde - Tur 5: canlar ----
  lives lives_inst(
    .clk(clk), .reset(reset), .new_game(new_game),
    .player_hit(player_hit && playing),   // sadece PLAY'deki vuruş can götürür
    .lives(lives)
  );

  // ---- Sevde - Tur 5: çarpışmalar ----
  collision collision_inst(
    .clk(clk), .frame_tick(frame_tick),
    .pb_active(pb_active),
    .pb_x(pb_x), .pb_y(pb_y),
    .form_x(form_x), .form_y(form_y), .alive(alive),
    .ab_active(ab_active),
    .ab_x(ab_x), .ab_y(ab_y),
    .player_x(player_x),
    .kill(kill), .kill_index(kill_index),
    .pb_hit(pb_hit),
    .player_hit(player_hit),
    .aliens_landed(aliens_landed)
  );

  // ---- Alperen - Tur 8: skor ----
  wire [15:0] score_bcd;
  score score_inst(
    .clk(clk), .reset(reset), .new_game(new_game),
    .kill(kill), .alien_row(kill_index[4:3]),
    .score_bcd(score_bcd)
  );

  // ---- Sevde: uzaylı vurulunca patlama efekti ----
  wire explosion_on;
  explosion explosion_inst(
    .clk(clk), .reset(reset), .frame_tick(frame_tick),
    .new_game(new_game),
    .kill(kill), .kill_index(kill_index),
    .form_x(form_x), .form_y(form_y),
    .hpos(hpos), .vpos(vpos),
    .explosion_on(explosion_on)
  );

  // ---- Alperen - Tur 4, 8: görüntü katmanları ----
  renderer renderer_inst(
    .hpos(hpos),
    .vpos(vpos),
    .display_on(display_on),
    .in_alien(in_alien),
    .alien_row(alien_row),
    .sub_x(sub_x),
    .sub_y(sub_y),
    .alien_frame(form_x[1]),
    .ship_on(ship_on),
    .bullet_on(bullet_on),
    .ab_on(ab_on),
    .explosion_on(explosion_on),
    .score_bcd(score_bcd),
    .lives(lives),
    .state(state),
    .rgb(rgb)
  );

endmodule
