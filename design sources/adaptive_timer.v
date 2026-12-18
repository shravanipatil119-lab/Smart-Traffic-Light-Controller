`timescale 1ns/1ps
module adaptive_timer (
 input wire clk,
 input wire reset,
 input wire tick, 
 input wire start, 
 input wire [1:0] traffic_density,
 output reg timer_done,
 output reg [3:0] green_time 
);
 reg [3:0] seconds_passed; 
 reg running; 
 always @(posedge clk or posedge reset) begin
 if (reset) begin
 timer_done <= 1'b0;
 green_time <= 4'd5;
 seconds_passed <= 4'd0;
 running <= 1'b0;
 end else begin
 timer_done <= 1'b0; 
 if (!running && start) begin if (traffic_density == 2'b01)
 green_time <= 4'd10; 
 else if (traffic_density == 2'b10)
 green_time <= 4'd15;
 else
 green_time <= 4'd5; 
 seconds_passed <= 4'd0;
 running <= 1'b1;
 end
 else if (running && tick) begin
 if (seconds_passed == green_time - 4'd1) begin
 timer_done <= 1'b1;
 running <= 1'b0;
 seconds_passed <= 4'd0;
 end else begin
 seconds_passed <= seconds_passed + 4'd1;
 end
 end
 end
 end
endmodule