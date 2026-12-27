`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 19.12.2026 11:13:15
// Design Name: 
// Module Name: two_flip_flop_synchronizer
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module two_flip_flop_synchronizer #(parameter WIDTH = 3)(
    input clk,
    input rest_n,
    input [WIDTH:0] d_in,
    output reg [WIDTH:0] d_out
);
                
reg [WIDTH:0] q1;

always @(posedge clk or negedge rest_n)begin
    if(!rest_n)
        begin
            q1 <= 0;
            d_out <= 0;
        end
    else
        begin
            q1 <= d_in;
            d_out <= q1;
        end
     end
 
        
endmodule
