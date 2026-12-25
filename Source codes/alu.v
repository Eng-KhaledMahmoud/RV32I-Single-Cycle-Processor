`timescale 1ns / 1ps

module alu(
    input  wire [31:0] SrcA,
    input  wire [31:0] SrcB,
    input  wire [3:0]  AluControl,
    output wire        Less_flag,    // signed   A < B
    output wire        LessU_flag,   // unsigned A < B
    output wire        Zero_flag,    // A == B
    output reg  [31:0] AluResult
);

    always @(*) begin
        case (AluControl)
            4'b0000: AluResult = SrcA + SrcB;                                     // ADD
            4'b0001: AluResult = SrcA - SrcB;                                     // SUB
            4'b0010: AluResult = SrcA & SrcB;                                     // AND
            4'b0011: AluResult = SrcA | SrcB;                                     // OR
            4'b0100: AluResult = SrcA ^ SrcB;                                     // XOR
            4'b0101: AluResult = ($signed(SrcA) < $signed(SrcB)) ? 32'd1 : 32'd0; // SLT
            4'b0110: AluResult = (SrcA < SrcB) ? 32'd1 : 32'd0;                   // SLTU
            4'b0111: AluResult = SrcA << SrcB[4:0];                               // SLL
            4'b1000: AluResult = SrcA >> SrcB[4:0];                               // SRL
            4'b1001: AluResult = $signed(SrcA) >>> SrcB[4:0];                     // SRA
            default: AluResult = 32'd0;
        endcase
    end

    // Flags: direct comparison between SrcA and SrcB (independent of AluControl)
    assign Zero_flag  = (SrcA == SrcB);
    assign Less_flag  = ($signed(SrcA) < $signed(SrcB));
    assign LessU_flag = (SrcA < SrcB);

endmodule
