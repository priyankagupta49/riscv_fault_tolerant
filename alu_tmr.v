module ALU(
    input [31:0] A, B,
    input [2:0]  ALUControl,
    output [31:0] Result,
    output        Carry, OverFlow, Zero, Negative,
    output        tmr_fault
);

    // Wires for 3 redundant ALU outputs
    wire [31:0] r0, r1, r2;
    wire c0, c1, c2;
    wire ov0, ov1, ov2;
    wire z0, z1, z2;
    wire n0, n1, n2;

    ALU_orig alu0 (.A(A), .B(B), .ALUControl(ALUControl), 
                   .Result(r0), .Carry(c0), .OverFlow(ov0), .Zero(z0), .Negative(n0));

    ALU_orig alu1 (.A(A), .B(B), .ALUControl(ALUControl), 
                   .Result(r1), .Carry(c1), .OverFlow(ov1), .Zero(z1), .Negative(n1));

    ALU_orig alu2 (.A(A), .B(B), .ALUControl(ALUControl), 
                   .Result(r2), .Carry(c2), .OverFlow(ov2), .Zero(z2), .Negative(n2));

    //  Majority Voter 
    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin : vote_loop
            assign Result[i] = (r0[i] & r1[i]) |
                               (r1[i] & r2[i]) |
                               (r0[i] & r2[i]);
        end
    endgenerate

    //  Majority Vote 
    assign Carry    = (c0 & c1) | (c1 & c2) | (c0 & c2);
    assign OverFlow = (ov0 & ov1) | (ov1 & ov2) | (ov0 & ov2);
    assign Zero     = (z0 & z1) | (z1 & z2) | (z0 & z2);
    assign Negative = (n0 & n1) | (n1 & n2) | (n0 & n2);

    //  Fault Detection 
    assign tmr_fault = (r0 != r1) | (r1 != r2) | (r0 != r2) |
                       (c0 != c1) | (c1 != c2) | 
                       (ov0 != ov1) | (ov1 != ov2) |
                       (z0 != z1) | (z1 != z2) |
                       (n0 != n1) | (n1 != n2);

endmodule
