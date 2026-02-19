//не меньше 8 точек
//вход только действительные числа
module fft_module #(parameter EXT=9, WIDTH=32)
	(input CLK, input [4:0] EXT_SINK, input START_SINK, input [WIDTH-1:0] RE_SINK, output reg START_SOURCE, output reg [4:0] EXT_SOURCE, output [2*WIDTH-1:0] RE_SOURCE, IM_SOURCE);
	
	integer i,j;
	
	//ram
	reg we_data[EXT-2-1:0][1:0];
	reg [EXT-1-1:0] wr_data[EXT-2-1:0][1:0], rd_data[EXT-2-1:0][1:0], rd_data_delay[EXT-2-1:0][1:0];
	reg [2*WIDTH-1:0] in_data[EXT-2-1:0][1:0];
	wire [2*WIDTH-1:0] out_data[EXT-2-1:0][1:0];
	ram_fft_module ram_data_0_0(CLK, we_data[0][0], wr_data[0][0], in_data[0][0], rd_data_delay[0][0], out_data[0][0]);
	defparam ram_data_0_0.DATA_WIDTH=WIDTH, ram_data_0_0.ADDR_WIDTH=EXT-1;
	ram_fft_module ram_data_1_0(CLK, we_data[1][0], wr_data[1][0], in_data[1][0], rd_data_delay[1][0], out_data[1][0]);
	defparam ram_data_1_0.DATA_WIDTH=2*WIDTH, ram_data_1_0.ADDR_WIDTH=EXT-2;
	ram_fft_module ram_data_1_1(CLK, we_data[1][1], wr_data[1][1], in_data[1][1], rd_data_delay[1][1], out_data[1][1]);
	defparam ram_data_1_1.DATA_WIDTH=2*WIDTH, ram_data_1_1.ADDR_WIDTH=EXT-2;
	ram_fft_module ram_data_2_0(CLK, we_data[2][0], wr_data[2][0], in_data[2][0], rd_data_delay[2][0], out_data[2][0]);
	defparam ram_data_2_0.DATA_WIDTH=2*WIDTH, ram_data_2_0.ADDR_WIDTH=EXT-3;
	ram_fft_module ram_data_2_1(CLK, we_data[2][1], wr_data[2][1], in_data[2][1], rd_data_delay[2][1], out_data[2][1]);
	defparam ram_data_2_1.DATA_WIDTH=2*WIDTH, ram_data_2_1.ADDR_WIDTH=EXT-3;
	ram_fft_module ram_data_3_0(CLK, we_data[3][0], wr_data[3][0], in_data[3][0], rd_data_delay[3][0], out_data[3][0]);
	defparam ram_data_3_0.DATA_WIDTH=2*WIDTH, ram_data_3_0.ADDR_WIDTH=EXT-4;
	ram_fft_module ram_data_3_1(CLK, we_data[3][1], wr_data[3][1], in_data[3][1], rd_data_delay[3][1], out_data[3][1]);
	defparam ram_data_3_1.DATA_WIDTH=2*WIDTH, ram_data_3_1.ADDR_WIDTH=EXT-4;
	ram_fft_module ram_data_4_0(CLK, we_data[4][0], wr_data[4][0], in_data[4][0], rd_data_delay[4][0], out_data[4][0]);
	defparam ram_data_4_0.DATA_WIDTH=2*WIDTH, ram_data_4_0.ADDR_WIDTH=EXT-5;
	ram_fft_module ram_data_4_1(CLK, we_data[4][1], wr_data[4][1], in_data[4][1], rd_data_delay[4][1], out_data[4][1]);
	defparam ram_data_4_1.DATA_WIDTH=2*WIDTH, ram_data_4_1.ADDR_WIDTH=EXT-5;
	ram_fft_module ram_data_5_0(CLK, we_data[5][0], wr_data[5][0], in_data[5][0], rd_data_delay[5][0], out_data[5][0]);
	defparam ram_data_5_0.DATA_WIDTH=2*WIDTH, ram_data_5_0.ADDR_WIDTH=EXT-6;
	ram_fft_module ram_data_5_1(CLK, we_data[5][1], wr_data[5][1], in_data[5][1], rd_data_delay[5][1], out_data[5][1]);
	defparam ram_data_5_1.DATA_WIDTH=2*WIDTH, ram_data_5_1.ADDR_WIDTH=EXT-6;
	ram_fft_module ram_data_6_0(CLK, we_data[6][0], wr_data[6][0], in_data[6][0], rd_data_delay[6][0], out_data[6][0]);
	defparam ram_data_6_0.DATA_WIDTH=2*WIDTH, ram_data_6_0.ADDR_WIDTH=EXT-7;
	ram_fft_module ram_data_6_1(CLK, we_data[6][1], wr_data[6][1], in_data[6][1], rd_data_delay[6][1], out_data[6][1]);
	defparam ram_data_6_1.DATA_WIDTH=2*WIDTH, ram_data_6_1.ADDR_WIDTH=EXT-7;
	reg [2*WIDTH-1:0] out_data_EXTs2[1:0][1:0], out_data_EXTs1[1:0];
	//rom_w
	reg [EXT-1-1:0] rd_w[EXT-2-1:0], rd_w_delay[EXT-2-1:0];
	wire [2*WIDTH-1:0] out_w[EXT-2-1:0];
	rom_w_0_fft_module rom_w_0(CLK, rd_w_delay[0], out_w[0]);
	rom_w_1_fft_module rom_w_1(CLK, rd_w_delay[1], out_w[1]);
	rom_w_2_fft_module rom_w_2(CLK, rd_w_delay[2], out_w[2]);
	rom_w_3_fft_module rom_w_3(CLK, rd_w_delay[3], out_w[3]);
	rom_w_4_fft_module rom_w_4(CLK, rd_w_delay[4], out_w[4]);
	rom_w_5_fft_module rom_w_5(CLK, rd_w_delay[5], out_w[5]);
	rom_w_6_fft_module rom_w_6(CLK, rd_w_delay[6], out_w[6]);
	//complex_add_fft_19
	reg en_add[EXT-1-1:0];
	reg [WIDTH-1:0] re_1_add[EXT-1:0], im_1_add[EXT-1:0], re_2_add[EXT-1:0], im_2_add[EXT-1:0];
	wire [WIDTH-1:0] re_add[EXT-1-1:0], im_add[EXT-1-1:0];
	complex_add_fft_module complex_add_0(CLK, en_add[0], re_1_add[0], im_1_add[0], re_2_add[0], im_2_add[0], re_add[0], im_add[0]);
	complex_add_fft_module complex_add_1(CLK, en_add[1], re_1_add[1], im_1_add[1], re_2_add[1], im_2_add[1], re_add[1], im_add[1]);
	complex_add_fft_module complex_add_2(CLK, en_add[2], re_1_add[2], im_1_add[2], re_2_add[2], im_2_add[2], re_add[2], im_add[2]);
	complex_add_fft_module complex_add_3(CLK, en_add[3], re_1_add[3], im_1_add[3], re_2_add[3], im_2_add[3], re_add[3], im_add[3]);
	complex_add_fft_module complex_add_4(CLK, en_add[4], re_1_add[4], im_1_add[4], re_2_add[4], im_2_add[4], re_add[4], im_add[4]);
	complex_add_fft_module complex_add_5(CLK, en_add[5], re_1_add[5], im_1_add[5], re_2_add[5], im_2_add[5], re_add[5], im_add[5]);
	complex_add_fft_module complex_add_6(CLK, en_add[6], re_1_add[6], im_1_add[6], re_2_add[6], im_2_add[6], re_add[6], im_add[6]);
	complex_add_fft_module complex_add_7(CLK, en_add[7], re_1_add[7], im_1_add[7], re_2_add[7], im_2_add[7], re_add[7], im_add[7]);
	//complex_add_fft_6
	complex_add_fft_6_module complex_add_8(CLK, re_1_add[8], im_1_add[8], re_2_add[8], im_2_add[8], RE_SOURCE[WIDTH-1:0], IM_SOURCE[WIDTH-1:0]);
	//complex_sub_fft_19
	reg [WIDTH-1:0] re_1_sub[EXT-1:0], im_1_sub[EXT-1:0], re_2_sub[EXT-1:0], im_2_sub[EXT-1:0], re_w_sub[EXT-1-1:0], im_w_sub[EXT-1-1:0];
	wire [WIDTH-1:0] re_sub[EXT-1-1:0], im_sub[EXT-1-1:0];
	complex_sub_fft_module complex_sub_0(CLK, re_1_sub[0], im_1_sub[0], re_2_sub[0], im_2_sub[0], re_w_sub[0], im_w_sub[0], re_sub[0], im_sub[0]);
	complex_sub_fft_module complex_sub_1(CLK, re_1_sub[1], im_1_sub[1], re_2_sub[1], im_2_sub[1], re_w_sub[1], im_w_sub[1], re_sub[1], im_sub[1]);
	complex_sub_fft_module complex_sub_2(CLK, re_1_sub[2], im_1_sub[2], re_2_sub[2], im_2_sub[2], re_w_sub[2], im_w_sub[2], re_sub[2], im_sub[2]);
	complex_sub_fft_module complex_sub_3(CLK, re_1_sub[3], im_1_sub[3], re_2_sub[3], im_2_sub[3], re_w_sub[3], im_w_sub[3], re_sub[3], im_sub[3]);
	complex_sub_fft_module complex_sub_4(CLK, re_1_sub[4], im_1_sub[4], re_2_sub[4], im_2_sub[4], re_w_sub[4], im_w_sub[4], re_sub[4], im_sub[4]);
	complex_sub_fft_module complex_sub_5(CLK, re_1_sub[5], im_1_sub[5], re_2_sub[5], im_2_sub[5], re_w_sub[5], im_w_sub[5], re_sub[5], im_sub[5]);
	complex_sub_fft_module complex_sub_6(CLK, re_1_sub[6], im_1_sub[6], re_2_sub[6], im_2_sub[6], re_w_sub[6], im_w_sub[6], re_sub[6], im_sub[6]);
	complex_sub_fft_module complex_sub_7(CLK, re_1_sub[7], im_1_sub[7], re_2_sub[7], im_2_sub[7], re_w_sub[7], im_w_sub[7], re_sub[7], im_sub[7]);
	//complex_sub_fft_6
	complex_sub_fft_6_module complex_sub_8(CLK, re_1_sub[8], im_1_sub[8], re_2_sub[8], im_2_sub[8], RE_SOURCE[2*WIDTH-1:WIDTH], IM_SOURCE[2*WIDTH-1:WIDTH]);

	reg [EXT:0] step_sink[EXT-1:0], step_w[EXT-1-1:0];
	reg [19:0] start[EXT-1:0];
	reg [4:0] ext_sink=EXT, ext_sink_s=0;
	reg [31:0] cnt_load=0;
	reg [31:0] cnt_sink=2**EXT, cnt_sink_d2=2**(EXT-1), cnt_sink_s=1;
	always @(posedge CLK) begin
		ext_sink<=(cnt_load==0?(EXT_SINK>=3&&EXT_SINK<=EXT?EXT_SINK:ext_sink):ext_sink);
		cnt_sink<=(cnt_load==0?(EXT_SINK>=3&&EXT_SINK<=EXT?(1<<EXT_SINK):cnt_sink):cnt_sink);
		cnt_sink_d2<=(cnt_load==0?(EXT_SINK>=3&&EXT_SINK<=EXT?(1<<(EXT_SINK-1)):cnt_sink_d2):cnt_sink_d2);
		ext_sink_s<=(cnt_load==0?(EXT_SINK>=3&&EXT_SINK<=EXT?EXT-EXT_SINK:ext_sink_s):ext_sink_s);
		cnt_sink_s<=(cnt_load==0?(EXT_SINK>=3&&EXT_SINK<=EXT?(1<<(EXT-EXT_SINK)):cnt_sink_s):cnt_sink_s);
		cnt_load<=
			(step_sink[0]==0&&ext_sink==EXT_SINK&&START_SINK?(step_sink[EXT-1]==cnt_sink-1?cnt_load:cnt_load+1):
			(step_sink[EXT-1]==cnt_sink-1?cnt_load-1:cnt_load));
			
		for(i=0;i<EXT-1;i=i+1) begin
			step_w[i]<=
				(step_w[i]==0&&step_sink[i]==6?1:
				(step_w[i]==0?step_w[i]:
				(step_w[i]==cnt_sink-1?0:step_w[i]+1)));
		end
		for(i=0;i<EXT-2;i=i+1) begin
			rd_w_delay[i]<=rd_w[i];
			for(j=0;j<2;j=j+1) rd_data_delay[i][j]<=rd_data[i][j];
		end
		
		//0 шаг
		step_sink[0]<=
			(step_sink[0]==0&&ext_sink==EXT_SINK&&START_SINK?1:
			(step_sink[0]==0?step_sink[0]:
			(step_sink[0]==cnt_sink-1?0:step_sink[0]+1)));
		we_data[0][0]<=
			(step_sink[0]==0&&ext_sink==EXT_SINK&&START_SINK?1:
			(step_sink[0]>0&&step_sink[0]<cnt_sink_d2?1:0));
		wr_data[0][0]<=
			(step_sink[0]==0&&ext_sink==EXT_SINK&&START_SINK?0:
			(step_sink[0]>0&&step_sink[0]<cnt_sink_d2?wr_data[0][0]+1:wr_data[0][0]));
		in_data[0][0]<=
			(step_sink[0]==0&&ext_sink==EXT_SINK&&START_SINK?RE_SINK:
			(step_sink[0]>0&&step_sink[0]<cnt_sink_d2?RE_SINK:in_data[0][0]));
		rd_data[0][0]<=
			(step_sink[0]==cnt_sink_d2-3?0:
			(step_sink[0]>cnt_sink_d2-3&&step_sink[0]<cnt_sink-3?rd_data[0][0]+1:rd_data[0][0]));
		rd_w[0]<=
			(step_w[0]==cnt_sink_d2-3?0:
			(step_w[0]>cnt_sink_d2-3&&step_w[0]<cnt_sink-3?rd_w[0]+cnt_sink_s:rd_w[0]));
		en_add[0]<=(step_sink[0]>=cnt_sink_d2&&step_sink[0]<cnt_sink?1:0);
		re_1_add[0]<=(step_sink[0]>=cnt_sink_d2&&step_sink[0]<cnt_sink?out_data[0][0]:re_1_add[0]);
		im_1_add[0]<=(step_sink[0]>=cnt_sink_d2&&step_sink[0]<cnt_sink?0:im_1_add[0]);
		re_2_add[0]<=(step_sink[0]>=cnt_sink_d2&&step_sink[0]<cnt_sink?RE_SINK:re_2_add[0]);
		im_2_add[0]<=(step_sink[0]>=cnt_sink_d2&&step_sink[0]<cnt_sink?0:im_2_add[0]);
		re_1_sub[0]<=(step_sink[0]>=cnt_sink_d2&&step_sink[0]<cnt_sink?out_data[0][0]:re_1_sub[0]);
		im_1_sub[0]<=(step_sink[0]>=cnt_sink_d2&&step_sink[0]<cnt_sink?0:im_1_sub[0]);
		re_2_sub[0]<=(step_sink[0]>=cnt_sink_d2&&step_sink[0]<cnt_sink?RE_SINK:re_2_sub[0]);
		im_2_sub[0]<=(step_sink[0]>=cnt_sink_d2&&step_sink[0]<cnt_sink?0:im_2_sub[0]);
		re_w_sub[0]<=(step_w[0]>=cnt_sink_d2&&step_w[0]<cnt_sink?out_w[0][2*WIDTH-1:WIDTH]:re_w_sub[0]);
		im_w_sub[0]<=(step_w[0]>=cnt_sink_d2&&step_w[0]<cnt_sink?out_w[0][WIDTH-1:0]:im_w_sub[0]);
		start[0]<={start[0][18:0],(step_sink[0]==cnt_sink_d2?1'b1:1'b0)};
		
		//i шаг
		for(i=1;i<EXT-2;i=i+1) begin
			step_sink[i]<=
				(step_sink[i]==0?
					(i==ext_sink_s+1&&start[0][19]?1:
					(i>ext_sink_s+1&&start[i-1][19]?1:step_sink[i])):
				(step_sink[i]==cnt_sink-1?0:step_sink[i]+1));
			we_data[i][0]<=
				(step_sink[i]==0?
					(i==ext_sink_s+1&&start[0][19]?1:
					(i>ext_sink_s+1&&start[i-1][19]?1:0)):
				(step_sink[i]>0&&step_sink[i]<cnt_sink_d2?1:0));
			wr_data[i][0]<=
				(step_sink[i]==0?
					(i==ext_sink_s+1&&start[0][19]?0:
					(i>ext_sink_s+1&&start[i-1][19]?0:wr_data[i][0])):
				(step_sink[i]>0&&step_sink[i]<cnt_sink_d2?wr_data[i][0]+1:wr_data[i][0]));
			in_data[i][0]<=
				(step_sink[i]==0?
					(i==ext_sink_s+1&&start[0][19]?{re_add[0],im_add[0]}:
					(i>ext_sink_s+1&&start[i-1][19]?{re_add[i-1],im_add[i-1]}:in_data[i][0])):
				(step_sink[i]>0&&step_sink[i]<cnt_sink_d2?
					((step_sink[i]&(2**(EXT-i)-1))>=0&&(step_sink[i]&(2**(EXT-i)-1))<2**(EXT-i-1)?(i==ext_sink_s+1?{re_add[0],im_add[0]}:{re_add[i-1],im_add[i-1]}):
					((step_sink[i]&(2**(EXT-i)-1))>=2**(EXT-i-1)&&(step_sink[i]&(2**(EXT-i)-1))<2**(EXT-i)?(i==ext_sink_s+1?{re_sub[0],im_sub[0]}:{re_sub[i-1],im_sub[i-1]}):in_data[i][0])):in_data[i][0]));
			we_data[i][1]<=
				(step_sink[i]==0?
					(i==ext_sink_s+1&&start[0][19]?1:
					(i>ext_sink_s+1&&start[i-1][19]?1:0)):
				(step_sink[i]>0&&step_sink[i]<cnt_sink_d2?
					((step_sink[i]&(2**(EXT-i)-1))>=0&&(step_sink[i]&(2**(EXT-i)-1))<2**(EXT-i-1)?1:0):0));
			wr_data[i][1]<=
				(step_sink[i]==0?
					(i==ext_sink_s+1&&start[0][19]?0:
					(i>ext_sink_s+1&&start[i-1][19]?0:wr_data[i][1])):
				(step_sink[i]>0&&step_sink[i]<cnt_sink_d2?
					((step_sink[i]&(2**(EXT-i)-1))>=0&&(step_sink[i]&(2**(EXT-i)-1))<2**(EXT-i-1)?wr_data[i][1]+1:wr_data[i][1]):wr_data[i][1]));
			in_data[i][1]<=
				(step_sink[i]==0?
					(i==ext_sink_s+1&&start[0][19]?{re_sub[0],im_sub[0]}:
					(i>ext_sink_s+1&&start[i-1][19]?{re_sub[i-1],im_sub[i-1]}:in_data[i][0])):
				(step_sink[i]>0&&step_sink[i]<cnt_sink_d2?
					((step_sink[i]&(2**(EXT-i)-1))>=0&&(step_sink[i]&(2**(EXT-i)-1))<2**(EXT-i-1)?(i==ext_sink_s+1?{re_sub[0],im_sub[0]}:{re_sub[i-1],im_sub[i-1]}):in_data[i][1]):in_data[i][1]));
			rd_data[i][0]<=
				(step_sink[i]==2**(EXT-i-1)-3?0:
				(step_sink[i]>2**(EXT-i-1)-3&&step_sink[i]<cnt_sink_d2+2**(EXT-i-1)-3?rd_data[i][0]+1:rd_data[i][0]));
			rd_data[i][1]<=
				(step_sink[i]==2**(EXT-i-1)-3?0:
				(step_sink[i]>2**(EXT-i-1)-3&&step_sink[i]<cnt_sink_d2+2**(EXT-i-1)-3?rd_data[i][1]+1:rd_data[i][1]));
			rd_w[i]<=
				(step_w[i]==2**(EXT-i-1)-3?0:
				(step_w[i]>2**(EXT-i-1)-3&&step_w[i]<cnt_sink_d2+2**(EXT-i-1)-3?rd_w[i]+1:rd_w[i]));
			en_add[i]<=(step_sink[i]>=2**(EXT-i-1)&&step_sink[i]<cnt_sink_d2+2**(EXT-i-1)?1:0);
			re_1_add[i]<=
				(step_sink[i]>=2**(EXT-i-1)&&step_sink[i]<cnt_sink_d2+2**(EXT-i-1)?
					((step_sink[i]&(2**(EXT-i)-1))>=2**(EXT-i-1)&&(step_sink[i]&(2**(EXT-i)-1))<2**(EXT-i)?out_data[i][0][2*WIDTH-1:WIDTH]:
					((step_sink[i]&(2**(EXT-i)-1))>=0&&(step_sink[i]&(2**(EXT-i)-1))<2**(EXT-i-1)?out_data[i][1][2*WIDTH-1:WIDTH]:re_1_add[i])):re_1_add[i]);
			im_1_add[i]<=
				(step_sink[i]>=2**(EXT-i-1)&&step_sink[i]<cnt_sink_d2+2**(EXT-i-1)?
					((step_sink[i]&(2**(EXT-i)-1))>=2**(EXT-i-1)&&(step_sink[i]&(2**(EXT-i)-1))<2**(EXT-i)?out_data[i][0][WIDTH-1:0]:
					((step_sink[i]&(2**(EXT-i)-1))>=0&&(step_sink[i]&(2**(EXT-i)-1))<2**(EXT-i-1)?out_data[i][1][WIDTH-1:0]:im_1_add[i])):im_1_add[i]);
			re_2_add[i]<=
				(step_sink[i]>=2**(EXT-i-1)&&step_sink[i]<cnt_sink_d2+2**(EXT-i-1)?
					((step_sink[i]&(2**(EXT-i)-1))>=2**(EXT-i-1)&&(step_sink[i]&(2**(EXT-i)-1))<2**(EXT-i)?(i==ext_sink_s+1?re_add[0]:re_add[i-1]):
					((step_sink[i]&(2**(EXT-i)-1))>=0&&(step_sink[i]&(2**(EXT-i)-1))<2**(EXT-i-1)?out_data[i][0][2*WIDTH-1:WIDTH]:re_2_add[i])):re_2_add[i]);
			im_2_add[i]<=
				(step_sink[i]>=2**(EXT-i-1)&&step_sink[i]<cnt_sink_d2+2**(EXT-i-1)?
					((step_sink[i]&(2**(EXT-i)-1))>=2**(EXT-i-1)&&(step_sink[i]&(2**(EXT-i)-1))<2**(EXT-i)?(i==ext_sink_s+1?im_add[0]:im_add[i-1]):
					((step_sink[i]&(2**(EXT-i)-1))>=0&&(step_sink[i]&(2**(EXT-i)-1))<2**(EXT-i-1)?out_data[i][0][WIDTH-1:0]:im_2_add[i])):im_2_add[i]);
			re_1_sub[i]<=
				(step_sink[i]>=2**(EXT-i-1)&&step_sink[i]<cnt_sink_d2+2**(EXT-i-1)?
					((step_sink[i]&(2**(EXT-i)-1))>=2**(EXT-i-1)&&(step_sink[i]&(2**(EXT-i)-1))<2**(EXT-i)?out_data[i][0][2*WIDTH-1:WIDTH]:
					((step_sink[i]&(2**(EXT-i)-1))>=0&&(step_sink[i]&(2**(EXT-i)-1))<2**(EXT-i-1)?out_data[i][1][2*WIDTH-1:WIDTH]:re_1_sub[i])):re_1_sub[i]);
			im_1_sub[i]<=
				(step_sink[i]>=2**(EXT-i-1)&&step_sink[i]<cnt_sink_d2+2**(EXT-i-1)?
					((step_sink[i]&(2**(EXT-i)-1))>=2**(EXT-i-1)&&(step_sink[i]&(2**(EXT-i)-1))<2**(EXT-i)?out_data[i][0][WIDTH-1:0]:
					((step_sink[i]&(2**(EXT-i)-1))>=0&&(step_sink[i]&(2**(EXT-i)-1))<2**(EXT-i-1)?out_data[i][1][WIDTH-1:0]:im_1_sub[i])):im_1_sub[i]);
			re_2_sub[i]<=
				(step_sink[i]>=2**(EXT-i-1)&&step_sink[i]<cnt_sink_d2+2**(EXT-i-1)?
					((step_sink[i]&(2**(EXT-i)-1))>=2**(EXT-i-1)&&(step_sink[i]&(2**(EXT-i)-1))<2**(EXT-i)?(i==ext_sink_s+1?re_add[0]:re_add[i-1]):
					((step_sink[i]&(2**(EXT-i)-1))>=0&&(step_sink[i]&(2**(EXT-i)-1))<2**(EXT-i-1)?out_data[i][0][2*WIDTH-1:WIDTH]:re_2_sub[i])):re_2_sub[i]);
			im_2_sub[i]<=
				(step_sink[i]>=2**(EXT-i-1)&&step_sink[i]<cnt_sink_d2+2**(EXT-i-1)?
					((step_sink[i]&(2**(EXT-i)-1))>=2**(EXT-i-1)&&(step_sink[i]&(2**(EXT-i)-1))<2**(EXT-i)?(i==ext_sink_s+1?im_add[0]:im_add[i-1]):
					((step_sink[i]&(2**(EXT-i)-1))>=0&&(step_sink[i]&(2**(EXT-i)-1))<2**(EXT-i-1)?out_data[i][0][WIDTH-1:0]:im_2_sub[i])):im_2_sub[i]);
			re_w_sub[i]<=(step_w[i]>=2**(EXT-i-1)&&step_w[i]<cnt_sink_d2+2**(EXT-i-1)?out_w[i][2*WIDTH-1:WIDTH]:re_w_sub[i]);
			im_w_sub[i]<=(step_w[i]>=2**(EXT-i-1)&&step_w[i]<cnt_sink_d2+2**(EXT-i-1)?out_w[i][WIDTH-1:0]:im_w_sub[i]);
			start[i]<={start[i][18:0],(step_sink[i]==2**(EXT-i-1)?1'b1:1'b0)};
		end
		
		//предпоследний шаг
		step_sink[EXT-2]<=
			(step_sink[EXT-2]==0?
				(EXT-2==ext_sink_s+1&&start[0][19]?1:
				(EXT-2>ext_sink_s+1&&start[EXT-2-1][19]?1:step_sink[EXT-2])):
			(step_sink[EXT-2]==cnt_sink-1?0:step_sink[EXT-2]+1));
		out_data_EXTs2[0][0]<=
			(step_sink[EXT-2]==0?
				(EXT-2==ext_sink_s+1&&start[0][19]?{re_add[0],im_add[0]}:
				(EXT-2>ext_sink_s+1&&start[EXT-2-1][19]?{re_add[EXT-2-1],im_add[EXT-2-1]}:out_data_EXTs2[0][0])):
			(step_sink[EXT-2]>0&&step_sink[EXT-2]<cnt_sink_d2?
				(step_sink[EXT-2][1:0]==0?(EXT-2==ext_sink_s+1?{re_add[0],im_add[0]}:{re_add[EXT-2-1],im_add[EXT-2-1]}):
				(step_sink[EXT-2][1:0]==2?(EXT-2==ext_sink_s+1?{re_sub[0],im_sub[0]}:{re_sub[EXT-2-1],im_sub[EXT-2-1]}):out_data_EXTs2[0][0])):out_data_EXTs2[0][0]));
		out_data_EXTs2[0][1]<=
			(step_sink[EXT-2]>0&&step_sink[EXT-2]<cnt_sink_d2?
				(step_sink[EXT-2][1:0]==1?(EXT-2==ext_sink_s+1?{re_add[0],im_add[0]}:{re_add[EXT-2-1],im_add[EXT-2-1]}):
				(step_sink[EXT-2][1:0]==3?(EXT-2==ext_sink_s+1?{re_sub[0],im_sub[0]}:{re_sub[EXT-2-1],im_sub[EXT-2-1]}):out_data_EXTs2[0][1])):out_data_EXTs2[0][1]);
		out_data_EXTs2[1][0]<=
			(step_sink[EXT-2]==0?
				(EXT-2==ext_sink_s+1&&start[0][19]?{re_sub[0],im_sub[0]}:
				(EXT-2>ext_sink_s+1&&start[EXT-2-1][19]?{re_sub[EXT-2-1],im_sub[EXT-2-1]}:out_data_EXTs2[1][0])):
			(step_sink[EXT-2]>0&&step_sink[EXT-2]<cnt_sink_d2?(step_sink[EXT-2][1:0]==0?(EXT-2==ext_sink_s+1?{re_sub[0],im_sub[0]}:{re_sub[EXT-2-1],im_sub[EXT-2-1]}):out_data_EXTs2[1][0]):out_data_EXTs2[1][0]));
		out_data_EXTs2[1][1]<=
			(step_sink[EXT-2]>0&&step_sink[EXT-2]<cnt_sink_d2?(step_sink[EXT-2][1:0]==1?(EXT-2==ext_sink_s+1?{re_sub[0],im_sub[0]}:{re_sub[EXT-2-1],im_sub[EXT-2-1]}):out_data_EXTs2[1][1]):out_data_EXTs2[1][1]);
		en_add[EXT-2]<=(step_sink[EXT-2]>=2&&step_sink[EXT-2]<cnt_sink_d2+2?1:0);
		re_1_add[EXT-2]<=
			(step_sink[EXT-2]>=2&&step_sink[EXT-2]<cnt_sink_d2+2?
				(step_sink[EXT-2][1:0]==2?out_data_EXTs2[0][0][2*WIDTH-1:WIDTH]:
				(step_sink[EXT-2][1:0]==3?out_data_EXTs2[0][1][2*WIDTH-1:WIDTH]:
				(step_sink[EXT-2][1:0]==0?out_data_EXTs2[1][0][2*WIDTH-1:WIDTH]:
				(step_sink[EXT-2][1:0]==1?out_data_EXTs2[1][1][2*WIDTH-1:WIDTH]:re_1_add[EXT-2])))):re_1_add[EXT-2]);
		im_1_add[EXT-2]<=
			(step_sink[EXT-2]>=2&&step_sink[EXT-2]<cnt_sink_d2+2?
				(step_sink[EXT-2][1:0]==2?out_data_EXTs2[0][0][WIDTH-1:0]:
				(step_sink[EXT-2][1:0]==3?out_data_EXTs2[0][1][WIDTH-1:0]:
				(step_sink[EXT-2][1:0]==0?out_data_EXTs2[1][0][WIDTH-1:0]:
				(step_sink[EXT-2][1:0]==1?out_data_EXTs2[1][1][WIDTH-1:0]:im_1_add[EXT-2])))):im_1_add[EXT-2]);
		re_2_add[EXT-2]<=
			(step_sink[EXT-2]>=2&&step_sink[EXT-2]<cnt_sink_d2+2?
				(step_sink[EXT-2][1:0]==2?(EXT-2==ext_sink_s+1?re_add[0]:re_add[EXT-2-1]):
				(step_sink[EXT-2][1:0]==3?(EXT-2==ext_sink_s+1?re_add[0]:re_add[EXT-2-1]):
				(step_sink[EXT-2][1:0]==0?out_data_EXTs2[0][0][2*WIDTH-1:WIDTH]:
				(step_sink[EXT-2][1:0]==1?out_data_EXTs2[0][1][2*WIDTH-1:WIDTH]:re_2_add[EXT-2])))):re_2_add[EXT-2]);
		im_2_add[EXT-2]<=
			(step_sink[EXT-2]>=2&&step_sink[EXT-2]<cnt_sink_d2+2?
				(step_sink[EXT-2][1:0]==2?(EXT-2==ext_sink_s+1?im_add[0]:im_add[EXT-2-1]):
				(step_sink[EXT-2][1:0]==3?(EXT-2==ext_sink_s+1?im_add[0]:im_add[EXT-2-1]):
				(step_sink[EXT-2][1:0]==0?out_data_EXTs2[0][0][WIDTH-1:0]:
				(step_sink[EXT-2][1:0]==1?out_data_EXTs2[0][1][WIDTH-1:0]:im_2_add[EXT-2])))):im_2_add[EXT-2]);
		re_1_sub[EXT-2]<=
			(step_sink[EXT-2]>=2&&step_sink[EXT-2]<cnt_sink_d2+2?
				(step_sink[EXT-2][1:0]==2?out_data_EXTs2[0][0][2*WIDTH-1:WIDTH]:
				(step_sink[EXT-2][1:0]==3?out_data_EXTs2[0][1][2*WIDTH-1:WIDTH]:
				(step_sink[EXT-2][1:0]==0?out_data_EXTs2[1][0][2*WIDTH-1:WIDTH]:
				(step_sink[EXT-2][1:0]==1?out_data_EXTs2[1][1][2*WIDTH-1:WIDTH]:re_1_sub[EXT-2])))):re_1_sub[EXT-2]);
		im_1_sub[EXT-2]<=
			(step_sink[EXT-2]>=2&&step_sink[EXT-2]<cnt_sink_d2+2?
				(step_sink[EXT-2][1:0]==2?out_data_EXTs2[0][0][WIDTH-1:0]:
				(step_sink[EXT-2][1:0]==3?out_data_EXTs2[0][1][WIDTH-1:0]:
				(step_sink[EXT-2][1:0]==0?out_data_EXTs2[1][0][WIDTH-1:0]:
				(step_sink[EXT-2][1:0]==1?out_data_EXTs2[1][1][WIDTH-1:0]:im_1_sub[EXT-2])))):im_1_sub[EXT-2]);
		re_2_sub[EXT-2]<=
			(step_sink[EXT-2]>=2&&step_sink[EXT-2]<cnt_sink_d2+2?
				(step_sink[EXT-2][1:0]==2?(EXT-2==ext_sink_s+1?re_add[0]:re_add[EXT-2-1]):
				(step_sink[EXT-2][1:0]==3?(EXT-2==ext_sink_s+1?re_add[0]:re_add[EXT-2-1]):
				(step_sink[EXT-2][1:0]==0?out_data_EXTs2[0][0][2*WIDTH-1:WIDTH]:
				(step_sink[EXT-2][1:0]==1?out_data_EXTs2[0][1][2*WIDTH-1:WIDTH]:re_2_sub[EXT-2])))):re_2_sub[EXT-2]);
		im_2_sub[EXT-2]<=
			(step_sink[EXT-2]>=2&&step_sink[EXT-2]<cnt_sink_d2+2?
				(step_sink[EXT-2][1:0]==2?(EXT-2==ext_sink_s+1?im_add[0]:im_add[EXT-2-1]):
				(step_sink[EXT-2][1:0]==3?(EXT-2==ext_sink_s+1?im_add[0]:im_add[EXT-2-1]):
				(step_sink[EXT-2][1:0]==0?out_data_EXTs2[0][0][WIDTH-1:0]:
				(step_sink[EXT-2][1:0]==1?out_data_EXTs2[0][1][WIDTH-1:0]:im_2_sub[EXT-2])))):im_2_sub[EXT-2]);
		re_w_sub[EXT-2]<=
			(step_w[EXT-2]>=2&&step_w[EXT-2]<cnt_sink_d2+2?
				(step_w[EXT-2][0]==0?32'h3f800000:
				(step_w[EXT-2][0]==1?32'h248d3000:re_w_sub[EXT-2])):re_w_sub[EXT-2]);
		im_w_sub[EXT-2]<=
			(step_w[EXT-2]>=2&&step_w[EXT-2]<cnt_sink_d2+2?
				(step_w[EXT-2][0]==0?32'h00000000:
				(step_w[EXT-2][0]==1?32'hbf800000:im_w_sub[EXT-2])):im_w_sub[EXT-2]);
		start[EXT-2]<={start[EXT-2][18:0],(step_sink[EXT-2]==2?1'b1:1'b0)};
		
		//последний шаг
		step_sink[EXT-1]<=
			(step_sink[EXT-1]==0&&start[EXT-1-1][19]?1:
			(step_sink[EXT-1]==0?step_sink[EXT-1]:
			(step_sink[EXT-1]==cnt_sink-1?0:step_sink[EXT-1]+1)));
		out_data_EXTs1[0]<=
			(step_sink[EXT-1]==0&&start[EXT-1-1][19]?{re_add[EXT-1-1],im_add[EXT-1-1]}:
			(step_sink[EXT-1]>0&&step_sink[EXT-1]<cnt_sink_d2?
				(step_sink[EXT-1][0]==0?{re_add[EXT-1-1],im_add[EXT-1-1]}:
				(step_sink[EXT-1][0]==1?{re_sub[EXT-1-1],im_sub[EXT-1-1]}:out_data_EXTs1[0])):out_data_EXTs1[0]));
		out_data_EXTs1[1]<=
			(step_sink[EXT-1]==0&&start[EXT-1-1][19]?{re_sub[EXT-1-1],im_sub[EXT-1-1]}:
			(step_sink[EXT-1]>0&&step_sink[EXT-1]<cnt_sink_d2?(step_sink[EXT-1][0]==0?{re_sub[EXT-1-1],im_sub[EXT-1-1]}:out_data_EXTs1[1]):out_data_EXTs1[1]));
		re_1_add[EXT-1]<=
			(step_sink[EXT-1]>=1&&step_sink[EXT-1]<cnt_sink_d2+1?
				(step_sink[EXT-1][0]==1?out_data_EXTs1[0][2*WIDTH-1:WIDTH]:
				(step_sink[EXT-1][0]==0?out_data_EXTs1[1][2*WIDTH-1:WIDTH]:re_1_add[EXT-1])):re_1_add[EXT-1]);
		im_1_add[EXT-1]<=
			(step_sink[EXT-1]>=1&&step_sink[EXT-1]<cnt_sink_d2+1?
				(step_sink[EXT-1][0]==1?out_data_EXTs1[0][WIDTH-1:0]:
				(step_sink[EXT-1][0]==0?out_data_EXTs1[1][WIDTH-1:0]:im_1_add[EXT-1])):im_1_add[EXT-1]);
		re_2_add[EXT-1]<=
			(step_sink[EXT-1]>=1&&step_sink[EXT-1]<cnt_sink_d2+1?
				(step_sink[EXT-1][0]==1?re_add[EXT-1-1]:
				(step_sink[EXT-1][0]==0?out_data_EXTs1[0][2*WIDTH-1:WIDTH]:re_2_add[EXT-1])):re_2_add[EXT-1]);
		im_2_add[EXT-1]<=
			(step_sink[EXT-1]>=1&&step_sink[EXT-1]<cnt_sink_d2+1?
				(step_sink[EXT-1][0]==1?im_add[EXT-1-1]:
				(step_sink[EXT-1][0]==0?out_data_EXTs1[0][WIDTH-1:0]:im_2_add[EXT-1])):im_2_add[EXT-1]);
		re_1_sub[EXT-1]<=
			(step_sink[EXT-1]>=1&&step_sink[EXT-1]<cnt_sink_d2+1?
				(step_sink[EXT-1][0]==1?out_data_EXTs1[0][2*WIDTH-1:WIDTH]:
				(step_sink[EXT-1][0]==0?out_data_EXTs1[1][2*WIDTH-1:WIDTH]:re_1_sub[EXT-1])):re_1_sub[EXT-1]);
		im_1_sub[EXT-1]<=
			(step_sink[EXT-1]>=1&&step_sink[EXT-1]<cnt_sink_d2+1?
				(step_sink[EXT-1][0]==1?out_data_EXTs1[0][WIDTH-1:0]:
				(step_sink[EXT-1][0]==0?out_data_EXTs1[1][WIDTH-1:0]:im_1_sub[EXT-1])):im_1_sub[EXT-1]);
		re_2_sub[EXT-1]<=
			(step_sink[EXT-1]>=1&&step_sink[EXT-1]<cnt_sink_d2+1?
				(step_sink[EXT-1][0]==1?re_add[EXT-1-1]:
				(step_sink[EXT-1][0]==0?out_data_EXTs1[0][2*WIDTH-1:WIDTH]:re_2_sub[EXT-1])):re_2_sub[EXT-1]);
		im_2_sub[EXT-1]<=
			(step_sink[EXT-1]>=1&&step_sink[EXT-1]<cnt_sink_d2+1?
				(step_sink[EXT-1][0]==1?im_add[EXT-1-1]:
				(step_sink[EXT-1][0]==0?out_data_EXTs1[0][WIDTH-1:0]:im_2_sub[EXT-1])):im_2_sub[EXT-1]);
		start[EXT-1]<={start[EXT-1][18:0],(step_sink[EXT-1]==1?1'b1:1'b0)};
		START_SOURCE<=(start[EXT-1][5]?1:0);
		EXT_SOURCE<=(start[EXT-1][5]?ext_sink:EXT_SOURCE);
	end
	
endmodule

