module Imm_Top (
    input  [31:0] Instr,
    input  [31:0] RD2,
    input  [31:0] ALUResult,
    input  [31:0] ReadData,
    input  [31:0] PCPlus4,
    input  [1:0]  ImmSrc,
    input  [1:0]  ResultSrc,
    input         ALUSrc,
    output [31:0] Result,
    output [31:0] ImmExt,
    output [31:0] SrcB
);

    extend Extend (
        .instr  (Instr),
        .immsrc (ImmSrc),
        .immext (ImmExt)
    );

    srcB_mux SrcB_mux (
        .RD2    (RD2),
        .immext (ImmExt),
        .alusrc (ALUSrc),
        .srcB   (SrcB)
    );

    result_mux ResultMux (
        .alu_result (ALUResult),
        .read_data  (ReadData),
        .pc_plus4   (PCPlus4),
        .result_src (ResultSrc),
        .result     (Result)
    );

endmodule