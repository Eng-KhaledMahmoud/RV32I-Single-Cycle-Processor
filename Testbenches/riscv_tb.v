`timescale 1ns/1ps
// Full-processor testbench
// and compares all 32 registers + data memory with expected values.
module riscv_tb;
    reg clk = 0, rst = 0;   // rst is active-low
    integer errors = 0, cycles = 0;
    localparam HALT_PC = 32'd216;   // jal x0, 0 (end of program)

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
            end else
                $display("[PASS] x%0d = %h", idx, expected);
        end
    endtask

    task check_mem;
        input integer widx;
        input [31:0] expected;
        begin
            if (dut.DM.Memory[widx] !== expected) begin
                errors = errors + 1;
                $display("[FAIL] mem[%0d] = %h, expected %h", widx, dut.DM.Memory[widx], expected);
            end else
                $display("[PASS] mem[%0d] = %h", widx, expected);
        end
    endtask

    initial begin
        $dumpfile("riscv_tb.vcd");
        $dumpvars(0, riscv_tb);
        repeat (2) @(posedge clk);
        #1 rst = 1;

        // run until the program reaches the final infinite loop
        while (dut.PC !== HALT_PC && cycles < 2000) begin
            @(posedge clk);
            cycles = cycles + 1;
        end
        repeat (2) @(posedge clk);
        #1;

        if (cycles >= 2000) begin
            errors = errors + 1;
            $display("[FAIL] timeout: PC never reached HALT_PC (PC = %h)", dut.PC);
        end

        $display("---- registers ----");
        check_reg(0, 32'h00000000);
        check_reg(1, 32'h0000000a);
        check_reg(2, 32'hfffffffd);
        check_reg(3, 32'h00000007);
        check_reg(4, 32'h0000000d);
        check_reg(5, 32'h00000008);
        check_reg(6, 32'hffffffff);
        check_reg(7, 32'hfffffff7);
        check_reg(8, 32'h00000001);
        check_reg(9, 32'h00000000);
        check_reg(10, 32'h00002800);
        check_reg(11, 32'h00000000);
        check_reg(12, 32'h00000004);
        check_reg(13, 32'h0fffffff);
        check_reg(14, 32'hffffffff);
        check_reg(15, 32'h00000002);
        check_reg(16, 32'h0000000f);
        check_reg(17, 32'hfffffff5);
        check_reg(18, 32'h0000040a);
        check_reg(19, 32'h00000007);
        check_reg(20, 32'h0000000d);
        check_reg(21, 32'h00000008);
        check_reg(22, 32'h00000008);
        check_reg(23, 32'h00000000);
        check_reg(24, 32'h00000000);
        check_reg(25, 32'h00000003);
        check_reg(26, 32'h00000003);
        check_reg(27, 32'h000000d4);
        check_reg(28, 32'h00000000);
        check_reg(29, 32'h00000006);
        check_reg(30, 32'h00000000);
        check_reg(31, 32'h00000000);
        $display("---- data memory ----");
        check_mem(0, 32'h00000007);
        check_mem(1, 32'h0000000d);
        check_mem(2, 32'h00000000);
        check_mem(3, 32'h00000008);

        $display("============================================");
        $display(" Cycles : %0d", cycles);
        $display(" Errors : %0d", errors);
        if (errors == 0) $display(" RESULT: PROCESSOR PASSED ALL CHECKS");
        else             $display(" RESULT: SOME CHECKS FAILED");
        $display("============================================");
        $finish;
    end
endmodule
