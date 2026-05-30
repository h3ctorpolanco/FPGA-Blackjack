module random_num_gen #(parameter START_VAL = 0)(
    input clock,
    input [4:0] val_limit,
    output reg [4:0] rnd
);
    initial rnd = START_VAL;

    always @(posedge clock) begin
        if (rnd < val_limit - 1)
            rnd <= rnd + 1;
        else
            rnd <= 1; // Wrap around (avoid 0)
    end
endmodule