`timescale 1ns/1ps
module tb_race_fsm;

 
  reg clk_10mhz = 1'b0;
  always #50 clk_10mhz = ~clk_10mhz;

  reg reset = 1'b0;
  reg start = 1'b0;

  wire clk_1hz;
  wire red, yellow, green;

  
  localparam integer SIM_DIVIDE_BY = 20;

  clock_divider #(.DIVIDE_BY(SIM_DIVIDE_BY)) u_div (
    .clk_10mhz(clk_10mhz), .reset(reset), .clk_1hz(clk_1hz)
  );

  race_fsm u_fsm (
    .clk_1hz(clk_1hz), .reset(reset), .start(start),
    .red(red), .yellow(yellow), .green(green)
  );


  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb_race_fsm);
  end

  integer sec = 0;
  always @(posedge clk_1hz or posedge reset) begin
    if (reset) sec <= 0;
    else begin
      sec <= sec + 1;
      $display("[%0t] sec=%0d start=%b -> RYG=%b%b%b",
               $time, sec, start, red, yellow, green);
    end
  end

  initial begin
    
    reset = 1; repeat (5) @(posedge clk_10mhz); reset = 0;

    
    @(posedge clk_1hz);
    start = 1; @(posedge clk_1hz); start = 0;

   
    repeat (6) @(posedge clk_1hz);

    $display("=== TB done ===");
    $finish;
  end

  
  initial begin
    #20000000 $finish;
  end

endmodule
