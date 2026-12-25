module PCAdd4 (PC, PC_PLUS_4);

    input  [31:0] PC;
    output [31:0] PC_PLUS_4;
    // The output will be the value in PC + d4
    assign PC_PLUS_4 = PC + 32'd4;

endmodule
