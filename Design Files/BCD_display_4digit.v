module BCD_display_4digit(
    input [15:0] value,
    output [6:0] seg_thousands,
    output [6:0] seg_hundreds,
    output [6:0] seg_tens,
    output [6:0] seg_ones
);

    wire [3:0] thousands = (value / 1000) % 10;
    wire [3:0] hundreds  = (value / 100) % 10;
    wire [3:0] tens      = (value / 10) % 10;
    wire [3:0] ones      = value % 10;

    seven_seg_decoder dec_thousands(.val(thousands), .seg(seg_thousands));
    seven_seg_decoder dec_hundreds (.val(hundreds),  .seg(seg_hundreds));
    seven_seg_decoder dec_tens     (.val(tens),      .seg(seg_tens));
    seven_seg_decoder dec_ones     (.val(ones),      .seg(seg_ones));

endmodule
