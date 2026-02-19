module rom_w_6_fft_module (input CLK, input [9-7-1:0] RD, output reg [64-1:0] OUT);
	reg [64-1:0] rom[4-1:0];
	initial begin
		rom[0]=64'h3f80000000000000;
		rom[1]=64'h3f3504f3bf3504f3;
		rom[2]=64'h248d3000bf800000;
		rom[3]=64'hbf3504f3bf3504f3;
	end
	always @(posedge CLK) OUT<=rom[RD];
endmodule