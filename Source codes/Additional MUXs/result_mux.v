module result_mux (
    input      [31:0] alu_result,
    input      [31:0] read_data,
    input      [31:0] pc_plus4,
    input      [1:0]  result_src,
    output reg [31:0] result
);

    always @(*) begin
        case (result_src)
            2'b00:   result = alu_result;   // R-type, I-type
            2'b01:   result = read_data;    // LW
            2'b10:   result = pc_plus4;     // JAL
            default: result = 32'b0;
        endcase
    end

endmodule