module ram_fft_module #(parameter DATA_WIDTH=16, ADDR_WIDTH=8)
	(input clk, we, input [(ADDR_WIDTH-1):0] write_addr, input [(DATA_WIDTH-1):0] in, 
	input [(ADDR_WIDTH-1):0] read_addr,	output reg [(DATA_WIDTH-1):0] out);

	reg [DATA_WIDTH-1:0] ram[2**ADDR_WIDTH-1:0];
	always @(posedge clk) begin
		if(we) ram[write_addr]<=in;
		out<=ram[read_addr];
	end
endmodule
