module Parity_Reg #(parameter WIDTH = 32) (
    input              clk,
    input              rst,
    input              flush,
    input  [WIDTH-1:0] d,
    output [WIDTH-1:0] q,
    output             parity_error
);

    reg [WIDTH-1:0] q_reg;
    reg             parity_bit;

    // Compute new parity of input
    wire parity_new = ^d;     // XOR reduction 

    // Check if stored data matches stored parity
    wire parity_calc = ^q_reg;
    assign parity_error = (parity_calc != parity_bit);

    always @(posedge clk) begin
        if (!rst || flush) begin
            q_reg      <= {WIDTH{1'b0}};
            parity_bit <= 1'b0;
        end
        else begin
            q_reg      <= d;          // Store data
            parity_bit <= parity_new; // Store parity of 'd'
        end
    end

    assign q = q_reg;

endmodule

