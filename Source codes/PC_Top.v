module PC_Top (clk, rst, pcs_src, imm, pc_current, pc_plus_4);

    input         clk;
    input         rst;
    input         pcs_src;
    input  [31:0] imm;
    output [31:0] pc_current;
    output [31:0] pc_plus_4;

    wire   [31:0] next_pc;
    wire   [31:0] branch_target;

    // 1. PC Register
    PC_Register u_pc_reg (
        .PC_NEXT(next_pc),
        .PC(pc_current),
        .rst(rst),
        .clk(clk)
    );

    // 2. PC Add 4 Adder
    PCAdd4 u_pc_add4 (
        .PC(pc_current),
        .PC_PLUS_4(pc_plus_4)
    );

    // 3. PC Add Branch Adder
    PCAddBranch u_pc_add_branch (
        .PC(pc_current),
        .Imm(imm),
        .Branch_Target(branch_target)
    );

    // 4. PC Next Mux
    PCNextMux u_pc_next_mux (
        .PCS_SRC(pcs_src),
        .PC_PLUS_4(pc_plus_4),
        .Branch_Target(branch_target),
        .NEXT_PC(next_pc)
    );

endmodule
