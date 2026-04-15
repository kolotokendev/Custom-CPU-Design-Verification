module clk_div #(
    parameter DIVISOR = 50_000_000
)(

    input clk,          
    input rst_n,           
    output reg out    
);

    localparam HALF_DIVISOR = DIVISOR / 2;

    reg [31:0] counter;    
	 
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            counter <= 0;
            out <= 0;
        end else begin
            if (counter == (HALF_DIVISOR - 1)) begin
                out <= ~out;  
                counter <= 0;        
            end else begin
                counter <= counter + 1;  
            end
        end
    end

endmodule