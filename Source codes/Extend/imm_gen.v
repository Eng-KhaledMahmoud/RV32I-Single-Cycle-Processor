module extend (
    input      [31:0] instr,
    input      [1:0]  immsrc, // immediate type from Control Unit
    output reg [31:0] immext
);

    localparam imm_i = 2'b00;   // I-Type: ADDI, ANDI, ORI, XORI, LW
    localparam imm_s = 2'b01;   // S-Type: SW
    localparam imm_b = 2'b10;   // B-Type: BEQ, BNE, BLT, BGE, BLTU, BGEU
    localparam imm_j = 2'b11;   // J-Type: JAL

    always @(*) begin
        case (immsrc)
            imm_i:   immext = {{20{instr[31]}}, instr[31:20]};
            imm_s:   immext = {{20{instr[31]}}, instr[31:25], instr[11:7]};
            imm_b:   immext = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
            imm_j:   immext = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};
            default: immext = 32'b0;
        endcase
    end

endmodule
