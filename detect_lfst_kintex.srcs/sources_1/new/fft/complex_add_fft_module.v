//19 тактов
module complex_add_fft_module (input CLK, input EN, input [31:0] RE_1, IM_1, RE_2, IM_2, output [31:0] RE, IM);

	//ram
	reg we=0;
	reg [4-1:0] wr=0, rd=0;
	reg [64-1:0] in;
	ram_fft_module ram(CLK, we, wr, in, rd, {RE, IM});
	defparam ram.DATA_WIDTH=64, ram.ADDR_WIDTH=4;

	//add_6
	wire [31:0] out_re, out_im;
	add_fp_fft_module add_re(CLK, 1'b1, RE_1, 1'b1, RE_2, , out_re);
	add_fp_fft_module add_im(CLK, 1'b1, IM_1, 1'b1, IM_2, , out_im);
	
	reg [17:0] en=0;
	always @(posedge CLK) begin
		en<={en[16:0],EN};
		we<=(en[5]?1:0);
		wr<=(we==1?wr+1:wr);
		in<=(en[5]?{out_re,out_im}:in);
		rd<=(en[17]?rd+1:rd);
	end

endmodule
