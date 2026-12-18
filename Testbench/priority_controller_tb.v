`timescale 1ns/1ps
module priority_controller_tb;
 reg clk = 1'b0;
 reg reset = 1'b0;
 reg next_turn = 1'b0;
 reg [1:0] d1 = 2'b00;
 reg [1:0] d2 = 2'b00;
 reg [1:0] d3 = 2'b00;
 reg [1:0] d4 = 2'b00;
 wire [1:0] selected_road;
 integer errors = 0;
 integer checks = 0;
 priority_controller uut (
 .clk(clk),
 .reset(reset),
 .next_turn(next_turn),
 .road1_density(d1),
 .road2_density(d2),
 .road3_density(d3),
 .road4_density(d4),
 .selected_road(selected_road)
 );
 always #5 clk = ~clk;
 task turn;
 begin
 @(negedge clk); next_turn = 1'b1;
 @(negedge clk); next_turn = 1'b0;
 end
 endtask task check_road; input [1:0] want;
 begin
 checks = checks + 1;
 if (selected_road !== want) begin
 errors = errors + 1;
 $display("FAIL %0t: expected Road %0d, got Road %0d",
 $time, want + 1, selected_road + 1);
 end
 end
 endtask
 task step; input [1:0] want;
 begin
 turn;
 check_road(want);
 end
 endtask
 task do_reset;
 begin
 @(negedge clk); reset = 1'b1;
 #2;
 reset = 1'b0;
 end
 endtask
 initial begin
 $dumpfile("priority_controller.vcd");
 $dumpvars(0, priority_controller_tb);
 d1 = 2'b00; d2 = 2'b00; d3 = 2'b00; d4 = 2'b00;
 do_reset;
 check_road(2'd0);
 d1 = 2'b10; d2 = 2'b01; d3 = 2'b00; d4 = 2'b00;
 do_reset;
 step(2'd1); step(2'd0); step(2'd1); step(2'd2);
 step(2'd3); step(2'd0); step(2'd1); step(2'd2);
 d1 = 2'b01; d2 = 2'b01; d3 = 2'b01; d4 = 2'b01; do_reset;
 step(2'd1); step(2'd2); step(2'd3); step(2'd0);
 step(2'd1); step(2'd2); step(2'd3); step(2'd0);
 d1 = 2'b00; d2 = 2'b00; d3 = 2'b00; d4 = 2'b00;
 do_reset;
 step(2'd1); step(2'd2); step(2'd3); step(2'd0);
 d1 = 2'b00; d2 = 2'b10; d3 = 2'b01; d4 = 2'b00;
 do_reset;
 step(2'd1); step(2'd2); step(2'd1); step(2'd3);
 d1 = 2'b00; d2 = 2'b00; d3 = 2'b00; d4 = 2'b10;
 do_reset;
 step(2'd3);
 repeat (3) @(negedge clk);
 check_road(2'd3);
 reset = 1'b1;
 #1;
 check_road(2'd0);
 reset = 1'b0;
 $display("Summary: %0d checks, %0d errors", checks, errors);
 if (errors == 0)
 $display("RESULT: PASS");
 else
 $display("RESULT: FAIL");
 $finish;
 end
endmodule