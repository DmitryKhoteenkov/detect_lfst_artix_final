module rom_w_3_fft_module (input CLK, input [9-4-1:0] RD, output reg [64-1:0] OUT);
	reg [64-1:0] rom[32-1:0];
	initial begin
		rom[0]=64'h3f80000000000000;
		rom[1]=64'h3f7ec46dbdc8bd36;
		rom[2]=64'h3f7b14bebe47c5c2;
		rom[3]=64'h3f74fa0bbe94a031;
		rom[4]=64'h3f6c835ebec3ef15;
		rom[5]=64'h3f61c598bef15aea;
		rom[6]=64'h3f54db31bf0e39da;
		rom[7]=64'h3f45e403bf226799;
		rom[8]=64'h3f3504f3bf3504f3;
		rom[9]=64'h3f226799bf45e403;
		rom[10]=64'h3f0e39dabf54db31;
		rom[11]=64'h3ef15aeabf61c598;
		rom[12]=64'h3ec3ef15bf6c835e;
		rom[13]=64'h3e94a031bf74fa0b;
		rom[14]=64'h3e47c5c2bf7b14be;
		rom[15]=64'h3dc8bd36bf7ec46d;
		rom[16]=64'h248d3000bf800000;
		rom[17]=64'hbdc8bd36bf7ec46d;
		rom[18]=64'hbe47c5c2bf7b14be;
		rom[19]=64'hbe94a031bf74fa0b;
		rom[20]=64'hbec3ef15bf6c835e;
		rom[21]=64'hbef15aeabf61c598;
		rom[22]=64'hbf0e39dabf54db31;
		rom[23]=64'hbf226799bf45e403;
		rom[24]=64'hbf3504f3bf3504f3;
		rom[25]=64'hbf45e403bf226799;
		rom[26]=64'hbf54db31bf0e39da;
		rom[27]=64'hbf61c598bef15aea;
		rom[28]=64'hbf6c835ebec3ef15;
		rom[29]=64'hbf74fa0bbe94a031;
		rom[30]=64'hbf7b14bebe47c5c2;
		rom[31]=64'hbf7ec46dbdc8bd36;
	end
	always @(posedge CLK) OUT<=rom[RD];
endmodule