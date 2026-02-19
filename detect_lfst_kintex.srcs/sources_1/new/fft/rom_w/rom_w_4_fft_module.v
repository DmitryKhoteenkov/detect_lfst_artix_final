module rom_w_4_fft_module (input CLK, input [9-5-1:0] RD, output reg [64-1:0] OUT);
	reg [64-1:0] rom[16-1:0];
	initial begin
		rom[0]=64'h3f80000000000000;
		rom[1]=64'h3f7b14bebe47c5c2;
		rom[2]=64'h3f6c835ebec3ef15;
		rom[3]=64'h3f54db31bf0e39da;
		rom[4]=64'h3f3504f3bf3504f3;
		rom[5]=64'h3f0e39dabf54db31;
		rom[6]=64'h3ec3ef15bf6c835e;
		rom[7]=64'h3e47c5c2bf7b14be;
		rom[8]=64'h248d3000bf800000;
		rom[9]=64'hbe47c5c2bf7b14be;
		rom[10]=64'hbec3ef15bf6c835e;
		rom[11]=64'hbf0e39dabf54db31;
		rom[12]=64'hbf3504f3bf3504f3;
		rom[13]=64'hbf54db31bf0e39da;
		rom[14]=64'hbf6c835ebec3ef15;
		rom[15]=64'hbf7b14bebe47c5c2;
	end
	always @(posedge CLK) OUT<=rom[RD];
endmodule