module PC_Register (PC_NEXT, PC, rst, clk);

    input  [31:0] PC_NEXT;
    input         clk;
    input         rst;      // active-low synchronous reset
    output reg [31:0] PC;

    // Avoid X before the first clock edge
    initial PC = 32'h00000000;

    always @(posedge clk) begin
        if (rst == 1'b0) // when rst = 0 .. it will reset it
            PC <= 32'h00000000;
        else // when rst = 1 .. the input will pass to the output
            PC <= PC_NEXT;
    end

endmodule
