//Скорость записи в буфер должна быть больше или равна скорости чтение из буфера.
//Максимальная WIDTH должна быть 128.
module ft245_buffer_8_module #(parameter DEPTH_IN=4, CRC_START=32'hCCCCCCCC, CRC_END=32'hAAAAAAAA, CRC_DEPTH=32, CRC_ON=1, LENGTH_BUFFER=12, 
	DEPTH_OUT_0=1, WIDTH_0=8, DEPTH_OUT_1=1, WIDTH_1=8, DEPTH_OUT_2=1, WIDTH_2=8, DEPTH_OUT_3=1, WIDTH_3=8, DEPTH_OUT_4=1, WIDTH_4=8, DEPTH_OUT_5=1, WIDTH_5=8, DEPTH_OUT_6=1, WIDTH_6=8, DEPTH_OUT_7=1, WIDTH_7=8)
	(input CLK, CLK_HALF, CLK_FT245, input RXF, output OE, RD, input TXE, output WR, inout [7:0] BUS, output reg [DEPTH_IN-1:0] WR_ADDR_RAM, input [DEPTH_IN-1:0] RD_ADDR_RAM, output [7:0] OUT_RAM,
		input [7:0] WE_RAM, input [WIDTH_0-1:0] IN_RAM_0, input [WIDTH_1-1:0] IN_RAM_1, input [WIDTH_2-1:0] IN_RAM_2, input [WIDTH_3-1:0] IN_RAM_3, input [WIDTH_4-1:0] IN_RAM_4,
		input [WIDTH_5-1:0] IN_RAM_5, input [WIDTH_6-1:0] IN_RAM_6, input [WIDTH_7-1:0] IN_RAM_7);

	integer i;
	
	wire clk_ft245, clk_ft245_double;
	pll_ft245_module pll(clk_ft245, clk_ft245_double, CLK_FT245);
	
	//crc
	reg [7:0] crc_address;
	wire [15:0] crc_out;
	CRC_16_CCITT_module CRC_16_CCITT(CLK, crc_address, crc_out);
	
	//WRITE
	wire [127:0] out_ram[7:0];
	wire [7:0] value[7:0][15:0];
	//ram_0
	assign value[0][0]=out_ram[0][7:0], value[0][1]=out_ram[0][15:8], value[0][2]=out_ram[0][23:16], value[0][3]=out_ram[0][31:24], value[0][4]=out_ram[0][39:32], value[0][5]=out_ram[0][47:40], value[0][6]=out_ram[0][55:48], 
		value[0][7]=out_ram[0][63:56], value[0][8]=out_ram[0][71:64], value[0][9]=out_ram[0][79:72], value[0][10]=out_ram[0][87:80], value[0][11]=out_ram[0][95:88], value[0][12]=out_ram[0][103:96], value[0][13]=out_ram[0][111:104], 
		value[0][14]=out_ram[0][119:112], value[0][15]=out_ram[0][127:120];
	reg [DEPTH_OUT_0-1:0] write_addr_ram_0=0, read_addr_ram_0=0;
	ram_module ram_0(CLK, WE_RAM[0], write_addr_ram_0, IN_RAM_0, read_addr_ram_0, out_ram[0]);
	defparam ram_0.DATA_WIDTH=WIDTH_0, ram_0.ADDR_WIDTH=DEPTH_OUT_0;
	//ram_1
	assign value[1][0]=out_ram[1][7:0], value[1][1]=out_ram[1][15:8], value[1][2]=out_ram[1][23:16], value[1][3]=out_ram[1][31:24], value[1][4]=out_ram[1][39:32], value[1][5]=out_ram[1][47:40], value[1][6]=out_ram[1][55:48], 
		value[1][7]=out_ram[1][63:56], value[1][8]=out_ram[1][71:64], value[1][9]=out_ram[1][79:72], value[1][10]=out_ram[1][87:80], value[1][11]=out_ram[1][95:88], value[1][12]=out_ram[1][103:96], value[1][13]=out_ram[1][111:104], 
		value[1][14]=out_ram[1][119:112], value[1][15]=out_ram[1][127:120];
	reg [DEPTH_OUT_1-1:0] write_addr_ram_1=0, read_addr_ram_1=0;
	ram_module ram_1(CLK, WE_RAM[1], write_addr_ram_1, IN_RAM_1, read_addr_ram_1, out_ram[1]);
	defparam ram_1.DATA_WIDTH=WIDTH_1, ram_1.ADDR_WIDTH=DEPTH_OUT_1;
	//ram_2
	assign value[2][0]=out_ram[2][7:0], value[2][1]=out_ram[2][15:8], value[2][2]=out_ram[2][23:16], value[2][3]=out_ram[2][31:24], value[2][4]=out_ram[2][39:32], value[2][5]=out_ram[2][47:40], value[2][6]=out_ram[2][55:48], 
		value[2][7]=out_ram[2][63:56], value[2][8]=out_ram[2][71:64], value[2][9]=out_ram[2][79:72], value[2][10]=out_ram[2][87:80], value[2][11]=out_ram[2][95:88], value[2][12]=out_ram[2][103:96], value[2][13]=out_ram[2][111:104], 
		value[2][14]=out_ram[2][119:112], value[2][15]=out_ram[2][127:120];
	reg [DEPTH_OUT_2-1:0] write_addr_ram_2=0, read_addr_ram_2=0;
	ram_module ram_2(CLK, WE_RAM[2], write_addr_ram_2, IN_RAM_2, read_addr_ram_2, out_ram[2]);
	defparam ram_2.DATA_WIDTH=WIDTH_2, ram_2.ADDR_WIDTH=DEPTH_OUT_2;
	//ram_3
	assign value[3][0]=out_ram[3][7:0], value[3][1]=out_ram[3][15:8], value[3][2]=out_ram[3][23:16], value[3][3]=out_ram[3][31:24], value[3][4]=out_ram[3][39:32], value[3][5]=out_ram[3][47:40], value[3][6]=out_ram[3][55:48], 
		value[3][7]=out_ram[3][63:56], value[3][8]=out_ram[3][71:64], value[3][9]=out_ram[3][79:72], value[3][10]=out_ram[3][87:80], value[3][11]=out_ram[3][95:88], value[3][12]=out_ram[3][103:96], value[3][13]=out_ram[3][111:104], 
		value[3][14]=out_ram[3][119:112], value[3][15]=out_ram[3][127:120];
	reg [DEPTH_OUT_3-1:0] write_addr_ram_3=0, read_addr_ram_3=0;
	ram_module ram_3(CLK, WE_RAM[3], write_addr_ram_3, IN_RAM_3, read_addr_ram_3, out_ram[3]);
	defparam ram_3.DATA_WIDTH=WIDTH_3, ram_3.ADDR_WIDTH=DEPTH_OUT_3;
	//ram_4
	assign value[4][0]=out_ram[4][7:0], value[4][1]=out_ram[4][15:8], value[4][2]=out_ram[4][23:16], value[4][3]=out_ram[4][31:24], value[4][4]=out_ram[4][39:32], value[4][5]=out_ram[4][47:40], value[4][6]=out_ram[4][55:48], 
		value[4][7]=out_ram[4][63:56], value[4][8]=out_ram[4][71:64], value[4][9]=out_ram[4][79:72], value[4][10]=out_ram[4][87:80], value[4][11]=out_ram[4][95:88], value[4][12]=out_ram[4][103:96], value[4][13]=out_ram[4][111:104], 
		value[4][14]=out_ram[4][119:112], value[4][15]=out_ram[4][127:120];
	reg [DEPTH_OUT_4-1:0] write_addr_ram_4=0, read_addr_ram_4=0;
	ram_module ram_4(CLK, WE_RAM[4], write_addr_ram_4, IN_RAM_4, read_addr_ram_4, out_ram[4]);
	defparam ram_4.DATA_WIDTH=WIDTH_4, ram_4.ADDR_WIDTH=DEPTH_OUT_4;
	//ram_5
	assign value[5][0]=out_ram[5][7:0], value[5][1]=out_ram[5][15:8], value[5][2]=out_ram[5][23:16], value[5][3]=out_ram[5][31:24], value[5][4]=out_ram[5][39:32], value[5][5]=out_ram[5][47:40], value[5][6]=out_ram[5][55:48], 
		value[5][7]=out_ram[5][63:56], value[5][8]=out_ram[5][71:64], value[5][9]=out_ram[5][79:72], value[5][10]=out_ram[5][87:80], value[5][11]=out_ram[5][95:88], value[5][12]=out_ram[5][103:96], value[5][13]=out_ram[5][111:104], 
		value[5][14]=out_ram[5][119:112], value[5][15]=out_ram[5][127:120];
	reg [DEPTH_OUT_5-1:0] write_addr_ram_5=0, read_addr_ram_5=0;
	ram_module ram_5(CLK, WE_RAM[5], write_addr_ram_5, IN_RAM_5, read_addr_ram_5, out_ram[5]);
	defparam ram_5.DATA_WIDTH=WIDTH_5, ram_5.ADDR_WIDTH=DEPTH_OUT_5;
	//ram_6
	assign value[6][0]=out_ram[6][7:0], value[6][1]=out_ram[6][15:8], value[6][2]=out_ram[6][23:16], value[6][3]=out_ram[6][31:24], value[6][4]=out_ram[6][39:32], value[6][5]=out_ram[6][47:40], value[6][6]=out_ram[6][55:48], 
		value[6][7]=out_ram[6][63:56], value[6][8]=out_ram[6][71:64], value[6][9]=out_ram[6][79:72], value[6][10]=out_ram[6][87:80], value[6][11]=out_ram[6][95:88], value[6][12]=out_ram[6][103:96], value[6][13]=out_ram[6][111:104], 
		value[6][14]=out_ram[6][119:112], value[6][15]=out_ram[6][127:120];
	reg [DEPTH_OUT_6-1:0] write_addr_ram_6=0, read_addr_ram_6=0;
	ram_module ram_6(CLK, WE_RAM[6], write_addr_ram_6, IN_RAM_6, read_addr_ram_6, out_ram[6]);
	defparam ram_6.DATA_WIDTH=WIDTH_6, ram_6.ADDR_WIDTH=DEPTH_OUT_6;
	//ram_7
	assign value[7][0]=out_ram[7][7:0], value[7][1]=out_ram[7][15:8], value[7][2]=out_ram[7][23:16], value[7][3]=out_ram[7][31:24], value[7][4]=out_ram[7][39:32], value[7][5]=out_ram[7][47:40], value[7][6]=out_ram[7][55:48], 
		value[7][7]=out_ram[7][63:56], value[7][8]=out_ram[7][71:64], value[7][9]=out_ram[7][79:72], value[7][10]=out_ram[7][87:80], value[7][11]=out_ram[7][95:88], value[7][12]=out_ram[7][103:96], value[7][13]=out_ram[7][111:104], 
		value[7][14]=out_ram[7][119:112], value[7][15]=out_ram[7][127:120];
	reg [DEPTH_OUT_7-1:0] write_addr_ram_7=0, read_addr_ram_7=0;
	ram_module ram_7(CLK, WE_RAM[7], write_addr_ram_7, IN_RAM_7, read_addr_ram_7, out_ram[7]);
	defparam ram_7.DATA_WIDTH=WIDTH_7, ram_7.ADDR_WIDTH=DEPTH_OUT_7;

	always @(posedge CLK) begin
		write_addr_ram_0<=(WE_RAM[0]==1?write_addr_ram_0+1:write_addr_ram_0);
		write_addr_ram_1<=(WE_RAM[1]==1?write_addr_ram_1+1:write_addr_ram_1);
		write_addr_ram_2<=(WE_RAM[2]==1?write_addr_ram_2+1:write_addr_ram_2);
		write_addr_ram_3<=(WE_RAM[3]==1?write_addr_ram_3+1:write_addr_ram_3);
		write_addr_ram_4<=(WE_RAM[4]==1?write_addr_ram_4+1:write_addr_ram_4);
		write_addr_ram_5<=(WE_RAM[5]==1?write_addr_ram_5+1:write_addr_ram_5);
		write_addr_ram_6<=(WE_RAM[6]==1?write_addr_ram_6+1:write_addr_ram_6);
		write_addr_ram_7<=(WE_RAM[7]==1?write_addr_ram_7+1:write_addr_ram_7);
	end
	
	//buffer
	reg we_buf=0;
	reg [LENGTH_BUFFER-1:0] write_buf=0, read_buf=0;
	reg [7:0] in_buf;
	wire [7:0] out_buf;
	ram_dual_clock_module ram(CLK_HALF, we_buf, write_buf, in_buf, clk_ft245_double, read_buf, out_buf);
	defparam ram.DATA_WIDTH=8, ram.ADDR_WIDTH=LENGTH_BUFFER;
	
	reg [LENGTH_BUFFER-1:0] step_buf=2**(LENGTH_BUFFER-1);
	reg [1:0] done=0, done_phy_fix=0;
	always @(posedge CLK_HALF) begin
		done_phy_fix<=done_phy;
		step_buf<=
			(step_buf==2**(LENGTH_BUFFER-1)&&((write_buf==0&&done[0]==done_phy_fix[0])||(write_buf==2**(LENGTH_BUFFER-1)&&done[1]==done_phy_fix[1]))?0:
			(step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1?step_buf+1:step_buf));
		done[0]<=(write_buf==2**(LENGTH_BUFFER-1)-1&&we_buf==1?~done[0]:done[0]);
		done[1]<=(write_buf==2**LENGTH_BUFFER-1&&we_buf==1?~done[1]:done[1]);
	end
	
	reg step_data=0;
	reg [3:0] step_width=0;
	reg [CRC_DEPTH-1:0] crc_equal=0;
	reg [15:0] crc;
	reg step_crc=0;
	reg [2:0] nram=0;
	reg [3:0] width=0;
	always @(posedge CLK_HALF) begin
		nram<=
			(step_data==0?
				(nram==0&&read_addr_ram_0==write_addr_ram_0?nram+1:
				(nram==1&&read_addr_ram_1==write_addr_ram_1?nram+1:
				(nram==2&&read_addr_ram_2==write_addr_ram_2?nram+1:
				(nram==3&&read_addr_ram_3==write_addr_ram_3?nram+1:
				(nram==4&&read_addr_ram_4==write_addr_ram_4?nram+1:
				(nram==5&&read_addr_ram_5==write_addr_ram_5?nram+1:
				(nram==6&&read_addr_ram_6==write_addr_ram_6?nram+1:
				(nram==7&&read_addr_ram_7==write_addr_ram_7?0:nram)))))))):nram);
		width<=
			(step_data==0?
				(nram==0&&read_addr_ram_0!=write_addr_ram_0?WIDTH_0/8-1:
				(nram==1&&read_addr_ram_1!=write_addr_ram_1?WIDTH_1/8-1:
				(nram==2&&read_addr_ram_2!=write_addr_ram_2?WIDTH_2/8-1:
				(nram==3&&read_addr_ram_3!=write_addr_ram_3?WIDTH_3/8-1:
				(nram==4&&read_addr_ram_4!=write_addr_ram_4?WIDTH_4/8-1:
				(nram==5&&read_addr_ram_5!=write_addr_ram_5?WIDTH_5/8-1:
				(nram==6&&read_addr_ram_6!=write_addr_ram_6?WIDTH_6/8-1:
				(nram==7&&read_addr_ram_7!=write_addr_ram_7?WIDTH_7/8-1:width)))))))):width);
		step_data<=
			(step_data==0?
				((nram==0&&read_addr_ram_0!=write_addr_ram_0)||
					(nram==1&&read_addr_ram_1!=write_addr_ram_1)||
					(nram==2&&read_addr_ram_2!=write_addr_ram_2)||
					(nram==3&&read_addr_ram_3!=write_addr_ram_3)||
					(nram==4&&read_addr_ram_4!=write_addr_ram_4)||
					(nram==5&&read_addr_ram_5!=write_addr_ram_5)||
					(nram==6&&read_addr_ram_6!=write_addr_ram_6)||
					(nram==7&&read_addr_ram_7!=write_addr_ram_7)?step_data+1:step_data):
			(step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1&&step_crc==0&&!(CRC_ON==1&&crc_equal==CRC_END)&&step_width==width?
				(((nram==0&&((2**DEPTH_OUT_0-1)&read_addr_ram_0+1)==write_addr_ram_0)||
					(nram==1&&((2**DEPTH_OUT_1-1)&read_addr_ram_1+1)==write_addr_ram_1)||
					(nram==2&&((2**DEPTH_OUT_2-1)&read_addr_ram_2+1)==write_addr_ram_2)||
					(nram==3&&((2**DEPTH_OUT_3-1)&read_addr_ram_3+1)==write_addr_ram_3)||
					(nram==4&&((2**DEPTH_OUT_4-1)&read_addr_ram_4+1)==write_addr_ram_4)||
					(nram==5&&((2**DEPTH_OUT_5-1)&read_addr_ram_5+1)==write_addr_ram_5)||
					(nram==6&&((2**DEPTH_OUT_6-1)&read_addr_ram_6+1)==write_addr_ram_6)||
					(nram==7&&((2**DEPTH_OUT_7-1)&read_addr_ram_7+1)==write_addr_ram_7))?0:step_data):step_data));
		step_width<=
			(step_data==0?
				((nram==0&&read_addr_ram_0!=write_addr_ram_0)||
					(nram==1&&read_addr_ram_1!=write_addr_ram_1)||
					(nram==2&&read_addr_ram_2!=write_addr_ram_2)||
					(nram==3&&read_addr_ram_3!=write_addr_ram_3)||
					(nram==4&&read_addr_ram_4!=write_addr_ram_4)||
					(nram==5&&read_addr_ram_5!=write_addr_ram_5)||
					(nram==6&&read_addr_ram_6!=write_addr_ram_6)||
					(nram==7&&read_addr_ram_7!=write_addr_ram_7)?0:step_width):
			(step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1&&step_crc==0&&!(CRC_ON==1&&crc_equal==CRC_END)?(step_width==width?0:step_width+1):step_width));
		read_addr_ram_0<=(nram==0&&step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1&&step_crc==0&&!(CRC_ON==1&&crc_equal==CRC_END)&&step_width==width?read_addr_ram_0+1:read_addr_ram_0);
		read_addr_ram_1<=(nram==1&&step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1&&step_crc==0&&!(CRC_ON==1&&crc_equal==CRC_END)&&step_width==width?read_addr_ram_1+1:read_addr_ram_1);
		read_addr_ram_2<=(nram==2&&step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1&&step_crc==0&&!(CRC_ON==1&&crc_equal==CRC_END)&&step_width==width?read_addr_ram_2+1:read_addr_ram_2);
		read_addr_ram_3<=(nram==3&&step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1&&step_crc==0&&!(CRC_ON==1&&crc_equal==CRC_END)&&step_width==width?read_addr_ram_3+1:read_addr_ram_3);
		read_addr_ram_4<=(nram==4&&step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1&&step_crc==0&&!(CRC_ON==1&&crc_equal==CRC_END)&&step_width==width?read_addr_ram_4+1:read_addr_ram_4);
		read_addr_ram_5<=(nram==5&&step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1&&step_crc==0&&!(CRC_ON==1&&crc_equal==CRC_END)&&step_width==width?read_addr_ram_5+1:read_addr_ram_5);
		read_addr_ram_6<=(nram==6&&step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1&&step_crc==0&&!(CRC_ON==1&&crc_equal==CRC_END)&&step_width==width?read_addr_ram_6+1:read_addr_ram_6);
		read_addr_ram_7<=(nram==7&&step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1&&step_crc==0&&!(CRC_ON==1&&crc_equal==CRC_END)&&step_width==width?read_addr_ram_7+1:read_addr_ram_7);
		we_buf<=(step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1?1:0);
		write_buf<=(we_buf==1?write_buf+1:write_buf);
		in_buf<=
			(step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1?
				(step_crc==0?
					(CRC_ON==1&&crc_equal==CRC_END?crc_out[7:0]:value[nram][step_width]):crc[15:8]):in_buf);
		crc_equal<=(CRC_ON==1?(step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1?(step_crc==0&&crc_equal!=CRC_END?{crc_equal,value[nram][step_width]}:0):crc_equal):0);
		step_crc<=
			(CRC_ON==1?
				(step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1?
					(step_crc==0?(crc_equal==CRC_END?1:0):0):step_crc):0);
		crc_address<=
			(CRC_ON==1?
				(step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1&&step_crc==0&&crc_equal!=CRC_END?
					value[nram][step_width]^(crc_equal==CRC_START?8'hFF:crc[7:0]^crc_out[15:8]):crc_address):0);
		crc<=
			(CRC_ON==1?
				(step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1&&step_crc==0?
					(crc_equal==CRC_START?16'hFF:
					(crc_equal==CRC_END?{crc[7:0]^crc_out[15:8],crc_out[7:0]}:crc_out)):crc):0);
	end
	
	reg [7:0] bus=0;
	reg wr=1;
	assign WR=wr;
	assign BUS=(RXF==1?bus:8'bz);
	reg [1:0] done_fix=0, done_phy=0;
	always @(posedge clk_ft245) begin
		done_fix<=done;
		read_buf<=
			(((read_buf==0&&done_phy[0]!=done_fix[0])||(read_buf==2**(LENGTH_BUFFER-1)&&done_phy[1]!=done_fix[1]))&&wr==1?read_buf+1:
			((read_buf==0||read_buf==2**(LENGTH_BUFFER-1))&&TXE==0&&wr==0?read_buf:
			(TXE==0&&wr==0?read_buf+1:read_buf)));
		wr<=
			((read_buf==0||read_buf==2**(LENGTH_BUFFER-1))&&TXE==0&&wr==0?1:
			(((read_buf==0&&done_phy[0]!=done_fix[0])||(read_buf==2**(LENGTH_BUFFER-1)&&done_phy[1]!=done_fix[1]))&&wr==1?0:wr));
		bus<=
			(((read_buf==0&&done_phy[0]!=done_fix[0])||(read_buf==2**(LENGTH_BUFFER-1)&&done_phy[1]!=done_fix[1]))&&wr==1?out_buf:
			((read_buf==0||read_buf==2**(LENGTH_BUFFER-1))&&TXE==0&&wr==0?bus:
			(TXE==0&&wr==0?out_buf:bus)));
		done_phy[0]<=(read_buf==2**(LENGTH_BUFFER-1)&&TXE==0&&wr==0?~done_phy[0]:done_phy[0]);
		done_phy[1]<=(read_buf==0&&TXE==0&&wr==0?~done_phy[1]:done_phy[1]);
	end
	
	//READ
	//ram
	reg we_ram=0;
	reg [DEPTH_IN-1:0] wr_addr_ram=0; 
	reg [7:0] in_ram=0;
	ram_dual_clock_module ram_in(clk_ft245, we_ram, wr_addr_ram, in_ram, CLK, RD_ADDR_RAM, OUT_RAM);
	defparam ram_in.DATA_WIDTH=8, ram_in.ADDR_WIDTH=DEPTH_IN;
	
	reg rd=1, oe=1;
	assign RD=rd, OE=oe;
	reg [DEPTH_IN-1:0] half_wr_addr_ram=0;
	reg rxf=1;
	reg done_rxf=0, done_rxf_ft245=0, done_rxf_ft245_old=0;
	always @(posedge clk_ft245) begin
		rxf<=RXF;
		oe<=(RXF==0&&rxf==0?0:1);
		rd<=(RXF==0&&oe==0?0:1);
		we_ram<=(RXF==0&&oe==0&&rd==0?1:0);
		wr_addr_ram<=(we_ram==1?wr_addr_ram+1:wr_addr_ram);
		in_ram<=(RXF==0&&oe==0&&rd==0?BUS:in_ram);
		done_rxf<=(we_ram==1&&(wr_addr_ram==2**DEPTH_IN/2-1||wr_addr_ram==2**DEPTH_IN-1)?~done_rxf:done_rxf);
		half_wr_addr_ram<=(we_ram==1&&(wr_addr_ram==2**DEPTH_IN/2-1||wr_addr_ram==2**DEPTH_IN-1)?wr_addr_ram+1:half_wr_addr_ram);
	end
	always @(posedge CLK) begin
		done_rxf_ft245<=done_rxf;
		WR_ADDR_RAM<=(done_rxf_ft245!=done_rxf_ft245_old?half_wr_addr_ram:WR_ADDR_RAM);
		done_rxf_ft245_old<=done_rxf_ft245;
	end
endmodule