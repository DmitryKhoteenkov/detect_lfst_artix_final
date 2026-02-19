//19 тактов
module complex_sub_fft_module (input CLK, input [31:0] re_red, im_red, re_ded, im_ded, re_w, im_w, output [31:0] re, im);

	//sub_6
	wire [31:0] re_out, im_out;
	sub_fp_fft_module sub_re(CLK, 1'b1, re_red, 1'b1, re_ded, , re_out);
	sub_fp_fft_module sub_im(CLK, 1'b1, im_red, 1'b1, im_ded, , im_out);
	//mult_5
	reg [31:0] dataa_mult[1:0], datab_mult[1:0];
	wire [31:0] out_mult[3:0];
	mult_fp_fft_module mult_0(CLK, 1'b1, dataa_mult[0], 1'b1, datab_mult[0], , out_mult[0]);
	mult_fp_fft_module mult_1(CLK, 1'b1, dataa_mult[0], 1'b1, datab_mult[1], , out_mult[1]);
	mult_fp_fft_module mult_2(CLK, 1'b1, dataa_mult[1], 1'b1, datab_mult[0], , out_mult[2]);
	mult_fp_fft_module mult_3(CLK, 1'b1, dataa_mult[1], 1'b1, datab_mult[1], , out_mult[3]);
	//sub_6
	reg [31:0] dataa_sub, datab_sub;
	sub_fp_fft_module sub(CLK, 1'b1, dataa_sub, 1'b1, datab_sub, , re);
	//add_6
	reg [31:0] dataa_add, datab_add;
	add_fp_fft_module add(CLK, 1'b1, dataa_add, 1'b1, datab_add, , im);
	
	always @(posedge CLK) begin
		dataa_mult[0]<=re_out;
		dataa_mult[1]<=im_out;
		datab_mult[0]<=re_w;
		datab_mult[1]<=im_w;
		dataa_sub<=out_mult[0];
		datab_sub<=out_mult[3];
		dataa_add<=out_mult[1];
		datab_add<=out_mult[2];
	end

endmodule
