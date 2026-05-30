`timescale 1ns / 1ps

module tb_blackjack;

    reg Clk = 0;
    reg Rst = 0;
    reg Hit = 0;
    reg Stand = 0;
    reg [3:0] Bet_Switches = 0;

    wire Win, Lose, Draw;
    wire [2:0] State_LED;
    wire [3:0] Anode_Activate;
    wire [6:0] LED_out;
    wire [4:0] user_score, dealer_score;
    wire [15:0] total_credits;

    // Clock generation
    always #5 Clk = ~Clk; // 100 MHz

    // Instantiate the blackjack FSM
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

    // Instantiate the seven segment display
    seven_seg display (
        .clk(Clk),
        .user_score(user_score),
        .dealer_score(dealer_score),
        .total_credits(total_credits),
        .state(State_LED),
        .Anode_Activate(Anode_Activate),
        .LED_out(LED_out)
    );

    initial begin
        // Initial Reset
        Rst = 1;
        #20;
        Rst = 0;

        // Set bet
        Bet_Switches = 4'd2; // Bet 20

        // Start game (Hit during betting)
        #50;
        Hit = 1;
        #10;
        Hit = 0;

        // Simulate a delay
        #200;

        // Another round with same bet
        #100;
        Hit = 1;
        #10;
        Hit = 0;

        // Wait enough to observe the result
        #500;

        
        $stop;
    end

endmodule
