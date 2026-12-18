`timescale 1ns/1ps
module priority_controller (
 input wire clk,
 input wire reset,
 input wire next_turn,
 input wire [1:0] road1_density,
 input wire [1:0] road2_density,
 input wire [1:0] road3_density,
 input wire [1:0] road4_density,
 output reg [1:0] selected_road
);
 wire [1:0] density [0:3];
 assign density[0] = road1_density; assign density[1] = road2_density;
 assign density[2] = road3_density;
 assign density[3] = road4_density;
 localparam [1:0] MAX_SKIP = 2'd3;
 reg [1:0] skip [0:3];
 integer last_road;
 integer k;
 integer i;
 integer road;
 integer chosen;
 reg [1:0] best_dens;
 always @(posedge clk or posedge reset) begin
 if (reset) begin
 selected_road <= 2'd0;
 last_road <= 0;
 for (i = 0; i < 4; i = i + 1)
 skip[i] <= 2'd0;
 end else if (next_turn) begin
 chosen = -1;
 for (k = 1; k <= 4; k = k + 1) begin road = (last_road + k) % 4;
 if (chosen == -1 && skip[road] == MAX_SKIP)
 chosen = road;
 end
 if (chosen == -1) begin
 for (k = 1; k <= 3; k = k + 1) begin
 road = (last_road + k) % 4;
 if (chosen == -1 || density[road] > best_dens) begin
 best_dens = density[road];
 chosen = road;
 end
 end
 end
 selected_road <= chosen;
 last_road <= chosen;
 for (i = 0; i < 4; i = i + 1) begin
 if (i == chosen)
 skip[i] <= 2'd0;
 else if (skip[i] != MAX_SKIP)
 skip[i] <= skip[i] + 2'd1;
 end
 end
 end endmodule