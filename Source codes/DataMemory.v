module DataMemory (
    input         clk,
    input         MemWrite,
    input  [31:0] Address,
    input  [31:0] WriteData,
    output [31:0] ReadData
);

    // 256 words, each word is 32 bits
    reg [31:0] Memory [0:255];

    integer i;

    // Initialize all memory locations to zero
    initial begin
        for (i = 0; i < 256; i = i + 1)
            Memory[i] = 32'b0;
    end

    // Synchronous write
    always @(posedge clk) begin
        if (MemWrite)
            Memory[Address[9:2]] <= WriteData;
    end

    // Asynchronous read
    assign ReadData = Memory[Address[9:2]];

endmodule