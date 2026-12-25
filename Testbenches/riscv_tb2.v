`timescale 1ns/1ps
// Test 2: real programs on the processor
//   1) sum 1..10          -> x10 = 55
//   2) fibonacci (10)     -> mem[16..25]
//   3) bubble sort (6)    -> mem[0..5] sorted (signed, with negatives)
//   4) shift-add multiply -> x11 = 13 * 11 = 143
// The program is loaded straight into InstructionMemory from here (no file needed).
module riscv_tb2;
    reg clk = 0, rst = 0;   // rst is active-low
    integer errors = 0, cycles = 0, k;
    localparam HALT_PC = 32'd224;

    wire [31:0] pc_o, instr_o;
    RISC_V_Top dut (.clk(clk), .rst(rst), .PC(pc_o), .Instruction(instr_o));

    always #5 clk = ~clk;

    task check_reg;
        input integer idx;
        input [31:0] expected;
        begin
            if (dut.RF.registers[idx] !== expected) begin
                errors = errors + 1;
                $display("[FAIL] x%0d = %h, expected %h", idx, dut.RF.registers[idx], expected);
            end
        end
    endtask

    task check_mem;
        input integer widx;
        input [31:0] expected;
        begin
            if (dut.DM.Memory[widx] !== expected) begin
                errors = errors + 1;
                $display("[FAIL] mem[%0d] = %h, expected %h", widx, dut.DM.Memory[widx], expected);
            end
        end
    endtask

    initial begin
        // load the program while reset is still active (before the first clock edge)
        #1;
        dut.IM.Memory[0] = 32'h00000093;   // addi x1, x0, 0
        dut.IM.Memory[1] = 32'h00100113;   // addi x2, x0, 1
        dut.IM.Memory[2] = 32'h00b00193;   // addi x3, x0, 11
        dut.IM.Memory[3] = 32'h002080b3;   // add x1, x1, x2
        dut.IM.Memory[4] = 32'h00110113;   // addi x2, x2, 1
        dut.IM.Memory[5] = 32'hfe311ce3;   // bne x2, x3, sum_loop (-8)
        dut.IM.Memory[6] = 32'h00008533;   // add x10, x1, x0
        dut.IM.Memory[7] = 32'h00000213;   // addi x4, x0, 0
        dut.IM.Memory[8] = 32'h00100293;   // addi x5, x0, 1
        dut.IM.Memory[9] = 32'h04000313;   // addi x6, x0, 64
        dut.IM.Memory[10] = 32'h00000393;   // addi x7, x0, 0
        dut.IM.Memory[11] = 32'h00a00413;   // addi x8, x0, 10
        dut.IM.Memory[12] = 32'h00432023;   // sw x4, 0(x6)
        dut.IM.Memory[13] = 32'h005204b3;   // add x9, x4, x5
        dut.IM.Memory[14] = 32'h00028233;   // add x4, x5, x0
        dut.IM.Memory[15] = 32'h000482b3;   // add x5, x9, x0
        dut.IM.Memory[16] = 32'h00430313;   // addi x6, x6, 4
        dut.IM.Memory[17] = 32'h00138393;   // addi x7, x7, 1
        dut.IM.Memory[18] = 32'hfe8394e3;   // bne x7, x8, fib_loop (-24)
        dut.IM.Memory[19] = 32'h00500613;   // addi x12, x0, 5
        dut.IM.Memory[20] = 32'h00c02023;   // sw x12, 0(x0)
        dut.IM.Memory[21] = 32'hffe00613;   // addi x12, x0, -2
        dut.IM.Memory[22] = 32'h00c02223;   // sw x12, 4(x0)
        dut.IM.Memory[23] = 32'h00900613;   // addi x12, x0, 9
        dut.IM.Memory[24] = 32'h00c02423;   // sw x12, 8(x0)
        dut.IM.Memory[25] = 32'h00000613;   // addi x12, x0, 0
        dut.IM.Memory[26] = 32'h00c02623;   // sw x12, 12(x0)
        dut.IM.Memory[27] = 32'hff900613;   // addi x12, x0, -7
        dut.IM.Memory[28] = 32'h00c02823;   // sw x12, 16(x0)
        dut.IM.Memory[29] = 32'h00300613;   // addi x12, x0, 3
        dut.IM.Memory[30] = 32'h00c02a23;   // sw x12, 20(x0)
        dut.IM.Memory[31] = 32'h00500693;   // addi x13, x0, 5
        dut.IM.Memory[32] = 32'h00000713;   // addi x14, x0, 0
        dut.IM.Memory[33] = 32'h01400793;   // addi x15, x0, 20
        dut.IM.Memory[34] = 32'h00072803;   // lw x16, 0(x14)
        dut.IM.Memory[35] = 32'h00472883;   // lw x17, 4(x14)
        dut.IM.Memory[36] = 32'h0108d663;   // bge x17, x16, no_swap (+12)
        dut.IM.Memory[37] = 32'h01172023;   // sw x17, 0(x14)
        dut.IM.Memory[38] = 32'h01072223;   // sw x16, 4(x14)
        dut.IM.Memory[39] = 32'h00470713;   // addi x14, x14, 4
        dut.IM.Memory[40] = 32'hfef714e3;   // bne x14, x15, inner_loop (-24)
        dut.IM.Memory[41] = 32'hfff68693;   // addi x13, x13, -1
        dut.IM.Memory[42] = 32'hfc069ce3;   // bne x13, x0, pass_loop (-40)
        dut.IM.Memory[43] = 32'h00d00913;   // addi x18, x0, 13
        dut.IM.Memory[44] = 32'h00b00993;   // addi x19, x0, 11
        dut.IM.Memory[45] = 32'h00000593;   // addi x11, x0, 0
        dut.IM.Memory[46] = 32'h00100a93;   // addi x21, x0, 1
        dut.IM.Memory[47] = 32'h02098063;   // beq x19, x0, mul_done (+32)
        dut.IM.Memory[48] = 32'h00100a13;   // addi x20, x0, 1
        dut.IM.Memory[49] = 32'h0149fa33;   // and x20, x19, x20
        dut.IM.Memory[50] = 32'h000a0463;   // beq x20, x0, skip_add (+8)
        dut.IM.Memory[51] = 32'h012585b3;   // add x11, x11, x18
        dut.IM.Memory[52] = 32'h01591933;   // sll x18, x18, x21
        dut.IM.Memory[53] = 32'h0159d9b3;   // srl x19, x19, x21
        dut.IM.Memory[54] = 32'hfe5ff06f;   // jal x0, mul_loop (-28)
        dut.IM.Memory[55] = 32'h4d200f93;   // addi x31, x0, 1234
        dut.IM.Memory[56] = 32'h0000006f;   // jal x0, halt (+0)

        repeat (2) @(posedge clk);
        #1 rst = 1;

        while (dut.PC !== HALT_PC && cycles < 5000) begin
            @(posedge clk);
            cycles = cycles + 1;
        end
        repeat (2) @(posedge clk);
        #1;

        if (cycles >= 5000) begin
            errors = errors + 1;
            $display("[FAIL] timeout: PC = %h", dut.PC);
        end

        $display("================ RESULTS ================");
        $display(" Sum 1..10          : %0d   (expected 55)",  dut.RF.registers[10]);
        $display(" 13 * 11 (shift-add): %0d  (expected 143)", dut.RF.registers[11]);
        $write  (" Fibonacci         :");
        for (k = 16; k < 26; k = k + 1) $write(" %0d", dut.DM.Memory[k]);
        $display("");
        $write  (" Sorted array      :");
        for (k = 0; k < 6; k = k + 1) $write(" %0d", $signed(dut.DM.Memory[k]));
        $display("   (expected -7 -2 0 3 5 9)");
        $display(" End marker x31    : %0d  (expected 1234)", dut.RF.registers[31]);
        $display("=========================================");

        check_reg(0, 32'h00000000);
        check_reg(1, 32'h00000037);
        check_reg(2, 32'h0000000b);
        check_reg(3, 32'h0000000b);
        check_reg(4, 32'h00000037);
        check_reg(5, 32'h00000059);
        check_reg(6, 32'h00000068);
        check_reg(7, 32'h0000000a);
        check_reg(8, 32'h0000000a);
        check_reg(9, 32'h00000059);
        check_reg(10, 32'h00000037);
        check_reg(11, 32'h0000008f);
        check_reg(12, 32'h00000003);
        check_reg(13, 32'h00000000);
        check_reg(14, 32'h00000014);
        check_reg(15, 32'h00000014);
        check_reg(16, 32'h00000005);
        check_reg(17, 32'h00000009);
        check_reg(18, 32'h000000d0);
        check_reg(19, 32'h00000000);
        check_reg(20, 32'h00000001);
        check_reg(21, 32'h00000001);
        check_reg(22, 32'h00000000);
        check_reg(23, 32'h00000000);
        check_reg(24, 32'h00000000);
        check_reg(25, 32'h00000000);
        check_reg(26, 32'h00000000);
        check_reg(27, 32'h00000000);
        check_reg(28, 32'h00000000);
        check_reg(29, 32'h00000000);
        check_reg(30, 32'h00000000);
        check_reg(31, 32'h000004d2);
        check_mem(0, 32'hfffffff9);
        check_mem(1, 32'hfffffffe);
        check_mem(2, 32'h00000000);
        check_mem(3, 32'h00000003);
        check_mem(4, 32'h00000005);
        check_mem(5, 32'h00000009);
        check_mem(16, 32'h00000000);
        check_mem(17, 32'h00000001);
        check_mem(18, 32'h00000001);
        check_mem(19, 32'h00000002);
        check_mem(20, 32'h00000003);
        check_mem(21, 32'h00000005);
        check_mem(22, 32'h00000008);
        check_mem(23, 32'h0000000d);
        check_mem(24, 32'h00000015);
        check_mem(25, 32'h00000022);

        $display(" Cycles : %0d", cycles);
        $display(" Errors : %0d", errors);
        if (errors == 0) $display(" RESULT: TEST 2 PASSED (real programs)");
        else             $display(" RESULT: TEST 2 FAILED");
        $finish;
    end
endmodule
