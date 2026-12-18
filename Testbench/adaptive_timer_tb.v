`timescale 1ns/1ps
module adaptive_timer_tb;
 reg clk = 1'b0;
 reg reset = 1'b0;
 reg tick = 1'b0;
 reg start = 1'b0;
 reg [1:0] dens_r = 2'b00;
 wire timer_done;
 wire [3:0] green_time;
 integer errors = 0;
 integer checks = 0; integer n;
 integer i;
 adaptive_timer uut (
 .clk(clk),
 .reset(reset),
 .tick(tick),
 .start(start),
 .traffic_density(dens_r),
 .timer_done(timer_done),
 .green_time(green_time)
 );
 always #5 clk = ~clk;
 task tick_once;
 begin
 @(negedge clk); tick = 1'b1;
 @(negedge clk); tick = 1'b0;
 end
 endtask
 task pulse_start; input [1:0] d;
 begin
 @(negedge clk); dens_r = d; start = 1'b1;
 @(negedge clk); start = 1'b0;
 end
 endtask
 task check_time; input [3:0] want;
 begin
 checks = checks + 1;
 if (green_time !== want) begin
 errors = errors + 1;
 $display("FAIL %0t: green_time expected %0d, got %0d", $time, want, 
green_time);
 end
 end
 endtask
 task run_green; input [1:0] d; input [3:0] want;
 begin
 pulse_start(d);
 check_time(want); n = 0;
 while (!timer_done && n < 100) begin
 tick_once;
 n = n + 1;
 end
 checks = checks + 1;
 if (n != want) begin
 errors = errors + 1;
 $display("FAIL %0t: timer took %0d ticks, expected %0d", $time, n, want);
 end
 @(negedge clk);
 checks = checks + 1;
 if (timer_done !== 1'b0) begin
 errors = errors + 1;
 $display("FAIL %0t: timer_done stayed high for more than one cycle", 
$time);
 end
 end
 endtask
 initial begin
 $dumpfile("adaptive_timer.vcd");
 $dumpvars(0, adaptive_timer_tb);
 reset = 1'b1;
 #20;
 reset = 1'b0;
 run_green(2'b00, 4'd5);
 run_green(2'b01, 4'd10);
 run_green(2'b10, 4'd15);
 run_green(2'b11, 4'd5); 
 pulse_start(2'b01); 
 tick_once; tick_once; tick_once;
 pulse_start(2'b10); 
 checks = checks + 1;
 if (green_time !== 4'd10) begin
 errors = errors + 1;
 $display("FAIL %0t: green_time changed during a green", $time);
 end
 n = 0;
 while (!timer_done && n < 100) begin tick_once;
 n = n + 1;
 end
 checks = checks + 1;
 if (n != 7) begin
 errors = errors + 1;
 $display("FAIL %0t: expected 7 more ticks after the ignored start, got %0d", 
$time, n);
 end

 pulse_start(2'b10); 
 tick_once; tick_once; tick_once; tick_once;
 reset = 1'b1;
 #2;
 reset = 1'b0;
 checks = checks + 1;
 if (timer_done !== 1'b0 || green_time !== 4'd5) begin
 errors = errors + 1;
 $display("FAIL %0t: after reset, timer_done=%b green_time=%0d", $time, 
timer_done, green_time);
 end
 run_green(2'b00, 4'd5); 
 pulse_start(2'b00); 
 for (i = 0; i < 20; i = i + 1)
 @(negedge clk); 
 checks = checks + 1;
 if (timer_done !== 1'b0) begin
 errors = errors + 1;
 $display("FAIL %0t: timer_done high with no ticks", $time);
 end
 n = 0;
 while (!timer_done && n < 100) begin
 tick_once;
 n = n + 1;
 end
 checks = checks + 1;
 if (n != 5) begin
 errors = errors + 1;
 $display("FAIL %0t: expected 5 ticks after the pause, got %0d", $time, n);
 end
 $display("Summary: %0d checks, %0d errors", checks, errors);
 if (errors == 0)
 $display("RESULT: PASS");
 else
 $display("RESULT: FAIL");
 $finish;
 end
endmodule