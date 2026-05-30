module random_num_gen2 #(parameter START_VAL = 0)(
    input clock,
    input [4:0] val_limit,
    output reg [4:0] rnd
);
    initial rnd = START_VAL;
    
    reg [2:0] counter = 0;

    always @(posedge clock) begin
        if (counter < 3)
            counter <= counter + 1;
        else begin
            counter  <= 0;
            if (rnd < val_limit - 1)
                rnd <= rnd + 1;
            else
                rnd <= 1; // Wrap around (avoid 0)
        end
    end
endmodule