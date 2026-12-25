`timescale 1ns / 1ps

// Top-level integration for the single-cycle RISC-V processor.
// rst is active-low (rst=0 resets the PC).

module RISC_V_Top (
    input  wire        clk,
    input  wire        rst,
    output wire [31:0] PC,
    output wire [31:0] Instruction
);

    // =====================================================
    // Internal wires
    // =====================================================

    // PC / Instruction path
    wire [31:0] PCPlus4;
    wire        PCSrc;

    // Register File
    wire [31:0] RD1;
    wire [31:0] RD2;
    wire [31:0] Result;
    wire        RegWrite;

    // Immediate Generator and ALU input mux
    wire [31:0] ImmExt;
    wire [31:0] SrcB;
    wire        ALUSrc;
    wire [1:0]  ImmSrc;

    // ALU
    wire [31:0] ALUResult;
    wire [3:0]  ALUControl;
    wire        Zero;
    wire        Less;
    wire        LessU;

    // Data Memory / write-back control
    wire [31:0] ReadData;
    wire        MemWrite;
    wire [1:0]  ResultSrc;

    // =====================================================
    // 1. Program Counter subsystem
    // =====================================================
    PC_Top PC_Unit (
        .clk         (clk),
        .rst         (rst),
        .pcs_src     (PCSrc),
        .imm         (ImmExt),
        .pc_current  (PC),
        .pc_plus_4   (PCPlus4)
    );

    // =====================================================
    // 2. Instruction Memory
    // =====================================================
    InstructionMemory IM (
        .PC          (PC),
        .Instruction (Instruction)
    );

    // =====================================================
    // 3. Main Control Unit
    // =====================================================
    control_unit CU (
        .op          (Instruction[6:0]),
        .funct3      (Instruction[14:12]),
        .funct7_5    (Instruction[30]),
        .Zero        (Zero),
        .Less        (Less),
        .LessU       (LessU),
        .PCSrc       (PCSrc),
        .RegWrite    (RegWrite),
        .ResultSrc   (ResultSrc),
        .MemWrite    (MemWrite),
        .ALUControl  (ALUControl),
        .ALUSrc      (ALUSrc),
        .ImmSrc      (ImmSrc)
    );

    // =====================================================
    // 4. Register File
    // =====================================================
    registerFile RF (
        .clk       (clk),
        .RegWrite  (RegWrite),
        .rs1       (Instruction[19:15]),
        .rs2       (Instruction[24:20]),
        .rd        (Instruction[11:7]),
        .WriteData (Result),
        .ReadData1 (RD1),
        .ReadData2 (RD2)
    );

    // =====================================================
    // 5. ALU
    // =====================================================
    alu ALU (
        .SrcA       (RD1),
        .SrcB       (SrcB),
        .AluControl (ALUControl),
        .Less_flag  (Less),
        .LessU_flag (LessU),
        .Zero_flag  (Zero),
        .AluResult  (ALUResult)
    );

    // =====================================================
    // 6. Data Memory
    // =====================================================
    DataMemory DM (
        .clk       (clk),
        .MemWrite  (MemWrite),
        .Address   (ALUResult),
        .WriteData (RD2),
        .ReadData  (ReadData)
    );

    // =====================================================
    // 7. Immediate Generator, ALU source mux, and write-back mux
    // =====================================================
    Imm_Top Imm_Unit (
        .Instr     (Instruction),
        .RD2       (RD2),
        .ALUResult (ALUResult),
        .ReadData  (ReadData),
        .PCPlus4   (PCPlus4),
        .ImmSrc    (ImmSrc),
        .ResultSrc (ResultSrc),
        .ALUSrc    (ALUSrc),
        .Result    (Result),
        .ImmExt    (ImmExt),
        .SrcB      (SrcB)
    );

endmodule
