module rom_w_5_fft_module (input CLK, input [9-6-1:0] RD, output reg [64-1:0] OUT);
	reg [64-1:0] rom[8-1:0];
	initial begin
		rom[0]=64'h3f80000000000000;
		rom[1]=64'h3f6c835ebec3ef15;
		rom[2]=64'h3f3504f3bf3504f3;
		rom[3]=64'h3ec3ef15bf6c835e;
		rom[4]=64'h248d3000bf800000;
		rom[5]=64'hbec3ef15bf6c835e;
		rom[6]=64'hbf3504f3bf3504f3;
		rom[7]=64'hbf6c835ebec3ef15;
	end
	always @(posedge CLK) OUT<=rom[RD];
endmodule