`timescale 1ns / 1ps

module tb_displaycontroller;

    reg [2:0] state;
    reg [31:0] value;

    wire [3:0] digit0, digit1, digit2, digit3;
    wire [3:0] digit4, digit5, digit6, digit7;

    integer i;

    DisplayController uut (
        .state(state),
        .value(value),
        .digit0(digit0),
        .digit1(digit1),
        .digit2(digit2),
        .digit3(digit3),
        .digit4(digit4),
        .digit5(digit5),
        .digit6(digit6),
        .digit7(digit7)
    );

    initial begin
        $display("Testing DisplayController...");

        state = 3'd0;

        // Test 1
        value = 100;
        #10;
        $display("value = %0d", value);
        $display("Digits = %0d %0d %0d %0d %0d %0d %0d %0d",
            digit7, digit6, digit5, digit4, digit3, digit2, digit1, digit0);

        // Test 2
        value = 45;
        #10;
        $display("\nvalue = %0d", value);
        $display("Digits = %0d %0d %0d %0d %0d %0d %0d %0d",
            digit7, digit6, digit5, digit4, digit3, digit2, digit1, digit0);

        // Test 3
        value = 99999999;
        #10;
        $display("\nvalue = %0d", value);
        $display("Digits = %0d %0d %0d %0d %0d %0d %0d %0d",
            digit7, digit6, digit5, digit4, digit3, digit2, digit1, digit0);

        // Test 4: Not IDLE
        state = 3'd1;
        value = 123;
        #10;
        $display("\nNot IDLE, value = %0d", value);
        $display("Digits = %0d %0d %0d %0d %0d %0d %0d %0d",
            digit7, digit6, digit5, digit4, digit3, digit2, digit1, digit0);

        $finish;
    end
endmodule
