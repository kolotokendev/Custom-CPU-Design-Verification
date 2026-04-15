module ssd (
    input [3:0] in,
    output [6:0] out
);

    reg [6:0] out_reg;
    assign out = out_reg;

	always @(*)
		case (in)
			4'b0000: out_reg = ~7'h3F;
			4'b0001: out_reg = ~7'h06;
			4'b0010: out_reg = ~7'h5B;
			4'b0011: out_reg = ~7'h4F;
			4'b0100: out_reg = ~7'h66;
			4'b0101: out_reg = ~7'h6D;
			4'b0110: out_reg = ~7'h7D;
			4'b0111: out_reg = ~7'h07;
			4'b1000: out_reg = ~7'h7F;
			4'b1001: out_reg = ~7'h6F;
			4'b1010: out_reg = ~7'h77;
			4'b1011: out_reg = ~7'h7C;
			4'b1100: out_reg = ~7'h39;
			4'b1101: out_reg = ~7'h5E;
			4'b1110: out_reg = ~7'h79;
			4'b1111: out_reg = ~7'h71;
		endcase

endmodule