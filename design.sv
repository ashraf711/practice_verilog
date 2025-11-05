module clock_divider #(parameter integer DIVIDE_BY = 10_000_000)(
  input  wire clk_10mhz,
  input  wire reset,
  output reg  clk_1hz
);
  integer count;
  always @(posedge clk_10mhz or posedge reset) begin
    if (reset) begin
      count   <= 0;
      clk_1hz <= 0;
    end else begin
      if (count == (DIVIDE_BY/2) - 1) begin
        count   <= 0;
        clk_1hz <= ~clk_1hz;
      end else begin
        count <= count + 1;
      end
    end
  end
endmodule








module race_fsm(
  input  wire clk_1hz,
  input  wire reset,
  input  wire start,
  output reg  red,
  output reg  yellow,
  output reg  green
);
  typedef enum logic [1:0] { S_RED=2'b00, S_YEL=2'b01, S_GRN=2'b10 } state_t;
  state_t state;
  integer timer;

  always @(posedge clk_1hz or posedge reset) begin
    if (reset) begin
      state <= S_RED; timer <= 0; red<=1; yellow<=0; green<=0;
    end else begin
      unique case (state)
        S_RED: begin
          red=1; yellow=0; green=0;
          if (start) begin
            timer <= timer + 1;
            if (timer >= 1) begin timer <= 0; state <= S_YEL; end
          end
        end
        S_YEL: begin
          red=0; yellow=1; green=0;
          timer <= timer + 1;
          if (timer >= 1) begin timer <= 0; state <= S_GRN; end
        end
        S_GRN: begin
          red=0; yellow=0; green=1;
          timer <= timer + 1;
          if (timer >= 3) begin timer <= 0; state <= S_RED; end
        end
      endcase
    end
  end
endmodule
