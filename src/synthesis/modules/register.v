module register #(
    parameter DATA_WIDTH = 16
)(
    input clk,
    input rst_n,
    input cl,
    input ld,
    input [(DATA_WIDTH - 1):0] in,
    input inc,
    input dec,
    input sr,
    input ir,
    input sl,
    input il,
    output [(DATA_WIDTH - 1):0] out
);
    localparam HIGH = DATA_WIDTH - 1;

    reg [HIGH:0] out_reg, out_reg_next;
    assign out = out_reg;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            out_reg <= {DATA_WIDTH{1'b0}};
        end
        else begin
            out_reg <= out_reg_next;
        end
    end

    always @(*) begin
        out_reg_next = out_reg; 
        if (cl) begin
            out_reg_next = {DATA_WIDTH{1'b0}};
        end
        else if (ld) begin
            out_reg_next = in;
        end
        else if (inc) begin
            out_reg_next = out_reg + 1;
        end
        else if (dec) begin
            out_reg_next = out_reg - 1;
        end
        else if (sr) begin
            out_reg_next = {ir, out_reg[HIGH:1]};
        end
        else if (sl) begin
            out_reg_next = {out_reg[(HIGH - 1):0], il};
        end
    end
	 
endmodule