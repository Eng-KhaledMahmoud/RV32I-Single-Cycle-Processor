module srcB_mux (
input [31:0] RD2, immext,
input alusrc,
output [31:0]srcB
);

assign srcB = alusrc ? immext : RD2;

endmodule 
