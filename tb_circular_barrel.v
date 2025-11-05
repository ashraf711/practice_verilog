`timescale 1ns/1ps

module tb_circular_barrel;

  // DUT I/O
  reg  [7:0] a;
  reg  [2:0] s;
  reg        en;
  wire [7:0] c;


  barrel_shifter_8 dut ( .a(a), .s(s), .en(en), .c(c) );

  
  function [7:0] rot_right;
    input [7:0] x;
    input [2:0] k;
    begin
      rot_right = ({x, x} >> k);
    end
  endfunction

  integer pass_cnt = 0, fail_cnt = 0;

  
  task run_case;
    input integer id;
    input [7:0] a_in;
    input [2:0] s_in;
    input       en_in;
    reg   [7:0] exp;
    begin
      a  = a_in;
      s  = s_in;
      en = en_in;
      #5; 

      if (en) begin
        if (c === 8'bzzzz_zzzz) begin
          pass_cnt = pass_cnt + 1;
          $display("T%0d PASS  a=%b s=%b en=%b -> c=Z", id, a, s, en);
        end else begin
          fail_cnt = fail_cnt + 1;
          $display("T%0d FAIL  a=%b s=%b en=%b -> expected Z, got %b", id, a, s, en, c);
        end
      end else begin
        exp = rot_right(a, s);
        if (c === exp) begin
          pass_cnt = pass_cnt + 1;
          $display("T%0d PASS  a=%b s=%b en=%b -> c=%b (exp %b)", id, a, s, en, c, exp);
        end else begin
          fail_cnt = fail_cnt + 1;
          $display("T%0d FAIL  a=%b s=%b en=%b -> got %b, exp %b", id, a, s, en, c, exp);
        end
      end

      #15;
    end
  endtask

  
  initial begin
    $dumpfile("wave.vcd");
    $dumpvars(0, tb_circular_barrel);
  end

  
  initial begin
    $display("=== 10-case Barrel Shifter TB ===");

    run_case( 1, 8'b1010_0101, 3'b000, 1'b0); 
    run_case( 2, 8'b1010_0101, 3'b001, 1'b0); 
    run_case( 3, 8'b1010_0101, 3'b011, 1'b0); 
    run_case( 4, 8'b1111_0000, 3'b010, 1'b0); 
    run_case( 5, 8'b1100_1100, 3'b101, 1'b0); 
    run_case( 6, 8'b1100_1100, 3'b101, 1'b1); 
    run_case( 7, 8'b0000_1111, 3'b001, 1'b0); 
    run_case( 8, 8'b0000_1111, 3'b111, 1'b0); 
    run_case( 9, 8'b0101_0101, 3'b000, 1'b0); 
    run_case(10, 8'b0101_0101, 3'b100, 1'b0); 

    $display("========================================");
    $display("Test Summary: PASS=%0d  FAIL=%0d", pass_cnt, fail_cnt);
    $display("========================================");
    $finish;
  end

endmodule
