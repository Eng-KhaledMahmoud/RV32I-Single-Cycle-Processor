module PCAddBranch (PC, Imm, Branch_Target);

    input  [31:0] PC;
    input  [31:0] Imm;
    output [31:0] Branch_Target;
// The branch target will be = the sum of the program counter and the imm
    assign Branch_Target = PC + Imm;

endmodule
