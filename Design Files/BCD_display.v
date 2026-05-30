module BCD_display(
    input [4:0] value, // 0-31 max (you can increase if needed)
    output [6:0] seg_tens,
    output [6:0] seg_ones
);
    wire [3:0] tens = value / 10;
    wire [3:0] ones = value % 10;

    seven_seg_decoder dec_tens(.val(tens), .seg(seg_tens));
    seven_seg_decoder dec_ones(.val(ones), .seg(seg_ones));
endmodule