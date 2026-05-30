`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/07/2025 09:27:01 PM
// Design Name: 
// Module Name: clk_div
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


module clock_div(
    input clk_100M,
    output slow_clk
    );

    reg [26:0] counter = 0;
    reg slow_clk_reg;
    always @(posedge(clk_100M))
    begin
        counter <= (counter >= 350)?0:counter+1;
        slow_clk_reg <= (counter < 175)?1'b0:1'b1;
    end
    
    assign slow_clk = slow_clk_reg;
endmodule
