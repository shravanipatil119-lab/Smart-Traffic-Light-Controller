`timescale 1ns/1ps
module smart_traffic_top #(
 parameter integer CYCLES_PER_SECOND = 100_000_000
)(
 input wire clk,
 input wire reset,
 input wire [3:0] road1_count,
 input wire [3:0] road2_count,
 input wire [3:0] road3_count,
 input wire [3:0] road4_count,
 output wire [3:0] red,
 output wire [3:0] yellow,
 output wire [3:0] green,
 output wire [1:0] selected_road,
 output wire timer_done
);
 reg [31:0] tick_cnt;
 wire tick;
 assign tick = (tick_cnt == CYCLES_PER_SECOND - 1);
 always @(posedge clk or posedge reset) begin
 if (reset)
 tick_cnt <= 32'd0;
 else if (tick)
 tick_cnt <= 32'd0;
 else
 tick_cnt <= tick_cnt + 32'd1;
 end
 wire [1:0] d1, d2, d3, d4;
 traffic_density TD1 (.vehicle_count(road1_count), .density(d1)); traffic_density TD2 (.vehicle_count(road2_count), .density(d2));
 traffic_density TD3 (.vehicle_count(road3_count), .density(d3));
 traffic_density TD4 (.vehicle_count(road4_count), .density(d4));
 wire next_turn;
 priority_controller PC (
 .clk(clk),
 .reset(reset),
 .next_turn(next_turn),
 .road1_density(d1),
 .road2_density(d2),
 .road3_density(d3),
 .road4_density(d4),
 .selected_road(selected_road)
 );
 wire timer_start;
 wire [1:0] current_road;
 wire timer_done_w;
 main_traffic_controller MTC (
 .clk(clk),
 .reset(reset),
 .tick(tick),
 .selected_road(selected_road),
 .timer_done(timer_done_w),
 .red(red),
 .yellow(yellow),
 .green(green),
 .current_road(current_road),
 .next_turn(next_turn),
 .timer_start(timer_start)
 );
 reg [1:0] active_density;
 always @(*) begin
 case (current_road)
 2'd0: active_density = d1;
 2'd1: active_density = d2;
 2'd2: active_density = d3;
 default: active_density = d4; endcase
 end
 wire [3:0] green_time_w;
 adaptive_timer AT (
 .clk(clk),
 .reset(reset),
 .tick(tick),
 .start(timer_start),
 .traffic_density(active_density),
 .timer_done(timer_done_w),
 .green_time(green_time_w)
 );
 assign timer_done = timer_done_w;
endmodule