module InstructionMemory (
    input  [31:0] PC,
    output [31:0] Instruction
);

    // Program is stored directly in the code (no external file needed)
    reg [31:0] Memory [0:255];

    integer i;

    initial begin
        // Default: fill with NOP (addi x0, x0, 0)
        for (i = 0; i < 256; i = i + 1)
            Memory[i] = 32'h00000013;

        Memory[0] = 32'h00a00093;   // addi x1, x0, 10
        Memory[1] = 32'hffd00113;   // addi x2, x0, -3
        Memory[2] = 32'h002081b3;   // add x3, x1, x2
        Memory[3] = 32'h40208233;   // sub x4, x1, x2
        Memory[4] = 32'h0020f2b3;   // and x5, x1, x2
        Memory[5] = 32'h0020e333;   // or x6, x1, x2
        Memory[6] = 32'h0020c3b3;   // xor x7, x1, x2
        Memory[7] = 32'h00112433;   // slt x8, x2, x1
        Memory[8] = 32'h001134b3;   // sltu x9, x2, x1
        Memory[9] = 32'h00109533;   // sll x10, x1, x1
        Memory[10] = 32'h00400613;   // addi x12, x0, 4
        Memory[11] = 32'h00c156b3;   // srl x13, x2, x12
        Memory[12] = 32'h40c15733;   // sra x14, x2, x12
        Memory[13] = 32'h0060f793;   // andi x15, x1, 6
        Memory[14] = 32'h0050e813;   // ori x16, x1, 5
        Memory[15] = 32'hfff0c893;   // xori x17, x1, -1
        Memory[16] = 32'h40008913;   // addi x18, x1, 1024
        Memory[17] = 32'h00302023;   // sw x3, 0(x0)
        Memory[18] = 32'h00402223;   // sw x4, 4(x0)
        Memory[19] = 32'h00002983;   // lw x19, 0(x0)
        Memory[20] = 32'h00402a03;   // lw x20, 4(x0)
        Memory[21] = 32'h00800a93;   // addi x21, x0, 8
        Memory[22] = 32'h005aa223;   // sw x5, 4(x21)
        Memory[23] = 32'h00c02b03;   // lw x22, 12(x0)
        Memory[24] = 32'h00500013;   // addi x0, x0, 5
        Memory[25] = 32'h00108463;   // beq x1, x1, 8
        Memory[26] = 32'h001f0f13;   // addi x30, x30, 1
        Memory[27] = 32'h00208463;   // beq x1, x2, 8
        Memory[28] = 32'h001e8e93;   // addi x29, x29, 1
        Memory[29] = 32'h00209463;   // bne x1, x2, 8
        Memory[30] = 32'h001f0f13;   // addi x30, x30, 1
        Memory[31] = 32'h00109463;   // bne x1, x1, 8
        Memory[32] = 32'h001e8e93;   // addi x29, x29, 1
        Memory[33] = 32'h00114463;   // blt x2, x1, 8
        Memory[34] = 32'h001f0f13;   // addi x30, x30, 1
        Memory[35] = 32'h0020c463;   // blt x1, x2, 8
        Memory[36] = 32'h001e8e93;   // addi x29, x29, 1
        Memory[37] = 32'h0020d463;   // bge x1, x2, 8
        Memory[38] = 32'h001f0f13;   // addi x30, x30, 1
        Memory[39] = 32'h00115463;   // bge x2, x1, 8
        Memory[40] = 32'h001e8e93;   // addi x29, x29, 1
        Memory[41] = 32'h0020e463;   // bltu x1, x2, 8
        Memory[42] = 32'h001f0f13;   // addi x30, x30, 1
        Memory[43] = 32'h00116463;   // bltu x2, x1, 8
        Memory[44] = 32'h001e8e93;   // addi x29, x29, 1
        Memory[45] = 32'h00117463;   // bgeu x2, x1, 8
        Memory[46] = 32'h001f0f13;   // addi x30, x30, 1
        Memory[47] = 32'h0020f463;   // bgeu x1, x2, 8
        Memory[48] = 32'h001e8e93;   // addi x29, x29, 1
        Memory[49] = 32'h00300d13;   // addi x26, x0, 3
        Memory[50] = 32'h001c8c93;   // addi x25, x25, 1
        Memory[51] = 32'hffac9ee3;   // bne x25, x26, -4
        Memory[52] = 32'h00800def;   // jal x27, 8
        Memory[53] = 32'h001f0f13;   // addi x30, x30, 1
        Memory[54] = 32'h0000006f;   // jal x0, 0
    end

    // Combinational instruction read
    assign Instruction = Memory[PC[9:2]];

endmodule
