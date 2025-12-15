module fetch_cycle(
    input clk, rst,
    input PCSrcE,
 input FlushE,
    input [31:0] PCTargetE,
    output [31:0] InstrD,
    output [31:0] PCD, PCPlus4D,
    output        fetch_parity_error   
);

    wire [31:0] PC_F, PCF, PCPlus4F;
    wire [31:0] InstrF;

    // PC Mux
    Mux PC_MUX (.a(PCPlus4F), .b(PCTargetE), .s(PCSrcE), .c(PC_F));

    // PC module
    PC_Module Program_Counter (.clk(clk), .rst(rst), .PC_Next(PC_F), .PC(PCF));

    // Instruction memory
    Instruction_Memory IMEM (.rst(rst), .A(PCF), .RD(InstrF));

    // PC + 4
    PC_Adder PC_adder (.a(PCF), .b(32'h4), .c(PCPlus4F));

    
    wire p_err_instr, p_err_pc, p_err_pc4;
    assign FlushE=1'b0;

    Parity_Reg #(32) IFID_Instr (
        .clk(clk), .rst(rst), .flush(FlushE),
        .d(InstrF),
        .q(InstrD),
        .parity_error(p_err_instr)
    );

    Parity_Reg #(32) IFID_PC (
        .clk(clk), .rst(rst), .flush(FlushE),
        .d(PCF),
        .q(PCD),
        .parity_error(p_err_pc)
    );

    Parity_Reg #(32) IFID_PCPlus4 (
        .clk(clk), .rst(rst), .flush(FlushE),
        .d(PCPlus4F),
        .q(PCPlus4D),
        .parity_error(p_err_pc4)
    );

  
    assign fetch_parity_error = p_err_instr | p_err_pc | p_err_pc4;

endmodule
