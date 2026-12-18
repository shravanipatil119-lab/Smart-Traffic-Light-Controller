`timescale 1ns/1ps 
module main_traffic_controller_tb;
 reg clk = 1'b0;
 reg reset = 1'b0;
 reg tick = 1'b0;
 reg [1:0] selected_road = 2'd0;
 reg timer_done = 1'b0;
 wire [3:0] red, yellow, green;
 wire [1:0] current_road;
 wire next_turn, timer_start;
 integer errors = 0;
 integer checks = 0;
 main_traffic_controller uut (
 .clk(clk),
 .reset(reset),
 .tick(tick),
 .selected_road(selected_road),
 .timer_done(timer_done),
 .red(red),
 .yellow(yellow),
 .green(green),
 .current_road(current_road),
 .next_turn(next_turn),
 .timer_start(timer_start)
 );
 always #5 clk = ~clk;
 task tick_once;
 begin
 @(negedge clk); tick = 1'b1;
 @(negedge clk); tick = 1'b0;
 end
 endtask
 task pulse_timer_done;
 begin
 @(negedge clk); timer_done = 1'b1; @(negedge clk); timer_done = 1'b0;
 end
 endtask
 task check_lights; input [3:0] g; input [3:0] y;
 begin
 checks = checks + 1;
 if (green !== g || yellow !== y || red !== ~(g | y)) begin
 errors = errors + 1;
 $display("FAIL %0t: green=%b yellow=%b red=%b, expected green=%b yellow=%b red=%b",
 $time, green, yellow, red, g, y, ~(g | y));
 end
 end
 endtask
 task change_road; input [1:0] nxt;
 reg [3:0] yel;
 begin
 yel = 4'b0001 << current_road; 
 selected_road = nxt;
 pulse_timer_done; 
 check_lights(4'b0000, yel);
 tick_once; check_lights(4'b0000, yel); 
 tick_once; check_lights(4'b0000, yel); 
 tick_once; check_lights(4'b0000, 4'b0000); 
 tick_once; check_lights(4'b0000, 4'b0000); 
 tick_once; check_lights(4'b0001 << nxt, 4'b0000); 
 checks = checks + 1;
 if (current_road !== nxt || timer_start !== 1'b1) begin
 errors = errors + 1;
 $display("FAIL %0t: new road or timer_start wrong (road=%0d,timer_start=%b)",
 $time, current_road + 1, timer_start);
 end
 end
 endtask
 initial begin
 $dumpfile("main_traffic_controller.vcd"); $dumpvars(0, main_traffic_controller_tb);
 reset = 1'b1;
 #12;
 reset = 1'b0;
 @(negedge clk);
 check_lights(4'b0000, 4'b0000);
 checks = checks + 1;
 if (current_road !== 2'd0) begin
 errors = errors + 1;
 $display("FAIL %0t: current_road after reset should be 0", $time);
 end
 tick_once;
 check_lights(4'b0000, 4'b0000);
 tick_once;
 check_lights(4'b0001, 4'b0000);
 checks = checks + 1;
 if (timer_start !== 1'b1) begin
 errors = errors + 1;
 $display("FAIL %0t: timer_start should pulse when green starts", $time);
 end
 repeat (3) begin
 tick_once;
 check_lights(4'b0001, 4'b0000);
 end
 pulse_timer_done;
 check_lights(4'b0000, 4'b0001);
 tick_once;
 check_lights(4'b0000, 4'b0001);
 tick_once;
 check_lights(4'b0000, 4'b0001);
 tick_once;
 check_lights(4'b0000, 4'b0000);
 checks = checks + 1;
 if (next_turn !== 1'b1) begin
 errors = errors + 1;
 $display("FAIL %0t: next_turn should pulse at end of yellow", $time);
 end
 selected_road = 2'd1;
 tick_once;
 check_lights(4'b0000, 4'b0000); tick_once;
 check_lights(4'b0010, 4'b0000);
 checks = checks + 1;
 if (current_road !== 2'd1) begin
 errors = errors + 1;
 $display("FAIL %0t: current_road should be 1 (Road 2)", $time);
 end
 change_road(2'd2);
 change_road(2'd3);
 change_road(2'd0);
 reset = 1'b1;
 #1;
 check_lights(4'b0000, 4'b0000);
 checks = checks + 1;
 if (current_road !== 2'd0) begin
 errors = errors + 1;
 $display("FAIL %0t: current_road after reset should be 0", $time);
 end
 reset = 1'b0;
 $display("Summary: %0d checks, %0d errors", checks, errors);
 if (errors == 0)
 $display("RESULT: PASS");
 else
 $display("RESULT: FAIL");
 $finish;
 end
endmodule