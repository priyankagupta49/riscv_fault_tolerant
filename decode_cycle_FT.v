
module decode_cycle(
    input clk, rst,
    input [31:0] InstrD, PCD, PCPlus4D, ResultW,
    input RegWriteW,
    input [4:0] RDW,
     input FlushD, 

    output RegWriteE, ALUSrcE, MemWriteE, ResultSrcE, BranchE,
    output [2:0] ALUControlE,
    output [31:0] RD1_E, RD2_E, Imm_Ext_E,
    output [4:0] RS1_E, RS2_E, RD_E,
    output [31:0] PCE, PCPlus4E,

    output decode_parity_error     
);

    wire RegWriteD, ALUSrcD, MemWriteD, ResultSrcD, BranchD;
    wire [1:0] ImmSrcD;
    wire [2:0] ALUControlD;
    wire [31:0] RD1_D, RD2_D, Imm_Ext_D;
   assign FlushD=1'b0;
    // Control Unit
    Control_Unit_Top control ( .Op(InstrD[6:0]),
        .RegWrite(RegWriteD),
        .ImmSrc(ImmSrcD),
        .ALUSrc(ALUSrcD),
        .MemWrite(MemWriteD),
        .ResultSrc(ResultSrcD),
        .Branch(BranchD),
        .funct3(InstrD[14:12]),
        .funct7(InstrD[31:25]),
        .ALUControl(ALUControlD));

    // Register File
    Register_File rf ( .clk(clk),
        .rst(rst),
        .WE3(RegWriteW),
        .WD3(ResultW),
        .A1(InstrD[19:15]),
        .A2(InstrD[24:20]),
        .A3(RDW),
        .RD1(RD1_D),
        .RD2(RD2_D));

    // Sign Extension
    Sign_Extend extension (.In(InstrD),
        .Imm_Ext(Imm_Ext_D),
        .ImmSrc(ImmSrcD));

   

    wire p_err_ctrl, p_err_R1, p_err_R2, p_err_imm, p_err_rd, p_err_pc, p_err_pc4, p_err_rs1, p_err_rs2, p_err_aluctrl;

    // Control signals
    Parity_Reg #(5) ctrl_reg ( .clk(clk), .rst(rst), .flush(FlushD),
        .d({RegWriteD, ALUSrcD, MemWriteD, ResultSrcD, BranchD}),
        .q({RegWriteE, ALUSrcE, MemWriteE, ResultSrcE, BranchE}),
        .parity_error(p_err_ctrl)
    );

    // ALU Control (3 bits)
    Parity_Reg #(3) alu_ctrl (
        .clk(clk), .rst(rst), .flush(FlushD),
        .d(ALUControlD),
        .q(ALUControlE),
        .parity_error(p_err_aluctrl)
    );

    // Register values
    Parity_Reg #(32) reg_R1 ( .clk(clk), .rst(rst), .flush(FlushD),
        .d(RD1_D), .q(RD1_E), .parity_error(p_err_R1) );

    Parity_Reg #(32) reg_R2 ( .clk(clk), .rst(rst), .flush(FlushD),
        .d(RD2_D), .q(RD2_E), .parity_error(p_err_R2) );

    // Immediate
    Parity_Reg #(32) reg_imm ( .clk(clk), .rst(rst), .flush(FlushD),
        .d(Imm_Ext_D), .q(Imm_Ext_E), .parity_error(p_err_imm) );

    // Destination
    Parity_Reg #(5) reg_rd ( .clk(clk), .rst(rst), .flush(FlushD),
        .d(InstrD[11:7]), .q(RD_E), .parity_error(p_err_rd) );

    // RS1
    Parity_Reg #(5) reg_rs1 ( .clk(clk), .rst(rst), .flush(FlushD),
        .d(InstrD[19:15]), .q(RS1_E), .parity_error(p_err_rs1) );

    // RS2
    Parity_Reg #(5) reg_rs2 ( .clk(clk), .rst(rst), .flush(FlushD),
        .d(InstrD[24:20]), .q(RS2_E), .parity_error(p_err_rs2) );

    // PC + PCPlus4
    Parity_Reg #(32) reg_pc ( .clk(clk), .rst(rst), .flush(FlushD),
        .d(PCD), .q(PCE), .parity_error(p_err_pc) );

    Parity_Reg #(32) reg_pc4 ( .clk(clk), .rst(rst), .flush(FlushD),
        .d(PCPlus4D), .q(PCPlus4E), .parity_error(p_err_pc4) );

    
    assign decode_parity_error =
        p_err_ctrl | p_err_aluctrl |
        p_err_R1 | p_err_R2 | p_err_imm |
        p_err_rd | p_err_rs1 | p_err_rs2 |
        p_err_pc | p_err_pc4;


endmodule
