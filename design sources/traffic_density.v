`timescale 1ns/1ps
 module traffic_density (    
  input  wire [3:0] vehicle_count,     
  output reg  [1:0] density 
  );     
  always @(*) begin        
   if (vehicle_count <= 4'd2)             
   density = 2'b00;        
    else if (vehicle_count <= 4'd5)             
    density = 2'b01;        
     else             
     density = 2'b10;    
      end 
     endmodule