`timescale 1ns/1ps
module tb_smart_traffic_top;
 localparam integer CPS = 10; 
 localparam integer YEXP = 3*CPS - 1; 
 reg clk = 1'b0;
 reg reset = 1'b1;
 reg [3:0] road1_count = 4'd1;
 reg [3:0] road2_count = 4'd3;
 reg [3:0] road3_count = 4'd7;
 reg [3:0] road4_count = 4'd2; wire [3:0] red, yellow, green;
 wire [1:0] selected_road;
 wire timer_done;
 smart_traffic_top #(.CYCLES_PER_SECOND(CPS)) uut (
 .clk(clk),
 .reset(reset),
 .road1_count(road1_count),
 .road2_count(road2_count),
 .road3_count(road3_count),
 .road4_count(road4_count),
 .red(red),
 .yellow(yellow),
 .green(green),
 .selected_road(selected_road),
 .timer_done(timer_done)
 );
 always #5 clk = ~clk; 
 function integer secs_of; 
 input [3:0] c;
 begin
 if (c <= 4'd2) secs_of = 5;
 else if (c <= 4'd5) secs_of = 10;
 else secs_of = 15;
 end
 endfunction function [3:0] road_count; 
 input [1:0] r;
 begin
 case (r)
 2'd0: road_count = road1_count;
 2'd1: road_count = road2_count;
 2'd2: road_count = road3_count;
 default: road_count = road4_count;
 endcase
 end
 endfunction
 function [1:0] road_index; 
 input [3:0] g;
 begin
 case (g)
 4'b0001: road_index = 2'd0;
 4'b0010: road_index = 2'd1;
 4'b0100: road_index = 2'd2;
 default: road_index = 2'd3;
 endcase
 end
 endfunction
 integer errors = 0;
 integer green_periods = 0;
 integer glen = 0;
 integer ylen = 0; integer exp_len = 0;
 reg [1:0] cur_road = 2'd0;
 reg [3:0] prev_green = 4'd0;
 reg [3:0] prev_yellow = 4'd0;
 reg yellow_seen = 1'b1; 
 reg [3:0] road_seen = 4'd0;
 reg checking = 1'b0;
 always @(posedge clk) begin
 if (checking) begin
 if ((green & (green - 4'd1)) != 4'd0) begin
 errors = errors + 1;
 $display("FAIL %0t: more than one green, green=%b", $time, green);
 end
 if ((green & yellow) != 4'd0) begin
 errors = errors + 1;
 $display("FAIL %0t: green and yellow on same road", $time);
 end
 if (red !== ~(green | yellow)) begin
 errors = errors + 1;
 $display("FAIL %0t: red wrong, red=%b green=%b yellow=%b", $time, red, green, yellow);
 end
 if (green != 4'd0) begin
 if (prev_green == 4'd0) begin
 
 if (!yellow_seen) begin
 errors = errors + 1; $display("FAIL %0t: green started without a yellow before it", $time);
 end
 yellow_seen = 1'b0;
 glen = 0;
 cur_road = road_index(green);
 exp_len = secs_of(road_count(cur_road)) * CPS + 1;
 road_seen[cur_road] = 1'b1;
 green_periods = green_periods + 1;
 end else if (green != prev_green) begin
 errors = errors + 1;
 $display("FAIL %0t: green changed road directly, no yellow", $time);
 end
 glen = glen + 1;
 end else if (prev_green != 4'd0) begin
 
 if (glen < exp_len - 2 || glen > exp_len + 2) begin
 errors = errors + 1;
 $display("FAIL %0t: green on road %0d lasted %0d cycles, expected about %0d",
 $time, cur_road + 1, glen, exp_len);
 end
 end
 if (yellow != 4'd0) begin
 if (prev_yellow == 4'd0) ylen = 0;
 ylen = ylen + 1;
 yellow_seen = 1'b1;
 end else if (prev_yellow != 4'd0) begin
 if (ylen < YEXP - 2 || ylen > YEXP + 2) begin errors = errors + 1;
 $display("FAIL %0t: yellow lasted %0d cycles, expected about %0d",
 $time, ylen, YEXP);
 end
 end
 end
 prev_green <= green;
 prev_yellow <= yellow;
 end
 initial begin
 $dumpfile("tb_smart_traffic_top.vcd");
 $dumpvars(0, tb_smart_traffic_top);
 reset = 1'b1;
 #22;
 reset = 1'b0;
 checking = 1'b1;
 #22000;
 road1_count = 4'd9;
 road2_count = 4'd0;
 road3_count = 4'd0;
 road4_count = 4'd4;
 #22000;
 $display("Summary: %0d green periods checked, %0d errors, roads seen = %b",
 green_periods, errors, road_seen);
 if (errors == 0 && green_periods >= 4 && road_seen == 4'b1111) $display("RESULT: ALL TESTS PASSED");
 else
 $display("RESULT: FAILED");
 $finish;
 end
endmodule