`timescale 1ns/1ps
module traffic_density_tb;
 reg [3:0] vehicle_count = 4'd0;
 wire [1:0] density;
 integer i;
 integer errors = 0;
 integer checks = 0;
 reg [1:0] expected;
 traffic_density uut (
 .vehicle_count(vehicle_count), .density(density)
 );
 initial begin
 $dumpfile("traffic_density.vcd");
 $dumpvars(0, traffic_density_tb);
 for (i = 0; i <= 15; i = i + 1) begin
 vehicle_count = i;
 #5;
 if (i <= 2)
 expected = 2'b00;
 else if (i <= 5)
 expected = 2'b01;
 else
 expected = 2'b10;
 checks = checks + 1;
 if (density !== expected) begin
 errors = errors + 1;
 $display("FAIL: count=%0d expected=%b got=%b", i, expected, density);
 end
 end
 $display("Summary: %0d checks, %0d errors", checks, errors);
 if (errors == 0)
 $display("RESULT: PASS");
 else
 $display("RESULT: FAIL");
 $finish;
 end endmodule