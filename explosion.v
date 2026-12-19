`ifndef EXPLOSION_H
`define EXPLOSION_H
/*
  explosion.v — sahibi: Sevde
  Ne yapar : Bir uzaylı vurulunca onun yerinde kısa bir patlama çizer.
  Girişler : clk, reset, frame_tick, new_game, kill, kill_index,
             form_x, form_y, hpos, vpos
  Çıkışlar : explosion_on
  Notlar   : kill geldiğinde uzaylının o anki ekran konumu saklanır;
             formasyon kaysa da patlama yerinde kalır.
             DURATION kare (15 ≈ 0.25 s) görünür. Yeni bir vuruş
             eski patlamanın yerine geçer. Sprite 8x8.
*/
module explosion(
  input  wire              clk, reset, frame_tick,
  input  wire              new_game,
  input  wire              kill,
  input  wire [4:0]        kill_index,     // {satır, sütun}
  input  wire signed [8:0] form_x,
  input  wire [7:0]        form_y,
  input  wire [8:0]        hpos, vpos,
  output wire              explosion_on
);
  localparam [3:0] DURATION = 4'd15;

  reg [7:0] ex_x, ex_y;
  reg [3:0] timer;                        // 0 ise patlama yok

  // Vurulan hücrenin sol üst köşesi (hücre 16x16, uzaylı 8x8)
  wire [8:0] cell_x = form_x + {2'b00, kill_index[2:0], 4'd0};
  wire [7:0] cell_y = form_y + {2'b00, kill_index[4:3], 4'd0};

  always @(posedge clk) begin
    if (reset || new_game)
      timer <= 4'd0;
    else if (kill) begin
      ex_x  <= cell_x[7:0];
      ex_y  <= cell_y;
      timer <= DURATION;
    end
    else if (frame_tick && timer != 4'd0)
      timer <= timer - 4'd1;
  end

  // ---- Çizim ----
  wire [8:0] dx = hpos - {1'b0, ex_x};
  wire [8:0] dy = vpos - {1'b0, ex_y};
  wire in_box = (timer != 4'd0) && (dx < 9'd8) && (dy < 9'd8);

  reg [7:0] bits;
  always @* begin
    case (dy[2:0])
      3'd0: bits = 8'b10010010;
      3'd1: bits = 8'b01010100;
      3'd2: bits = 8'b00000000;
      3'd3: bits = 8'b11000110;
      3'd4: bits = 8'b00000000;
      3'd5: bits = 8'b01010100;
      3'd6: bits = 8'b10010010;
      default: bits = 8'b00000000;
    endcase
  end

  assign explosion_on = in_box && bits[3'd7 - dx[2:0]];
endmodule
`endif
