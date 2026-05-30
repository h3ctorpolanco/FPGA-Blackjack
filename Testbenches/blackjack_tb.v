`timescale 1ns / 1ps

module blackjack_tb;

    reg Clk = 0;
    reg Rst = 0;
    reg Hit = 0;
    reg Stand = 0;
    reg [3:0] Bet_Switches = 0;

    wire Win, Lose, Draw;
    wire [2:0] State_LED;
    wire [7:0] Anode_Activate;
    wire [6:0] LED_out;
    wire [4:0] user_score;
    wire [4:0] dealer_score;
    wire [15:0] total_credits;

    // Instantiate the unit under test
    blackjack uut (
        .Clk(Clk),
        .Rst(Rst),
        .Hit(Hit),
        .Stand(Stand),
        .Bet_Switches(Bet_Switches),
        .Win(Win),
        .Lose(Lose),
        .Draw(Draw),
        .State_LED(State_LED),
        .Anode_Activate(Anode_Activate),
        .LED_out(LED_out),
        .user_score(user_score),
        .dealer_score(dealer_score),
        .total_credits(total_credits)
    );

    // Clock generation
    always #5 Clk = ~Clk; // 100 MHz clock

    initial begin
        // Reset system
        Rst = 1;
        #20;
        Rst = 0;

        // Wait for initState to transition
        #100;

        // Set bet switches to represent a bet of 20 (2 * 10)
        Bet_Switches = 4'b0010;
        Hit = 1; #10; Hit = 0; // Place bet

        #100;

        // Move to userState
        Hit = 1; #10; Hit = 0;

        #100;

        // Simulate a hit in userState
        Hit = 1; #10; Hit = 0;

        #100;

        //  stand
        Stand = 1; #10; Stand = 0;

        // Let dealer draw
        #500_000;
    end

endmodule
