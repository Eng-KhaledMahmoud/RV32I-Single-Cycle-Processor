module control_unit (
    input  wire [6:0] op,        // instr[6:0]
    input  wire [2:0] funct3,    // instr[14:12]
    input  wire       funct7_5,  // instr[30]
    input  wire       Zero,      // from ALU (A == B)
    input  wire       Less,      // from ALU (A <  B signed)
    input  wire       LessU,     // from ALU (A <  B unsigned)

    output wire       PCSrc,
    output wire       RegWrite,
    output wire [1:0] ResultSrc, // 00: ALUResult, 01: ReadData, 10: PC+4
    output wire       MemWrite,
    output reg  [3:0] ALUControl,
    output wire       ALUSrc,    // 0: RD2, 1: ImmExt
    output wire [1:0] ImmSrc     // 00: I, 01: S, 10: B, 11: J
);

    // Opcodes

    localparam OP_R      = 7'b0110011;
    localparam OP_I      = 7'b0010011;
    localparam OP_LOAD   = 7'b0000011;
    localparam OP_STORE  = 7'b0100011;
    localparam OP_BRANCH = 7'b1100011;
    localparam OP_JAL    = 7'b1101111;


    // ALUControl encoding

    localparam ALU_ADD  = 4'b0000;
    localparam ALU_SUB  = 4'b0001;
    localparam ALU_AND  = 4'b0010;
    localparam ALU_OR   = 4'b0011;
    localparam ALU_XOR  = 4'b0100;
    localparam ALU_SLT  = 4'b0101;
    localparam ALU_SLTU = 4'b0110;
    localparam ALU_SLL  = 4'b0111;
    localparam ALU_SRL  = 4'b1000;
    localparam ALU_SRA  = 4'b1001;

   
    // Main Decoder

    reg       regwrite_r, alusrc_r, memwrite_r, branch_r, jump_r;
    reg [1:0] resultsrc_r, immsrc_r, aluop_r;

    always @(*) begin
        // defaults (unknown instruction = no side effects)
        regwrite_r  = 1'b0;
        immsrc_r    = 2'b00;
        alusrc_r    = 1'b0;
        memwrite_r  = 1'b0;
        resultsrc_r = 2'b00;
        branch_r    = 1'b0;
        jump_r      = 1'b0;
        aluop_r     = 2'b00;

        case (op)
            OP_R: begin
                regwrite_r = 1'b1;
                aluop_r    = 2'b10;
            end
            OP_I: begin
                regwrite_r = 1'b1;
                immsrc_r   = 2'b00;
                alusrc_r   = 1'b1;
                aluop_r    = 2'b10;
            end
            OP_LOAD: begin          // LW
                regwrite_r  = 1'b1;
                immsrc_r    = 2'b00;
                alusrc_r    = 1'b1;
                resultsrc_r = 2'b01;
                aluop_r     = 2'b00; // ADD
            end
            OP_STORE: begin         // SW
                immsrc_r   = 2'b01;
                alusrc_r   = 1'b1;
                memwrite_r = 1'b1;
                aluop_r    = 2'b00; // ADD
            end
            OP_BRANCH: begin
                immsrc_r = 2'b10;
                branch_r = 1'b1;
                aluop_r  = 2'b01;   // SUB
            end
            OP_JAL: begin
                regwrite_r  = 1'b1;
                immsrc_r    = 2'b11;
                resultsrc_r = 2'b10; // PC+4
                jump_r      = 1'b1;
            end
            default: ;
        endcase
    end

    assign RegWrite  = regwrite_r;
    assign ImmSrc    = immsrc_r;
    assign ALUSrc    = alusrc_r;
    assign MemWrite  = memwrite_r;
    assign ResultSrc = resultsrc_r;

    //--------------------------------------------------------
    // ALU Decoder
    //   aluop 00 : ADD (LW / SW)
    //   aluop 01 : SUB (Branch)
    //   aluop 10 : by funct3 (R-type / I-type)
    //-------------------------------------------------------- 
    always @(*) begin
        case (aluop_r)
            2'b00: ALUControl = ALU_ADD;
            2'b01: ALUControl = ALU_SUB;
            default: begin
                case (funct3)
                    // SUB only for R-type (op[5]=1); in ADDI bit 30 is part of the immediate
                    3'b000: ALUControl = (op[5] & funct7_5) ? ALU_SUB : ALU_ADD;
                    3'b001: ALUControl = ALU_SLL;
                    3'b010: ALUControl = ALU_SLT;
                    3'b011: ALUControl = ALU_SLTU;
                    3'b100: ALUControl = ALU_XOR;
                    3'b101: ALUControl = funct7_5 ? ALU_SRA : ALU_SRL;
                    3'b110: ALUControl = ALU_OR;
                    3'b111: ALUControl = ALU_AND;
                    default: ALUControl = ALU_ADD;
                endcase
            end
        endcase
    end


    // Branch Condition + PCSrc

    reg branch_taken;

    always @(*) begin
        case (funct3)
            3'b000:  branch_taken =  Zero;   // BEQ
            3'b001:  branch_taken = ~Zero;   // BNE
            3'b100:  branch_taken =  Less;   // BLT
            3'b101:  branch_taken = ~Less;   // BGE
            3'b110:  branch_taken =  LessU;  // BLTU
            3'b111:  branch_taken = ~LessU;  // BGEU
            default: branch_taken = 1'b0;
        endcase
    end

    assign PCSrc = (branch_r & branch_taken) | jump_r;

endmodule
