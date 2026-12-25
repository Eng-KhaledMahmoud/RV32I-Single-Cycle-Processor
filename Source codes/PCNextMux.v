module PCNextMux (PCS_SRC, PC_PLUS_4, Branch_Target, NEXT_PC);

    input         PCS_SRC;
    input  [31:0] PC_PLUS_4;
    input  [31:0] Branch_Target;
    output [31:0] NEXT_PC;
// if the PCS_SRC =1 Next_PC will be = to the branch target
// if the PCS_SRC =0 Next_PC will be = to PC_PLUS_4
    assign NEXT_PC = PCS_SRC ? Branch_Target : PC_PLUS_4;

endmodule
