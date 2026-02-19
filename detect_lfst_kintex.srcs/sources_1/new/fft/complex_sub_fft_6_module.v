//6 тактов
module complex_sub_fft_6_module (input CLK, input [31:0] re_red, im_red, re_ded, im_ded, output [31:0] re, im);

	//sub_6
	sub_fp_fft_module sub_re(CLK, 1'b1, re_red, 1'b1, re_ded, , re);
	sub_fp_fft_module sub_im(CLK, 1'b1, im_red, 1'b1, im_ded, , im);

endmodule
