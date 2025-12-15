module ALU_Decoder(
    input [1:0] ALUOp,      // From Main Decoder
    input [2:0] funct3,     // From Instruction
    input [6:0] funct7,     // From Instruction (Only funct7[5] is needed)
    output reg [2:0] ALUControl
);

    // ALUControl Assignments (RV32I Base Set):
    // 3'b000: ADD
    // 3'b001: SUB
    // 3'b010: AND
    // 3'b011: OR
    // 3'b100: XOR
    // 3'b101: SLT (Set Less Than)
    // 3'b110: SLL
    // 3'b111: SRL/SRA

    always @(*) begin
        case(ALUOp)
            // ----------------------------------------------------
            // 2'b00: I-Type (Load/ALU Imm) or S-Type (Store)
            // All these operations are essentially ADD (PC+offset, or RS1+offset)
            // ----------------------------------------------------
            2'b00: ALUControl = 3'b000; // ADD (for effective address calculation)
            
            // ----------------------------------------------------
            // 2'b01: B-Type (Branch)
            // All branches use SUB to check A - B = 0 (Zero flag)
            // ----------------------------------------------------
            2'b01: ALUControl = 3'b001; // SUB (for comparison)

            // ----------------------------------------------------
            // 2'b10: R-Type (Register-Register)
            // Use funct3 and funct7[5] to determine operation
            // ----------------------------------------------------
            2'b10: begin 
                case(funct3)
                    3'b000: ALUControl = (funct7[5]) ? 3'b001 : 3'b000; // SUB (if funct7[5]=1) or ADD (if funct7[5]=0)
                    3'b001: ALUControl = 3'b110; // SLL
                    3'b010: ALUControl = 3'b101; // SLT
                    3'b011: ALUControl = 3'b101; // SLTU (Same operation in a signed ALU)
                    3'b100: ALUControl = 3'b100; // XOR
                    3'b101: ALUControl = (funct7[5]) ? 3'b111 : 3'b111; // SRA (if funct7[5]=1) or SRL (if funct7[5]=0) - Both are 3'b111 in simple design
                    3'b110: ALUControl = 3'b011; // OR
                    3'b111: ALUControl = 3'b010; // AND
                    default: ALUControl = 3'b000; // Default to ADD
                endcase
            end
            
            // ----------------------------------------------------
            // Default case for safety
            // ----------------------------------------------------
            default: ALUControl = 3'b000; // Default to ADD
        endcase
    end

endmodule