//Скорость записи в буфер должна быть больше или равна скорости чтение из буфера.
//Максимальная WIDTH должна быть 128.
module ethernet_100_module #(parameter CRC_START=32'hCCCCCCCC, CRC_END=32'hAAAAAAAA, CRC_DEPTH=32, CRC_ON=1, LENGTH_BUFFER=11, 
	DEPTH_OUT_0=1, WIDTH_0=8, DEPTH_OUT_1=1, WIDTH_1=8, DEPTH_OUT_2=1, WIDTH_2=8, DEPTH_OUT_3=1, WIDTH_3=8, DEPTH_OUT_4=1, WIDTH_4=8, DEPTH_OUT_5=1, WIDTH_5=8, DEPTH_OUT_6=1, WIDTH_6=8, DEPTH_OUT_7=1, WIDTH_7=8)
	(input CLK, CLK_ENET, CLK_ENET_QUATER, output reg TX_EN, output reg [1:0] TXD, output MDC, inout MDIO, input LOCKED, output RST_N,
		input [7:0] WE_RAM, input [WIDTH_0-1:0] IN_RAM_0, input [WIDTH_1-1:0] IN_RAM_1, input [WIDTH_2-1:0] IN_RAM_2, input [WIDTH_3-1:0] IN_RAM_3, input [WIDTH_4-1:0] IN_RAM_4,
		input [WIDTH_5-1:0] IN_RAM_5, input [WIDTH_6-1:0] IN_RAM_6, input [WIDTH_7-1:0] IN_RAM_7);

	genvar gv, gv1;
	integer i;
	
	// wire clk_ethernet, clk_quarter;
	// pll_ethernet_module pll_ethernet(clk_ethernet, clk_quarter, CLK_ENET);
	
	//clk_mdc
	reg [3:0] step_clk_mdc=9;
	reg clk_mdc=0;
	always @(posedge CLK_ENET) begin
		step_clk_mdc<=(step_clk_mdc==9?0:step_clk_mdc+1);
		clk_mdc<=(step_clk_mdc==9?1:(step_clk_mdc==4?0:clk_mdc));
	end
	
	//RST
	assign RST_N=(LOCKED?1'b1:0);
	reg [31:0] step_begin=0;
	always @(posedge clk_mdc) step_begin<=(LOCKED?(step_begin==5_000_000?step_begin:step_begin+1):0);
	
	//MDIO
	altddio_out_clk_ethernet_module altddio_mdc({1'b0, 1'b1}, MDC, clk_mdc, 0);
	
	reg [15:0] step_mdc_pause=25_000;
	reg [6:0] step_mdc=65;
	reg [31:0] shift_mdio=0;
	reg mdio_en=0;
	assign MDIO=(mdio_en?shift_mdio[31]:1'bz);
	always @(posedge clk_mdc) begin
		step_mdc_pause<=
			(LOCKED&&step_begin==4_999_999?0:
			(step_mdc_pause==25_000?step_mdc_pause:step_mdc_pause+1));
		step_mdc<=
			(step_mdc_pause==24_999?0:
			(step_mdc==65?step_mdc:step_mdc+1));
		shift_mdio<=
			(step_mdc==0?32'h50920101:
			(step_mdc==33?32'h50821200:{shift_mdio[30:0],1'b0}));
		mdio_en<=
			(step_mdc>=0&&step_mdc<32+0?1:
			(step_mdc>=33&&step_mdc<32+33?1:0));
	end
	
	//crc
	wire [7:0] crc_address;
	wire [15:0] crc_out;
	CRC_16_CCITT_module CRC_16_CCITT(CLK, crc_address, crc_out);
	
	//WRITE
	wire [127:0] out_ram[7:0];
	wire [7:0] value[7:0][15:0];
	generate
		for (gv=0; gv<8; gv=gv+1) begin :value_arr
			for (gv1=0; gv1<16; gv1=gv1+1) begin :value_vec
				assign value[gv][gv1]=out_ram[gv][gv1*8+7:gv1*8];
			end
		end
	endgenerate
	reg [DEPTH_OUT_0-1:0] write_addr_ram_0=0;
	wire [DEPTH_OUT_0-1:0] read_addr_ram_0;
	ram_module #(.DATA_WIDTH(WIDTH_0), .ADDR_WIDTH(DEPTH_OUT_0)) ram_0(CLK, WE_RAM[0], write_addr_ram_0, IN_RAM_0, read_addr_ram_0, out_ram[0]);
	reg [DEPTH_OUT_1-1:0] write_addr_ram_1=0;
	wire [DEPTH_OUT_1-1:0] read_addr_ram_1;
	ram_module #(.DATA_WIDTH(WIDTH_1), .ADDR_WIDTH(DEPTH_OUT_1)) ram_1(CLK, WE_RAM[1], write_addr_ram_1, IN_RAM_1, read_addr_ram_1, out_ram[1]);
	reg [DEPTH_OUT_2-1:0] write_addr_ram_2=0;
	wire [DEPTH_OUT_2-1:0] read_addr_ram_2;
	ram_module #(.DATA_WIDTH(WIDTH_2), .ADDR_WIDTH(DEPTH_OUT_2)) ram_2(CLK, WE_RAM[2], write_addr_ram_2, IN_RAM_2, read_addr_ram_2, out_ram[2]);
	reg [DEPTH_OUT_3-1:0] write_addr_ram_3=0;
	wire [DEPTH_OUT_3-1:0] read_addr_ram_3;
	ram_module #(.DATA_WIDTH(WIDTH_3), .ADDR_WIDTH(DEPTH_OUT_3)) ram_3(CLK, WE_RAM[3], write_addr_ram_3, IN_RAM_3, read_addr_ram_3, out_ram[3]);
	reg [DEPTH_OUT_4-1:0] write_addr_ram_4=0;
	wire [DEPTH_OUT_4-1:0] read_addr_ram_4;
	ram_module #(.DATA_WIDTH(WIDTH_4), .ADDR_WIDTH(DEPTH_OUT_4)) ram_4(CLK, WE_RAM[4], write_addr_ram_4, IN_RAM_4, read_addr_ram_4, out_ram[4]);
	reg [DEPTH_OUT_5-1:0] write_addr_ram_5=0;
	wire [DEPTH_OUT_5-1:0] read_addr_ram_5;
	ram_module #(.DATA_WIDTH(WIDTH_5), .ADDR_WIDTH(DEPTH_OUT_5)) ram_5(CLK, WE_RAM[5], write_addr_ram_5, IN_RAM_5, read_addr_ram_5, out_ram[5]);
	reg [DEPTH_OUT_6-1:0] write_addr_ram_6=0;
	wire [DEPTH_OUT_6-1:0] read_addr_ram_6;
	ram_module #(.DATA_WIDTH(WIDTH_6), .ADDR_WIDTH(DEPTH_OUT_6)) ram_6(CLK, WE_RAM[6], write_addr_ram_6, IN_RAM_6, read_addr_ram_6, out_ram[6]);
	reg [DEPTH_OUT_7-1:0] write_addr_ram_7=0;
	wire [DEPTH_OUT_7-1:0] read_addr_ram_7;
	ram_module #(.DATA_WIDTH(WIDTH_7), .ADDR_WIDTH(DEPTH_OUT_7)) ram_7(CLK, WE_RAM[7], write_addr_ram_7, IN_RAM_7, read_addr_ram_7, out_ram[7]);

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
	reg [LENGTH_BUFFER-1:0] write_buf=0;
	reg [LENGTH_BUFFER-1:0] read_buf;
	reg [7:0] in_buf;
	wire [7:0] out_buf;
	ram_dual_clock_module #(.DATA_WIDTH(8), .ADDR_WIDTH(LENGTH_BUFFER)) ram(CLK, we_buf, write_buf, in_buf, CLK_ENET_QUATER, read_buf, out_buf);
	
	reg [LENGTH_BUFFER-1:0] step_buf=2**(LENGTH_BUFFER-1);
	reg [1:0] done=0, done_phy_fix=0;
	always @(posedge CLK) begin
		done_phy_fix<=done_phy;
		step_buf<=
			(step_buf==2**(LENGTH_BUFFER-1)&&write_buf[LENGTH_BUFFER-1-1:0]==0&&(done[0]==done_phy_fix[0]||done[1]==done_phy_fix[1])?0:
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
	reg [DEPTH_OUT_0-1:0] read_addr_ram_0_rg=0;
	reg [DEPTH_OUT_1-1:0] read_addr_ram_1_rg=0;
	reg [DEPTH_OUT_2-1:0] read_addr_ram_2_rg=0;
	reg [DEPTH_OUT_3-1:0] read_addr_ram_3_rg=0;
	reg [DEPTH_OUT_4-1:0] read_addr_ram_4_rg=0;
	reg [DEPTH_OUT_5-1:0] read_addr_ram_5_rg=0;
	reg [DEPTH_OUT_6-1:0] read_addr_ram_6_rg=0;
	reg [DEPTH_OUT_7-1:0] read_addr_ram_7_rg=0;
	assign 
		read_addr_ram_0=(nram==0&&step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1&&step_crc==0&&!(CRC_ON==1&&crc_equal==CRC_END)&&step_width==width?read_addr_ram_0_rg+1:read_addr_ram_0_rg),
		read_addr_ram_1=(nram==1&&step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1&&step_crc==0&&!(CRC_ON==1&&crc_equal==CRC_END)&&step_width==width?read_addr_ram_1_rg+1:read_addr_ram_1_rg),
		read_addr_ram_2=(nram==2&&step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1&&step_crc==0&&!(CRC_ON==1&&crc_equal==CRC_END)&&step_width==width?read_addr_ram_2_rg+1:read_addr_ram_2_rg),
		read_addr_ram_3=(nram==3&&step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1&&step_crc==0&&!(CRC_ON==1&&crc_equal==CRC_END)&&step_width==width?read_addr_ram_3_rg+1:read_addr_ram_3_rg),
		read_addr_ram_4=(nram==4&&step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1&&step_crc==0&&!(CRC_ON==1&&crc_equal==CRC_END)&&step_width==width?read_addr_ram_4_rg+1:read_addr_ram_4_rg),
		read_addr_ram_5=(nram==5&&step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1&&step_crc==0&&!(CRC_ON==1&&crc_equal==CRC_END)&&step_width==width?read_addr_ram_5_rg+1:read_addr_ram_5_rg),
		read_addr_ram_6=(nram==6&&step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1&&step_crc==0&&!(CRC_ON==1&&crc_equal==CRC_END)&&step_width==width?read_addr_ram_6_rg+1:read_addr_ram_6_rg),
		read_addr_ram_7=(nram==7&&step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1&&step_crc==0&&!(CRC_ON==1&&crc_equal==CRC_END)&&step_width==width?read_addr_ram_7_rg+1:read_addr_ram_7_rg);
	reg [7:0] crc_address_rg=0;
	assign crc_address=(CRC_ON==1?(step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1&&step_crc==0&&crc_equal!=CRC_END?value[nram][step_width]^(crc_equal==CRC_START?8'hFF:crc[7:0]^crc_out[15:8]):crc_address_rg):0);
	always @(posedge CLK) begin
		read_addr_ram_0_rg<=read_addr_ram_0;
		read_addr_ram_1_rg<=read_addr_ram_1;
		read_addr_ram_2_rg<=read_addr_ram_2;
		read_addr_ram_3_rg<=read_addr_ram_3;
		read_addr_ram_4_rg<=read_addr_ram_4;
		read_addr_ram_5_rg<=read_addr_ram_5;
		read_addr_ram_6_rg<=read_addr_ram_6;
		read_addr_ram_7_rg<=read_addr_ram_7;
		crc_address_rg<=crc_address;
		nram<=
			(step_data==0?
				(nram==0&&read_addr_ram_0_rg==write_addr_ram_0?nram+1:
				(nram==1&&read_addr_ram_1_rg==write_addr_ram_1?nram+1:
				(nram==2&&read_addr_ram_2_rg==write_addr_ram_2?nram+1:
				(nram==3&&read_addr_ram_3_rg==write_addr_ram_3?nram+1:
				(nram==4&&read_addr_ram_4_rg==write_addr_ram_4?nram+1:
				(nram==5&&read_addr_ram_5_rg==write_addr_ram_5?nram+1:
				(nram==6&&read_addr_ram_6_rg==write_addr_ram_6?nram+1:
				(nram==7&&read_addr_ram_7_rg==write_addr_ram_7?0:nram)))))))):nram);
		width<=
			(step_data==0?
				(nram==0&&read_addr_ram_0_rg!=write_addr_ram_0?WIDTH_0/8-1:
				(nram==1&&read_addr_ram_1_rg!=write_addr_ram_1?WIDTH_1/8-1:
				(nram==2&&read_addr_ram_2_rg!=write_addr_ram_2?WIDTH_2/8-1:
				(nram==3&&read_addr_ram_3_rg!=write_addr_ram_3?WIDTH_3/8-1:
				(nram==4&&read_addr_ram_4_rg!=write_addr_ram_4?WIDTH_4/8-1:
				(nram==5&&read_addr_ram_5_rg!=write_addr_ram_5?WIDTH_5/8-1:
				(nram==6&&read_addr_ram_6_rg!=write_addr_ram_6?WIDTH_6/8-1:
				(nram==7&&read_addr_ram_7_rg!=write_addr_ram_7?WIDTH_7/8-1:width)))))))):width);
		step_data<=
			(step_data==0?
				((nram==0&&read_addr_ram_0_rg!=write_addr_ram_0)||
					(nram==1&&read_addr_ram_1_rg!=write_addr_ram_1)||
					(nram==2&&read_addr_ram_2_rg!=write_addr_ram_2)||
					(nram==3&&read_addr_ram_3_rg!=write_addr_ram_3)||
					(nram==4&&read_addr_ram_4_rg!=write_addr_ram_4)||
					(nram==5&&read_addr_ram_5_rg!=write_addr_ram_5)||
					(nram==6&&read_addr_ram_6_rg!=write_addr_ram_6)||
					(nram==7&&read_addr_ram_7_rg!=write_addr_ram_7)?step_data+1:step_data):
			(step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1&&step_crc==0&&!(CRC_ON==1&&crc_equal==CRC_END)&&step_width==width?
				(((nram==0&&((2**DEPTH_OUT_0-1)&read_addr_ram_0_rg+1)==write_addr_ram_0)||
					(nram==1&&((2**DEPTH_OUT_1-1)&read_addr_ram_1_rg+1)==write_addr_ram_1)||
					(nram==2&&((2**DEPTH_OUT_2-1)&read_addr_ram_2_rg+1)==write_addr_ram_2)||
					(nram==3&&((2**DEPTH_OUT_3-1)&read_addr_ram_3_rg+1)==write_addr_ram_3)||
					(nram==4&&((2**DEPTH_OUT_4-1)&read_addr_ram_4_rg+1)==write_addr_ram_4)||
					(nram==5&&((2**DEPTH_OUT_5-1)&read_addr_ram_5_rg+1)==write_addr_ram_5)||
					(nram==6&&((2**DEPTH_OUT_6-1)&read_addr_ram_6_rg+1)==write_addr_ram_6)||
					(nram==7&&((2**DEPTH_OUT_7-1)&read_addr_ram_7_rg+1)==write_addr_ram_7))?0:step_data):step_data));
		step_width<=
			(step_data==0?
				((nram==0&&read_addr_ram_0_rg!=write_addr_ram_0)||
					(nram==1&&read_addr_ram_1_rg!=write_addr_ram_1)||
					(nram==2&&read_addr_ram_2_rg!=write_addr_ram_2)||
					(nram==3&&read_addr_ram_3_rg!=write_addr_ram_3)||
					(nram==4&&read_addr_ram_4_rg!=write_addr_ram_4)||
					(nram==5&&read_addr_ram_5_rg!=write_addr_ram_5)||
					(nram==6&&read_addr_ram_6_rg!=write_addr_ram_6)||
					(nram==7&&read_addr_ram_7_rg!=write_addr_ram_7)?0:step_width):
			(step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1&&step_crc==0&&!(CRC_ON==1&&crc_equal==CRC_END)?(step_width==width?0:step_width+1):step_width));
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
		crc<=
			(CRC_ON==1?
				(step_buf>=0&&step_buf<2**(LENGTH_BUFFER-1)&&step_data==1&&step_crc==0?
					(crc_equal==CRC_START?16'hFF:
					(crc_equal==CRC_END?{crc[7:0]^crc_out[15:8],crc_out[7:0]}:crc_out)):crc):0);
	end
	
	//header
	wire [7:0] out_header;
	reg [6-1:0] rd_header;
	header_module header(CLK_ENET_QUATER, rd_header, out_header);
	
	//crc32
	wire [7:0] rd_crc32;
	assign rd_crc32=
		(step_ethernet==8?out_header_rev^8'hFF:
		(step_ethernet>8&&step_ethernet<42+8?out_header_rev^crc32[23:16]^out_crc32[31:24]:
		(step_ethernet>=42+8&&step_ethernet<2**(LENGTH_BUFFER-1)+42+8?out_buf_rev^crc32[23:16]^out_crc32[31:24]:0)));
	wire [31:0] out_crc32;
	crc32_module crc32_rom(CLK_ENET_QUATER, rd_crc32, out_crc32);
	
	reg [1:0] done_fix=0, done_phy=0;
	reg [LENGTH_BUFFER-1:0] step_ethernet=2**(LENGTH_BUFFER-1)+42+8+4+12;
	reg [31:0] crc32;
	wire [7:0] out_header_rev={out_header[0],out_header[1],out_header[2],out_header[3],out_header[4],out_header[5],out_header[6],out_header[7]};
	wire [7:0] out_buf_rev={out_buf[0],out_buf[1],out_buf[2],out_buf[3],out_buf[4],out_buf[5],out_buf[6],out_buf[7]};
	wire [31:0] crc32_rev={crc32[0],crc32[1],crc32[2],crc32[3],crc32[4],crc32[5],crc32[6],crc32[7],crc32[8],crc32[9],crc32[10],crc32[11],crc32[12],crc32[13],crc32[14],crc32[15],
		crc32[16],crc32[17],crc32[18],crc32[19],crc32[20],crc32[21],crc32[22],crc32[23],crc32[24],crc32[25],crc32[26],crc32[27],crc32[28],crc32[29],crc32[30],crc32[31]};
	wire [31:0] out_crc32_rev={out_crc32[0],out_crc32[1],out_crc32[2],out_crc32[3],out_crc32[4],out_crc32[5],out_crc32[6],out_crc32[7],out_crc32[8],out_crc32[9],out_crc32[10],out_crc32[11],out_crc32[12],out_crc32[13],
		out_crc32[14],out_crc32[15],out_crc32[16],out_crc32[17],out_crc32[18],out_crc32[19],out_crc32[20],out_crc32[21],out_crc32[22],out_crc32[23],out_crc32[24],out_crc32[25],out_crc32[26],out_crc32[27],out_crc32[28],
		out_crc32[29],out_crc32[30],out_crc32[31]};
	always @(posedge CLK_ENET_QUATER) begin
		done_fix<=done;
		step_ethernet<=
			(step_ethernet==2**(LENGTH_BUFFER-1)+42+8+4+12&&(done_phy[0]!=done_fix[0]||done_phy[1]!=done_fix[1])?0:
			(step_ethernet==2**(LENGTH_BUFFER-1)+42+8+4+12?step_ethernet:step_ethernet+1));
		read_buf[LENGTH_BUFFER-1]<=(step_ethernet==2**(LENGTH_BUFFER-1)+42+8+4+12&&done_phy[0]!=done_fix[0]?0:(step_ethernet==2**(LENGTH_BUFFER-1)+42+8+4+12&&done_phy[1]!=done_fix[1]?1:read_buf[LENGTH_BUFFER-1]));
		tx_en<=(step_ethernet>=0&&step_ethernet<2**(LENGTH_BUFFER-1)+42+8+4?1:0);
		rd_header<=
			(step_ethernet==8-2?0:
			(step_ethernet>8-2&&step_ethernet<42+8-2?rd_header+1:rd_header));
		read_buf[LENGTH_BUFFER-1-1:0]<=
			(step_ethernet==42+8-2?0:
			(step_ethernet>42+8-2&&step_ethernet<2**(LENGTH_BUFFER-1)+42+8-2?read_buf[LENGTH_BUFFER-1-1:0]+1:read_buf[LENGTH_BUFFER-1-1:0]));
		txd<=
			(step_ethernet>=0&&step_ethernet<7?8'h55:
			(step_ethernet==7?8'hd5:
			(step_ethernet>=8&&step_ethernet<42+8?out_header:
			(step_ethernet>=42+8&&step_ethernet<2**(LENGTH_BUFFER-1)+42+8?out_buf:
			(step_ethernet==2**(LENGTH_BUFFER-1)+42+8?~(crc32_rev[15:8]^out_crc32_rev[7:0]):
			(step_ethernet==2**(LENGTH_BUFFER-1)+42+8+1?~crc32_rev[15:8]:
			(step_ethernet==2**(LENGTH_BUFFER-1)+42+8+2?~crc32_rev[23:16]:
			(step_ethernet==2**(LENGTH_BUFFER-1)+42+8+3?~crc32_rev[31:24]:txd))))))));
		crc32<=
			(step_ethernet==8?32'hFFFFFF:
			(step_ethernet>8&&step_ethernet<2**(LENGTH_BUFFER-1)+42+8?{crc32[15:0],8'h00}^out_crc32[23:0]:
			(step_ethernet==2**(LENGTH_BUFFER-1)+42+8?{crc32[23:0],8'h00}^out_crc32[31:0]:crc32)));
		for(i=0;i<2;i=i+1) done_phy[i]<=(step_ethernet==2**(LENGTH_BUFFER-1)+42+8+4+12-1&&read_buf[LENGTH_BUFFER-1]==i?~done_phy[i]:done_phy[i]);
	end
	
	reg clk_ethernet_switch=0, clk_ethernet_switch_old=0;
	always @(posedge CLK_ENET_QUATER) clk_ethernet_switch<=~clk_ethernet_switch;
	always @(posedge CLK_ENET) clk_ethernet_switch_old<=clk_ethernet_switch;
	
	reg tx_en=0;
	reg [7:0] txd=0;
	reg [1:0] step_clk_ethernet=3;
	always @(posedge CLK_ENET) begin
		step_clk_ethernet<=
			(step_clk_ethernet==3&&clk_ethernet_switch!=clk_ethernet_switch_old?0:
			(step_clk_ethernet==3?step_clk_ethernet:step_clk_ethernet+1));
		TXD<=
			(step_clk_ethernet==3?txd[1:0]:
			(step_clk_ethernet==0?txd[3:2]:
			(step_clk_ethernet==1?txd[5:4]:txd[7:6])));
		TX_EN<=tx_en;
	end
endmodule