`timescale 1ns/1ps
module main_traffic_controller (
 input wire clk,
 input wire reset,
 input wire tick,
 input wire [1:0] selected_road,
 input wire timer_done,
 output reg [3:0] red, output reg [3:0] yellow,
 output reg [3:0] green,
 output reg [1:0] current_road,
 output reg next_turn,
 output reg timer_start
);
 localparam [1:0] S_GREEN = 2'd0;
 localparam [1:0] S_YELLOW = 2'd1;
 localparam [1:0] S_ALLRED = 2'd2;
 localparam integer YELLOW_SECONDS = 3;
 localparam integer ALLRED_SECONDS = 2;
 reg [1:0] state;
 reg [1:0] cnt; 
 always @(posedge clk or posedge reset) begin
 if (reset) begin
 state <= S_ALLRED;
 cnt <= 2'd0;
 current_road <= 2'd0;
 next_turn <= 1'b0;
 timer_start <= 1'b0;
 end else begin
 next_turn <= 1'b0; 
 timer_start <= 1'b0;
 case (state)
 S_GREEN: begin
 if (timer_done) begin
 state <= S_YELLOW;
 cnt <= 2'd0;
 end
 end
 S_YELLOW: begin
 if (tick) begin
 if (cnt == YELLOW_SECONDS - 1) begin
 state <= S_ALLRED;
 cnt <= 2'd0;
 next_turn <= 1'b1; end else begin
 cnt <= cnt + 2'd1;
 end
 end
 end
 S_ALLRED: begin
 if (tick) begin
 if (cnt == ALLRED_SECONDS - 1) begin
 state <= S_GREEN;
 cnt <= 2'd0;
 current_road <= selected_road;
 timer_start <= 1'b1;
 end else begin
 cnt <= cnt + 2'd1;
 end
 end
 end
 default: state <= S_ALLRED;
 endcase
 end
 end
 always @(*) begin
 green = 4'b0000;
 yellow = 4'b0000;
 case (state)
 S_GREEN: green[current_road] = 1'b1;
 S_YELLOW: yellow[current_road] = 1'b1;
 default: ;
 endcase
 end
 always @(*) begin
 red = ~(green | yellow);
 end
endmodule