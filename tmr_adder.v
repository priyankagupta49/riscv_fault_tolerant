module PC_Adder (
    input  [31:0] a,
    input  [31:0] b,
    output [31:0] c,
    output        tmr_fault
);

    wire [31:0] c0, c1, c2;

    
    PC_Adder_orig pc0 (.a(a), .b(b), .c(c0));
    PC_Adder_orig pc1 (.a(a), .b(b), .c(c1));
    PC_Adder_orig pc2 (.a(a), .b(b), .c(c2));

    //  Majority Voter
    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin : vote_loop
            assign c[i] = (c0[i] & c1[i]) |
                          (c1[i] & c2[i]) |
                          (c0[i] & c2[i]);
        end
    endgenerate

    // Fault Detection 
    assign tmr_fault = (c0 != c1) | (c1 != c2) | (c0 != c2);

endmodule
