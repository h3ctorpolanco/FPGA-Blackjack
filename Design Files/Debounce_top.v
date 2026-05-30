`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/07/2025 09:24:44 PM
// Design Name: 
// Module Name: Debounce_top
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


module Debounce_top(
    input pb_1,
    input clk,
    output pb_out
    );

wire slow_clk;
wire Q0, Q1, Q2, Q2_bar;
reg pb_out_reg;

clock_div u1(clk,slow_clk);
dff d0(slow_clk, pb_1, Q0);
dff d1(slow_clk, Q0, Q1);
dff d2(slow_clk, Q1, Q2);

assign Q2_bar = ~Q2;

assign pb_out = pb_out_reg;
always @(clk)
begin
    pb_out_reg = Q1 & Q2;
end

assign pb_out = pb_out_reg;

endmodule
