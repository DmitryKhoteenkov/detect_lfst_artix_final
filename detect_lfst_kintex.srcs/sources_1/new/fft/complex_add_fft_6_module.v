//6 тактов
module complex_add_fft_6_module (input CLK, input [31:0] re_1, im_1, re_2, im_2, output [31:0] re, im);

	//add_6
	add_fp_fft_module add_re(CLK, 1'b1, re_1, 1'b1, re_2, , re);
	add_fp_fft_module add_im(CLK, 1'b1, im_1, 1'b1, im_2, , im);

endmodule
