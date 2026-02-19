//ram_buf[0]=32768
//таблица смещений должна быть выровнена по 8
// `define ENET
// `define SEND_SENSORS 
module main #(parameter WIDTH=16, EXT_SENSORS=8, CNT_SENSORS=192, EXT_SAMPLE=10, EXT_TRACK=9, EXT_SAMPLE_TRACK=9, AVR_TABLE_MAX=65536, FIR_32768M64M192=32'h4ac00000, EXT_CNT_SAMPLE_OUT=7, CNT_SAMPLE_OUT=96)
	(input CLK, CLK_N, output SCK, output WS, input [CNT_SENSORS/2-1:0] SD
// `ifdef ENET
	, output ENET_RST_N, output ENET_TX_EN, output [1:0] ENET_TX_DATA, output ENET_MDC, inout ENET_MDIO
// `else
	, input CLK_FT245, input RXF_N, output OE_N, RD_N, input TXE_N, output WR_N, inout [7:0] DATA, output SIWU_N
// `endif
	);
	
	wire clk_100, clk_50, clk_sck, clk_12p5, locked;
	pll_module pll(clk_100, clk_50, clk_sck, clk_12p5, locked, CLK, CLK_N);

	assign WS=~ws;
	
	genvar gv;
	integer i;
	
	reg [7:0] we_out=0;
	reg [31:0] in_out_0, in_out_1, in_out_2, in_out_3, in_out_4, in_out_5, in_out_6, in_out_7;
// `ifdef ENET
	ethernet_100_module #(.WIDTH_0(32), .DEPTH_OUT_0(9), .CRC_ON(1))
		ethernet(clk_100, clk_50, clk_12p5, ENET_TX_EN, ENET_TX_DATA, ENET_MDC, ENET_MDIO, locked, ENET_RST_N, we_out, in_out_0, in_out_1, in_out_2, in_out_3, in_out_4, in_out_5, in_out_6, in_out_7);
// `else
	wire [3:0] wr_ft;
	reg [3:0] rd_ft=0;
	wire [7:0] out_ft;
	ft245_buffer_8_module #(.DEPTH_IN(4), .DEPTH_OUT_0(9), .WIDTH_0(32), .CRC_ON(1))
		ft245(clk_100, clk_50, CLK_FT245, RXF_N, OE_N, RD_N, TXE_N, WR_N, DATA, wr_ft, rd_ft, out_ft, we_out, in_out_0, in_out_1, in_out_2, in_out_3, in_out_4, in_out_5, in_out_6, in_out_7);
    assign SIWU_N=1;
// `endif
	
	xadc_module xadc(.dclk_in(clk_100));

	//data_in
    //11.1111MHz->2.777777MHz
	reg [1:0] step_clk_conv=3;
	always @(posedge clk_sck) step_clk_conv<=(step_clk_conv==3?0:step_clk_conv+1);
	
	reg [1:0] in_sck=0;
	altddio_out_module altddio_out(~in_sck,SCK,clk_sck,0);
	always @(posedge clk_sck) in_sck<=(step_clk_conv>=1&&step_clk_conv<3?2'b11:2'b00);

	reg [5:0] step_sensors=0;
	reg [WIDTH-1:0] sd[CNT_SENSORS/2-1:0], data[CNT_SENSORS/2-1:0];
	reg ws=0;
	always @(posedge clk_sck) begin
		step_sensors<=(step_clk_conv==3?(step_sensors==63?0:step_sensors+1):step_sensors);
		ws<=
			(step_clk_conv==3?
				(step_sensors==0?1:
				(step_sensors==32?0:ws)):ws);
		for(i=0;i<CNT_SENSORS/2;i=i+1) begin
			sd[i]<=(step_clk_conv==3?{sd[i][WIDTH-1-1:0],SD[i]}:sd[i]);
			data[i]<=(step_clk_conv==3?(step_sensors==26-8||step_sensors==58-8?{~sd[i][WIDTH-1],sd[i][WIDTH-1-1:0]}:data[i]):data[i]);
		end
	end

	//interim_buf
	reg we_interim_buf[2-1:0];
	reg [EXT_SAMPLE-1:0] wr_interim_buf=0, rd_interim_buf=0;
	reg [WIDTH-1:0] in_interim_buf[CNT_SENSORS-1:0];
	wire [WIDTH-1:0] out_interim_buf[CNT_SENSORS-1:0];
	//buf
	reg we_buf;
	reg [EXT_SAMPLE-1:0] wr_buf, rd_buf[CNT_SENSORS-1:0];
	reg [WIDTH-1:0] in_buf[CNT_SENSORS-1:0];
	wire [WIDTH-1:0] out_buf[CNT_SENSORS-1:0];

	generate
		for (gv=0; gv<CNT_SENSORS; gv=gv+1) begin :ram_buf
			ram_module #(.DATA_WIDTH(WIDTH), .ADDR_WIDTH(EXT_SAMPLE)) ram_interim(clk_100, we_interim_buf[gv%2], wr_interim_buf, in_interim_buf[gv], rd_interim_buf, out_interim_buf[gv]);
			ram_module #(.DATA_WIDTH(WIDTH), .ADDR_WIDTH(EXT_SAMPLE)) ram_sample(clk_100, we_buf, wr_buf, in_buf[gv], rd_buf[gv], out_buf[gv]);
		end
	endgenerate
	
	reg [5:0] step_sensors_old;
	reg [EXT_SAMPLE:0] step_move_buf=2**EXT_SAMPLE+2;
	always @(posedge clk_100) begin
		step_sensors_old<=step_sensors;
		we_interim_buf[0]<=(step_sensors!=step_sensors_old&&step_sensors==27-8?1:0);
		for(i=0;i<CNT_SENSORS;i=i+2) in_interim_buf[i]<=(step_sensors!=step_sensors_old&&step_sensors==27-8?data[(i-0)/2]:in_interim_buf[i]);
		we_interim_buf[1]<=(step_sensors!=step_sensors_old&&step_sensors==59-8?1:0);
		for(i=1;i<CNT_SENSORS;i=i+2) in_interim_buf[i]<=(step_sensors!=step_sensors_old&&step_sensors==59-8?data[(i-1)/2]:in_interim_buf[i]);
		wr_interim_buf<=(step_sensors!=step_sensors_old&&step_sensors==60-8?(wr_interim_buf==2**EXT_SAMPLE-1?0:wr_interim_buf+1):wr_interim_buf);
		step_move_buf<=
			(step_move_buf==2**EXT_SAMPLE+2&&step_sensors!=step_sensors_old&&step_sensors==60-8&&wr_interim_buf==2**EXT_SAMPLE-1?0:
			(step_move_buf==2**EXT_SAMPLE+2?step_move_buf:step_move_buf+1));
		rd_interim_buf<=
			(step_move_buf==0?0:
			(step_move_buf>0&&step_move_buf<2**EXT_SAMPLE?rd_interim_buf+1:rd_interim_buf));
		we_buf<=(step_move_buf>=2&&step_move_buf<2**EXT_SAMPLE+2?1:0);
		wr_buf<=
			(step_move_buf==2?0:
			(step_move_buf>2&&step_move_buf<2**EXT_SAMPLE+2?wr_buf+1:wr_buf));
		for(i=0;i<CNT_SENSORS;i=i+1) in_buf[i]<=(step_move_buf==2?16'h8000:(step_move_buf>2&&step_move_buf<2**EXT_SAMPLE+2?out_interim_buf[i]:in_buf[i]));
	end
	
	//table_working
	//ram_working
	reg we_working=0;
	reg [EXT_SENSORS-1:0] wr_working=0, rd_working=0;
	reg odd_data=0;
	reg [WIDTH+EXT_SAMPLE-1:0] in_working=0;
	wire [WIDTH+EXT_SAMPLE-1:0] out_working;
	ram_module #(.DATA_WIDTH(WIDTH+EXT_SAMPLE), .ADDR_WIDTH(EXT_SENSORS)) ram_working(clk_50, we_working, wr_working, in_working, rd_working, out_working);
	//ram_table
	reg we_table=0;
	reg [EXT_SENSORS-1:0] wr_table=0, rd_table=0;
	reg [WIDTH+EXT_SAMPLE-1:0] in_table=0;
	wire [WIDTH+EXT_SAMPLE-1:0] out_table;
	ram_module #(.DATA_WIDTH(WIDTH+EXT_SAMPLE), .ADDR_WIDTH(EXT_SENSORS)) ram_table(clk_50, we_table, wr_table, in_table, rd_table, out_table);
	
	reg [EXT_SENSORS-1:0] step_working=0;
	reg [EXT_SENSORS:0] step_working_delay=0;
	reg [WIDTH+EXT_SENSORS+EXT_SAMPLE-1:0] avr_sensor;
	reg [WIDTH-1:0] avr_table;
	reg [CNT_SENSORS-1:0] table_working;
	reg [5:0] step_sensors_50_old;
	reg [EXT_SAMPLE-1:0] wr_interim_buf_table;
	always @(posedge clk_50) begin
		step_sensors_50_old<=step_sensors;
		step_working<=
			(step_working==0&&step_sensors!=step_sensors_50_old&&step_sensors==27-8?1:
			(step_working==0&&step_sensors!=step_sensors_50_old&&step_sensors==59-8?1:
			(step_working==0?step_working:
			(step_working==2**(EXT_SENSORS-1)-1?0:step_working+1))));
		odd_data<=
			(step_working==0&&step_sensors!=step_sensors_50_old&&step_sensors==27-8?0:
			(step_working==0&&step_sensors!=step_sensors_50_old&&step_sensors==59-8?1:odd_data));
		wr_interim_buf_table<=(step_sensors!=step_sensors_50_old&&step_sensors==26-8?wr_interim_buf:wr_interim_buf_table);
		rd_working<=
			(step_working==3-2?0+odd_data:
			(step_working>3-2&&step_working<CNT_SENSORS/2+3-2?rd_working+2:rd_working));
		we_working<=(step_working>=3&&step_working<CNT_SENSORS/2+3?1:0);
		wr_working<=
			(step_working==3?0+odd_data:
			(step_working>3&&step_working<CNT_SENSORS/2+3?wr_working+2:wr_working));
		in_working<=
			(step_working>=3&&step_working<CNT_SENSORS/2+3?
				(wr_interim_buf_table==0?0:out_working)+(data[step_working-3][WIDTH-1]==1?{1'b0,data[step_working-3][WIDTH-1-1:0]}:{1'b0,(~data[step_working-3][WIDTH-1-1:0])+1'b1}):in_working);
		we_table<=(wr_interim_buf_table==2**EXT_SAMPLE-1&&step_working>=3&&step_working<CNT_SENSORS/2+3?1:0);
		wr_table<=
			(wr_interim_buf_table==2**EXT_SAMPLE-1&&step_working==3?0+odd_data:
			(wr_interim_buf_table==2**EXT_SAMPLE-1&&step_working>3&&step_working<CNT_SENSORS/2+3?wr_table+2:wr_table));
		in_table<=
			(wr_interim_buf_table==2**EXT_SAMPLE-1&&step_working>=3&&step_working<CNT_SENSORS/2+3?
				out_working+(data[step_working-3][WIDTH-1]==1?{1'b0,data[step_working-3][WIDTH-1-1:0]}:{1'b0,(~data[step_working-3][WIDTH-1-1:0])+1'b1}):in_table);
		avr_sensor<=
			(step_working==0&&step_sensors!=step_sensors_50_old&&step_sensors==27-8&&wr_interim_buf_table==0?0:
			(step_working>=3&&step_working<CNT_SENSORS/2+3?avr_sensor+(data[step_working-3][WIDTH-1]==1?{1'b0,data[step_working-3][WIDTH-1-1:0]}:{1'b0,(~data[step_working-3][WIDTH-1-1:0])+1'b1}):avr_sensor));
		step_working_delay<=
			(step_working_delay==0&&wr_interim_buf_table==2**EXT_SAMPLE-1&&odd_data==1&&step_working==CNT_SENSORS/2+3?1:
			(step_working_delay==0?step_working_delay:
			(step_working_delay==2**EXT_SENSORS-1?0:step_working_delay+1)));
		rd_table<=
			(step_working_delay==0&&wr_interim_buf_table==2**EXT_SAMPLE-1&&odd_data==1&&step_working==CNT_SENSORS/2+3?0:
			(step_working_delay>0&&step_working_delay<CNT_SENSORS?rd_table+1:rd_table));
		avr_table<=(step_working_delay==1?avr_sensor[WIDTH+EXT_SENSORS+EXT_SAMPLE-1:EXT_SENSORS-2+EXT_SAMPLE]/3:avr_table);
		for(i=0;i<CNT_SENSORS;i=i+1) begin
			table_working[i]<=
				(step_working_delay>=2&&step_working_delay<CNT_SENSORS+2&&i==step_working_delay-2?
					((out_table[WIDTH+EXT_SAMPLE-1:EXT_SAMPLE]>avr_table?out_table[WIDTH+EXT_SAMPLE-1:EXT_SAMPLE]-avr_table:avr_table-out_table[WIDTH+EXT_SAMPLE-1:EXT_SAMPLE])<AVR_TABLE_MAX?1:0):table_working[i]);
		end
	end
	
	//table_shift
   reg [EXT_TRACK-1:0] rd_table_shift;
   wire [15:0] out_table_shift[CNT_SENSORS-1:0];
   table_shift_0_module table_shift_0(rd_table_shift,clk_100,out_table_shift[0]);
   table_shift_1_module table_shift_1(rd_table_shift,clk_100,out_table_shift[1]);
   table_shift_2_module table_shift_2(rd_table_shift,clk_100,out_table_shift[2]);
   table_shift_3_module table_shift_3(rd_table_shift,clk_100,out_table_shift[3]);
   table_shift_4_module table_shift_4(rd_table_shift,clk_100,out_table_shift[4]);
   table_shift_5_module table_shift_5(rd_table_shift,clk_100,out_table_shift[5]);
   table_shift_6_module table_shift_6(rd_table_shift,clk_100,out_table_shift[6]);
   table_shift_7_module table_shift_7(rd_table_shift,clk_100,out_table_shift[7]);
   table_shift_8_module table_shift_8(rd_table_shift,clk_100,out_table_shift[8]);
   table_shift_9_module table_shift_9(rd_table_shift,clk_100,out_table_shift[9]);
   table_shift_10_module table_shift_10(rd_table_shift,clk_100,out_table_shift[10]);
   table_shift_11_module table_shift_11(rd_table_shift,clk_100,out_table_shift[11]);
   table_shift_12_module table_shift_12(rd_table_shift,clk_100,out_table_shift[12]);
   table_shift_13_module table_shift_13(rd_table_shift,clk_100,out_table_shift[13]);
   table_shift_14_module table_shift_14(rd_table_shift,clk_100,out_table_shift[14]);
   table_shift_15_module table_shift_15(rd_table_shift,clk_100,out_table_shift[15]);
   table_shift_16_module table_shift_16(rd_table_shift,clk_100,out_table_shift[16]);
   table_shift_17_module table_shift_17(rd_table_shift,clk_100,out_table_shift[17]);
   table_shift_18_module table_shift_18(rd_table_shift,clk_100,out_table_shift[18]);
   table_shift_19_module table_shift_19(rd_table_shift,clk_100,out_table_shift[19]);
   table_shift_20_module table_shift_20(rd_table_shift,clk_100,out_table_shift[20]);
   table_shift_21_module table_shift_21(rd_table_shift,clk_100,out_table_shift[21]);
   table_shift_22_module table_shift_22(rd_table_shift,clk_100,out_table_shift[22]);
   table_shift_23_module table_shift_23(rd_table_shift,clk_100,out_table_shift[23]);
   table_shift_24_module table_shift_24(rd_table_shift,clk_100,out_table_shift[24]);
   table_shift_25_module table_shift_25(rd_table_shift,clk_100,out_table_shift[25]);
   table_shift_26_module table_shift_26(rd_table_shift,clk_100,out_table_shift[26]);
   table_shift_27_module table_shift_27(rd_table_shift,clk_100,out_table_shift[27]);
   table_shift_28_module table_shift_28(rd_table_shift,clk_100,out_table_shift[28]);
   table_shift_29_module table_shift_29(rd_table_shift,clk_100,out_table_shift[29]);
   table_shift_30_module table_shift_30(rd_table_shift,clk_100,out_table_shift[30]);
   table_shift_31_module table_shift_31(rd_table_shift,clk_100,out_table_shift[31]);
   table_shift_32_module table_shift_32(rd_table_shift,clk_100,out_table_shift[32]);
   table_shift_33_module table_shift_33(rd_table_shift,clk_100,out_table_shift[33]);
   table_shift_34_module table_shift_34(rd_table_shift,clk_100,out_table_shift[34]);
   table_shift_35_module table_shift_35(rd_table_shift,clk_100,out_table_shift[35]);
   table_shift_36_module table_shift_36(rd_table_shift,clk_100,out_table_shift[36]);
   table_shift_37_module table_shift_37(rd_table_shift,clk_100,out_table_shift[37]);
   table_shift_38_module table_shift_38(rd_table_shift,clk_100,out_table_shift[38]);
   table_shift_39_module table_shift_39(rd_table_shift,clk_100,out_table_shift[39]);
   table_shift_40_module table_shift_40(rd_table_shift,clk_100,out_table_shift[40]);
   table_shift_41_module table_shift_41(rd_table_shift,clk_100,out_table_shift[41]);
   table_shift_42_module table_shift_42(rd_table_shift,clk_100,out_table_shift[42]);
   table_shift_43_module table_shift_43(rd_table_shift,clk_100,out_table_shift[43]);
   table_shift_44_module table_shift_44(rd_table_shift,clk_100,out_table_shift[44]);
   table_shift_45_module table_shift_45(rd_table_shift,clk_100,out_table_shift[45]);
   table_shift_46_module table_shift_46(rd_table_shift,clk_100,out_table_shift[46]);
   table_shift_47_module table_shift_47(rd_table_shift,clk_100,out_table_shift[47]);
   table_shift_48_module table_shift_48(rd_table_shift,clk_100,out_table_shift[48]);
   table_shift_49_module table_shift_49(rd_table_shift,clk_100,out_table_shift[49]);
   table_shift_50_module table_shift_50(rd_table_shift,clk_100,out_table_shift[50]);
   table_shift_51_module table_shift_51(rd_table_shift,clk_100,out_table_shift[51]);
   table_shift_52_module table_shift_52(rd_table_shift,clk_100,out_table_shift[52]);
   table_shift_53_module table_shift_53(rd_table_shift,clk_100,out_table_shift[53]);
   table_shift_54_module table_shift_54(rd_table_shift,clk_100,out_table_shift[54]);
   table_shift_55_module table_shift_55(rd_table_shift,clk_100,out_table_shift[55]);
   table_shift_56_module table_shift_56(rd_table_shift,clk_100,out_table_shift[56]);
   table_shift_57_module table_shift_57(rd_table_shift,clk_100,out_table_shift[57]);
   table_shift_58_module table_shift_58(rd_table_shift,clk_100,out_table_shift[58]);
   table_shift_59_module table_shift_59(rd_table_shift,clk_100,out_table_shift[59]);
   table_shift_60_module table_shift_60(rd_table_shift,clk_100,out_table_shift[60]);
   table_shift_61_module table_shift_61(rd_table_shift,clk_100,out_table_shift[61]);
   table_shift_62_module table_shift_62(rd_table_shift,clk_100,out_table_shift[62]);
   table_shift_63_module table_shift_63(rd_table_shift,clk_100,out_table_shift[63]);
   table_shift_64_module table_shift_64(rd_table_shift,clk_100,out_table_shift[64]);
   table_shift_65_module table_shift_65(rd_table_shift,clk_100,out_table_shift[65]);
   table_shift_66_module table_shift_66(rd_table_shift,clk_100,out_table_shift[66]);
   table_shift_67_module table_shift_67(rd_table_shift,clk_100,out_table_shift[67]);
   table_shift_68_module table_shift_68(rd_table_shift,clk_100,out_table_shift[68]);
   table_shift_69_module table_shift_69(rd_table_shift,clk_100,out_table_shift[69]);
   table_shift_70_module table_shift_70(rd_table_shift,clk_100,out_table_shift[70]);
   table_shift_71_module table_shift_71(rd_table_shift,clk_100,out_table_shift[71]);
   table_shift_72_module table_shift_72(rd_table_shift,clk_100,out_table_shift[72]);
   table_shift_73_module table_shift_73(rd_table_shift,clk_100,out_table_shift[73]);
   table_shift_74_module table_shift_74(rd_table_shift,clk_100,out_table_shift[74]);
   table_shift_75_module table_shift_75(rd_table_shift,clk_100,out_table_shift[75]);
   table_shift_76_module table_shift_76(rd_table_shift,clk_100,out_table_shift[76]);
   table_shift_77_module table_shift_77(rd_table_shift,clk_100,out_table_shift[77]);
   table_shift_78_module table_shift_78(rd_table_shift,clk_100,out_table_shift[78]);
   table_shift_79_module table_shift_79(rd_table_shift,clk_100,out_table_shift[79]);
   table_shift_80_module table_shift_80(rd_table_shift,clk_100,out_table_shift[80]);
   table_shift_81_module table_shift_81(rd_table_shift,clk_100,out_table_shift[81]);
   table_shift_82_module table_shift_82(rd_table_shift,clk_100,out_table_shift[82]);
   table_shift_83_module table_shift_83(rd_table_shift,clk_100,out_table_shift[83]);
   table_shift_84_module table_shift_84(rd_table_shift,clk_100,out_table_shift[84]);
   table_shift_85_module table_shift_85(rd_table_shift,clk_100,out_table_shift[85]);
   table_shift_86_module table_shift_86(rd_table_shift,clk_100,out_table_shift[86]);
   table_shift_87_module table_shift_87(rd_table_shift,clk_100,out_table_shift[87]);
   table_shift_88_module table_shift_88(rd_table_shift,clk_100,out_table_shift[88]);
   table_shift_89_module table_shift_89(rd_table_shift,clk_100,out_table_shift[89]);
   table_shift_90_module table_shift_90(rd_table_shift,clk_100,out_table_shift[90]);
   table_shift_91_module table_shift_91(rd_table_shift,clk_100,out_table_shift[91]);
   table_shift_92_module table_shift_92(rd_table_shift,clk_100,out_table_shift[92]);
   table_shift_93_module table_shift_93(rd_table_shift,clk_100,out_table_shift[93]);
   table_shift_94_module table_shift_94(rd_table_shift,clk_100,out_table_shift[94]);
   table_shift_95_module table_shift_95(rd_table_shift,clk_100,out_table_shift[95]);
   table_shift_96_module table_shift_96(rd_table_shift,clk_100,out_table_shift[96]);
   table_shift_97_module table_shift_97(rd_table_shift,clk_100,out_table_shift[97]);
   table_shift_98_module table_shift_98(rd_table_shift,clk_100,out_table_shift[98]);
   table_shift_99_module table_shift_99(rd_table_shift,clk_100,out_table_shift[99]);
   table_shift_100_module table_shift_100(rd_table_shift,clk_100,out_table_shift[100]);
   table_shift_101_module table_shift_101(rd_table_shift,clk_100,out_table_shift[101]);
   table_shift_102_module table_shift_102(rd_table_shift,clk_100,out_table_shift[102]);
   table_shift_103_module table_shift_103(rd_table_shift,clk_100,out_table_shift[103]);
   table_shift_104_module table_shift_104(rd_table_shift,clk_100,out_table_shift[104]);
   table_shift_105_module table_shift_105(rd_table_shift,clk_100,out_table_shift[105]);
   table_shift_106_module table_shift_106(rd_table_shift,clk_100,out_table_shift[106]);
   table_shift_107_module table_shift_107(rd_table_shift,clk_100,out_table_shift[107]);
   table_shift_108_module table_shift_108(rd_table_shift,clk_100,out_table_shift[108]);
   table_shift_109_module table_shift_109(rd_table_shift,clk_100,out_table_shift[109]);
   table_shift_110_module table_shift_110(rd_table_shift,clk_100,out_table_shift[110]);
   table_shift_111_module table_shift_111(rd_table_shift,clk_100,out_table_shift[111]);
   table_shift_112_module table_shift_112(rd_table_shift,clk_100,out_table_shift[112]);
   table_shift_113_module table_shift_113(rd_table_shift,clk_100,out_table_shift[113]);
   table_shift_114_module table_shift_114(rd_table_shift,clk_100,out_table_shift[114]);
   table_shift_115_module table_shift_115(rd_table_shift,clk_100,out_table_shift[115]);
   table_shift_116_module table_shift_116(rd_table_shift,clk_100,out_table_shift[116]);
   table_shift_117_module table_shift_117(rd_table_shift,clk_100,out_table_shift[117]);
   table_shift_118_module table_shift_118(rd_table_shift,clk_100,out_table_shift[118]);
   table_shift_119_module table_shift_119(rd_table_shift,clk_100,out_table_shift[119]);
   table_shift_120_module table_shift_120(rd_table_shift,clk_100,out_table_shift[120]);
   table_shift_121_module table_shift_121(rd_table_shift,clk_100,out_table_shift[121]);
   table_shift_122_module table_shift_122(rd_table_shift,clk_100,out_table_shift[122]);
   table_shift_123_module table_shift_123(rd_table_shift,clk_100,out_table_shift[123]);
   table_shift_124_module table_shift_124(rd_table_shift,clk_100,out_table_shift[124]);
   table_shift_125_module table_shift_125(rd_table_shift,clk_100,out_table_shift[125]);
   table_shift_126_module table_shift_126(rd_table_shift,clk_100,out_table_shift[126]);
   table_shift_127_module table_shift_127(rd_table_shift,clk_100,out_table_shift[127]);
   table_shift_128_module table_shift_128(rd_table_shift,clk_100,out_table_shift[128]);
   table_shift_129_module table_shift_129(rd_table_shift,clk_100,out_table_shift[129]);
   table_shift_130_module table_shift_130(rd_table_shift,clk_100,out_table_shift[130]);
   table_shift_131_module table_shift_131(rd_table_shift,clk_100,out_table_shift[131]);
   table_shift_132_module table_shift_132(rd_table_shift,clk_100,out_table_shift[132]);
   table_shift_133_module table_shift_133(rd_table_shift,clk_100,out_table_shift[133]);
   table_shift_134_module table_shift_134(rd_table_shift,clk_100,out_table_shift[134]);
   table_shift_135_module table_shift_135(rd_table_shift,clk_100,out_table_shift[135]);
   table_shift_136_module table_shift_136(rd_table_shift,clk_100,out_table_shift[136]);
   table_shift_137_module table_shift_137(rd_table_shift,clk_100,out_table_shift[137]);
   table_shift_138_module table_shift_138(rd_table_shift,clk_100,out_table_shift[138]);
   table_shift_139_module table_shift_139(rd_table_shift,clk_100,out_table_shift[139]);
   table_shift_140_module table_shift_140(rd_table_shift,clk_100,out_table_shift[140]);
   table_shift_141_module table_shift_141(rd_table_shift,clk_100,out_table_shift[141]);
   table_shift_142_module table_shift_142(rd_table_shift,clk_100,out_table_shift[142]);
   table_shift_143_module table_shift_143(rd_table_shift,clk_100,out_table_shift[143]);
   table_shift_144_module table_shift_144(rd_table_shift,clk_100,out_table_shift[144]);
   table_shift_145_module table_shift_145(rd_table_shift,clk_100,out_table_shift[145]);
   table_shift_146_module table_shift_146(rd_table_shift,clk_100,out_table_shift[146]);
   table_shift_147_module table_shift_147(rd_table_shift,clk_100,out_table_shift[147]);
   table_shift_148_module table_shift_148(rd_table_shift,clk_100,out_table_shift[148]);
   table_shift_149_module table_shift_149(rd_table_shift,clk_100,out_table_shift[149]);
   table_shift_150_module table_shift_150(rd_table_shift,clk_100,out_table_shift[150]);
   table_shift_151_module table_shift_151(rd_table_shift,clk_100,out_table_shift[151]);
   table_shift_152_module table_shift_152(rd_table_shift,clk_100,out_table_shift[152]);
   table_shift_153_module table_shift_153(rd_table_shift,clk_100,out_table_shift[153]);
   table_shift_154_module table_shift_154(rd_table_shift,clk_100,out_table_shift[154]);
   table_shift_155_module table_shift_155(rd_table_shift,clk_100,out_table_shift[155]);
   table_shift_156_module table_shift_156(rd_table_shift,clk_100,out_table_shift[156]);
   table_shift_157_module table_shift_157(rd_table_shift,clk_100,out_table_shift[157]);
   table_shift_158_module table_shift_158(rd_table_shift,clk_100,out_table_shift[158]);
   table_shift_159_module table_shift_159(rd_table_shift,clk_100,out_table_shift[159]);
   table_shift_160_module table_shift_160(rd_table_shift,clk_100,out_table_shift[160]);
   table_shift_161_module table_shift_161(rd_table_shift,clk_100,out_table_shift[161]);
   table_shift_162_module table_shift_162(rd_table_shift,clk_100,out_table_shift[162]);
   table_shift_163_module table_shift_163(rd_table_shift,clk_100,out_table_shift[163]);
   table_shift_164_module table_shift_164(rd_table_shift,clk_100,out_table_shift[164]);
   table_shift_165_module table_shift_165(rd_table_shift,clk_100,out_table_shift[165]);
   table_shift_166_module table_shift_166(rd_table_shift,clk_100,out_table_shift[166]);
   table_shift_167_module table_shift_167(rd_table_shift,clk_100,out_table_shift[167]);
   table_shift_168_module table_shift_168(rd_table_shift,clk_100,out_table_shift[168]);
   table_shift_169_module table_shift_169(rd_table_shift,clk_100,out_table_shift[169]);
   table_shift_170_module table_shift_170(rd_table_shift,clk_100,out_table_shift[170]);
   table_shift_171_module table_shift_171(rd_table_shift,clk_100,out_table_shift[171]);
   table_shift_172_module table_shift_172(rd_table_shift,clk_100,out_table_shift[172]);
   table_shift_173_module table_shift_173(rd_table_shift,clk_100,out_table_shift[173]);
   table_shift_174_module table_shift_174(rd_table_shift,clk_100,out_table_shift[174]);
   table_shift_175_module table_shift_175(rd_table_shift,clk_100,out_table_shift[175]);
   table_shift_176_module table_shift_176(rd_table_shift,clk_100,out_table_shift[176]);
   table_shift_177_module table_shift_177(rd_table_shift,clk_100,out_table_shift[177]);
   table_shift_178_module table_shift_178(rd_table_shift,clk_100,out_table_shift[178]);
   table_shift_179_module table_shift_179(rd_table_shift,clk_100,out_table_shift[179]);
   table_shift_180_module table_shift_180(rd_table_shift,clk_100,out_table_shift[180]);
   table_shift_181_module table_shift_181(rd_table_shift,clk_100,out_table_shift[181]);
   table_shift_182_module table_shift_182(rd_table_shift,clk_100,out_table_shift[182]);
   table_shift_183_module table_shift_183(rd_table_shift,clk_100,out_table_shift[183]);
   table_shift_184_module table_shift_184(rd_table_shift,clk_100,out_table_shift[184]);
   table_shift_185_module table_shift_185(rd_table_shift,clk_100,out_table_shift[185]);
   table_shift_186_module table_shift_186(rd_table_shift,clk_100,out_table_shift[186]);
   table_shift_187_module table_shift_187(rd_table_shift,clk_100,out_table_shift[187]);
   table_shift_188_module table_shift_188(rd_table_shift,clk_100,out_table_shift[188]);
   table_shift_189_module table_shift_189(rd_table_shift,clk_100,out_table_shift[189]);
   table_shift_190_module table_shift_190(rd_table_shift,clk_100,out_table_shift[190]);
   table_shift_191_module table_shift_191(rd_table_shift,clk_100,out_table_shift[191]);
	
	reg [EXT_SAMPLE+2:0] step_sample_table_shift=0;
	reg [EXT_TRACK:0] step_track_table_shift=2**EXT_TRACK;
	reg [15:0] rd_buf_cur[CNT_SENSORS-1:0];
	reg [WIDTH+2-1:0] sum_track_1[CNT_SENSORS/4-1:0];
	reg [WIDTH+4-1:0] sum_track_2[CNT_SENSORS/16-1:0];
	reg [WIDTH+6-1:0] sum_track_3[CNT_SENSORS/64-1:0];
	reg [WIDTH+EXT_SENSORS-1:0] sum_track_4;
	reg [WIDTH+EXT_SENSORS+6-1:0] fir[1:0];
	reg [WIDTH+EXT_SENSORS+6-1:0] fir_fix;
	reg [3:0] step_fir[1:0];
	reg run_fft=0;
	always @(posedge clk_100) begin
		step_sample_table_shift<=
			(step_track_table_shift==2**EXT_TRACK&&step_move_buf==2**EXT_SAMPLE+2-1?0:
			(step_track_table_shift>=0&&step_track_table_shift<2**EXT_TRACK?(step_sample_table_shift==2**(EXT_SAMPLE+2)+16-1?0:step_sample_table_shift+1):step_sample_table_shift));
		step_track_table_shift<=
			(step_track_table_shift==2**EXT_TRACK&&step_move_buf==2**EXT_SAMPLE+2-1?0:
			(step_sample_table_shift==2**(EXT_SAMPLE+2)+16-1?(step_track_table_shift==2**EXT_TRACK?step_track_table_shift:step_track_table_shift+1):step_track_table_shift));
		rd_table_shift<=
			(step_track_table_shift==2**EXT_TRACK&&step_move_buf==2**EXT_SAMPLE+2-2?0:
			(step_sample_table_shift==2**(EXT_SAMPLE+2)+16-2?rd_table_shift+1:rd_table_shift));
		for(i=0;i<CNT_SENSORS;i=i+1) begin
			rd_buf_cur[i]<=(step_sample_table_shift==0?out_table_shift[i]:rd_buf_cur[i]+1);
			rd_buf[i]<=(rd_buf_cur[i][2:0]==0&&table_working[i]==1?rd_buf_cur[i][15:3]:0);
		end
		for(i=0;i<CNT_SENSORS/4;i=i+1) sum_track_1[i]<=out_buf[i*4]+out_buf[i*4+1]+out_buf[i*4+2]+out_buf[i*4+3];
		for(i=0;i<CNT_SENSORS/16;i=i+1) sum_track_2[i]<=sum_track_1[i*4]+sum_track_1[i*4+1]+sum_track_1[i*4+2]+sum_track_1[i*4+3];
		for(i=0;i<CNT_SENSORS/64;i=i+1) sum_track_3[i]<=sum_track_2[i*4]+sum_track_2[i*4+1]+sum_track_2[i*4+2]+sum_track_2[i*4+3];
		sum_track_4<=sum_track_3[0]+sum_track_3[1]+sum_track_3[2];
		for(i=0;i<2;i=i+1) begin
			step_fir[i]<=
				(step_sample_table_shift==i*8+6?0:
				(step_fir[i]==15?0:step_fir[i]+1));
			fir[i]<=
				(step_fir[i]==0?(sum_track_4<<0):
				(step_fir[i]==1?fir[i]+(sum_track_4<<1):
				(step_fir[i]==2?fir[i]+(sum_track_4<<1)+(sum_track_4<<0):
				(step_fir[i]==3?fir[i]+(sum_track_4<<2):
				(step_fir[i]==4?fir[i]+(sum_track_4<<2)+(sum_track_4<<0):
				(step_fir[i]==5?fir[i]+(sum_track_4<<2)+(sum_track_4<<1):
				(step_fir[i]==6?fir[i]+(sum_track_4<<2)+(sum_track_4<<1)+(sum_track_4<<0):
				(step_fir[i]==7?fir[i]+(sum_track_4<<3):
				(step_fir[i]==8?fir[i]+(sum_track_4<<2)+(sum_track_4<<1)+(sum_track_4<<0):
				(step_fir[i]==9?fir[i]+(sum_track_4<<2)+(sum_track_4<<1):
				(step_fir[i]==10?fir[i]+(sum_track_4<<2)+(sum_track_4<<0):
				(step_fir[i]==11?fir[i]+(sum_track_4<<2):
				(step_fir[i]==12?fir[i]+(sum_track_4<<1)+(sum_track_4<<0):
				(step_fir[i]==13?fir[i]+(sum_track_4<<1):
				(step_fir[i]==14?fir[i]+(sum_track_4<<0):fir[i])))))))))))))));
		end
		fir_fix<=
			(step_fir[0]==15?fir[0]:
			(step_fir[1]==15?fir[1]:fir_fix));
		run_fft<=(rd_table_shift==0&&step_sample_table_shift==22?~run_fft:run_fft);
	end
	
	//FFT
	// reg clk_12p5=0;
	// reg [2:0] step_clk_12p5=0;
	// always @(posedge clk_100) begin
		// step_clk_12p5<=(step_clk_12p5==7?0:step_clk_12p5+1);
		// clk_12p5<=(step_clk_12p5==4?1:(step_clk_12p5==0?0:clk_12p5));
	// end
   //converter_6
	reg [WIDTH+EXT_SENSORS+6:0] data_convert_fir;
	wire [31:0] out_convert_fir;
	convert_fir_module convert_fir(clk_12p5, 1'b1, data_convert_fir, , out_convert_fir);
	//subtract_8
	reg [31:0] dataa_sub_fir;
	wire [31:0] out_sub_fir;
	subtract_module sub_fir(clk_12p5, 1'b1, dataa_sub_fir, 1'b1, FIR_32768M64M192, , out_sub_fir);
	//rom_blackman
   reg [EXT_SAMPLE_TRACK-1:0] rd_blackman;
   wire [31:0] out_blackman;
   blackman_module blackman(rd_blackman, clk_12p5, out_blackman);
	//multiplication_5
	reg [31:0] dataa_mult_blackman, datab_mult_blackman;
	wire [31:0] out_mult_blackman;
	multiplication_module mult_blackman(clk_12p5, 1'b1, dataa_mult_blackman, 1'b1, datab_mult_blackman, , out_mult_blackman);
	//fft_512
	reg start_sink=0;
	reg [32-1:0] re_sink;
	wire start_source;
	wire [4:0] ext_source;
	wire [63:0] re_source, im_source;
	fft_module fft(clk_12p5, EXT_SAMPLE_TRACK, start_sink, re_sink, start_source, ext_source, re_source, im_source);
	//multiplication_5
	reg [31:0] dataa_mult_source[1:0], datab_mult_source[1:0];
	wire [31:0] out_mult_source[1:0];
	multiplication_module multiplication_source_0(clk_12p5, 1'b1, dataa_mult_source[0], 1'b1, datab_mult_source[0], , out_mult_source[0]);
	multiplication_module multiplication_source_1(clk_12p5, 1'b1, dataa_mult_source[1], 1'b1, datab_mult_source[1], , out_mult_source[1]);
	//adder_8
	reg [31:0] dataa_add_source, datab_add_source;
	wire [31:0] out_add_source;
	adder_module adder_source(clk_12p5, 1'b1, dataa_add_source, 1'b1, datab_add_source, , out_add_source);
	//ram_source
	reg we_source[1:0];
	reg [32-1:0] wr_source[1:0];
	wire [32-1:0] wr_source_rev[1:0];
	assign wr_source_rev[0]={wr_source[0][0],wr_source[0][1],wr_source[0][2],wr_source[0][3],wr_source[0][4],wr_source[0][5],wr_source[0][6],wr_source[0][7],wr_source[0][8],wr_source[0][9],wr_source[0][10],wr_source[0][11],
		wr_source[0][12],wr_source[0][13],wr_source[0][14],wr_source[0][15],wr_source[0][16],wr_source[0][17],wr_source[0][18],wr_source[0][19],wr_source[0][20],wr_source[0][21],wr_source[0][22],wr_source[0][23],
		wr_source[0][24],wr_source[0][25],wr_source[0][26],wr_source[0][27],wr_source[0][28],wr_source[0][29],wr_source[0][30],wr_source[0][31]}>>(32-EXT_SAMPLE_TRACK);
	assign wr_source_rev[1]={wr_source[1][0],wr_source[1][1],wr_source[1][2],wr_source[1][3],wr_source[1][4],wr_source[1][5],wr_source[1][6],wr_source[1][7],wr_source[1][8],wr_source[1][9],wr_source[1][10],wr_source[1][11],
		wr_source[1][12],wr_source[1][13],wr_source[1][14],wr_source[1][15],wr_source[1][16],wr_source[1][17],wr_source[1][18],wr_source[1][19],wr_source[1][20],wr_source[1][21],wr_source[1][22],wr_source[1][23],
		wr_source[1][24],wr_source[1][25],wr_source[1][26],wr_source[1][27],wr_source[1][28],wr_source[1][29],wr_source[1][30],wr_source[1][31]}>>(32-EXT_SAMPLE_TRACK);
	reg [EXT_SAMPLE_TRACK-1-1:0] rd_source[1:0];
	reg [32-1:0] in_source[1:0];
	wire [32-1:0] out_source[1:0];
	generate
		for (gv=0; gv<2; gv=gv+1) begin :ram_fft
			ram_module #(.DATA_WIDTH(32), .ADDR_WIDTH(EXT_SAMPLE_TRACK-1)) ram_source(clk_12p5, we_source[gv], wr_source_rev[gv], in_source[gv], rd_source[gv], out_source[gv]);
		end
	endgenerate
	
	reg [EXT_SAMPLE_TRACK:0] step_sink=0, step_source=0, step_calc=0;
	reg [EXT_TRACK:0] step_track_sink=2**EXT_TRACK, step_track_source=2**EXT_TRACK, step_track_calc=2**EXT_TRACK;
	reg run_fft_old=0;
	reg [4:0] step_run=0;
	reg [EXT_SAMPLE_TRACK:0] step_blackman=0;
	always @(posedge clk_12p5) begin
		run_fft_old<=run_fft;
		step_run<=
			(step_run==0&&run_fft!=run_fft_old?1:
			(step_run==0?step_run:
			(step_run==21?0:step_run+1)));
		data_convert_fir<=fir_fix[WIDTH+EXT_SENSORS+6-1:6];
		dataa_sub_fir<=out_convert_fir;
		step_blackman<=(step_run==13?0:(step_blackman==2**EXT_SAMPLE_TRACK+2-1?0:step_blackman+1));
		rd_blackman<=(step_blackman==0?0:rd_blackman+1);
		dataa_mult_blackman<=out_sub_fir;
		datab_mult_blackman<=out_blackman;
		step_sink<=
			(step_track_sink==2**EXT_TRACK&&step_run==21?1:
			(step_track_sink>=0&&step_track_sink<2**EXT_TRACK?(step_sink==2**EXT_SAMPLE_TRACK+2-1?0:step_sink+1):step_sink));
		step_track_sink<=
			(step_track_sink==2**EXT_TRACK&&step_run==21?0:
			(step_sink==2**EXT_SAMPLE_TRACK+2-1?(step_track_sink==2**EXT_TRACK?step_track_sink:step_track_sink+1):step_track_sink));
		start_sink<=(step_track_sink>=0&&step_track_sink<2**EXT_TRACK&&step_sink==1?1:0);
		re_sink<=(step_track_sink>=0&&step_track_sink<2**EXT_TRACK&&step_sink>=1&&step_sink<2**EXT_SAMPLE_TRACK+1?out_mult_blackman:re_sink);
		step_source<=
			(step_track_source==2**EXT_TRACK&&start_source?1:
			(step_track_source>=0&&step_track_source<2**EXT_TRACK?(step_source==2**EXT_SAMPLE_TRACK+2-1?0:step_source+1):step_source));
		step_track_source<=
			(step_track_source==2**EXT_TRACK&&start_source?0:
			(step_source==2**EXT_SAMPLE_TRACK+2-1?(step_track_source==2**EXT_TRACK?step_track_source:step_track_source+1):step_track_source));
		dataa_mult_source[0]<=(step_track_source>=0&&step_track_source<2**EXT_TRACK&&step_source>0&&step_source<2**(EXT_SAMPLE_TRACK-1)?re_source[31:0]:dataa_mult_source[0]);
		datab_mult_source[0]<=(step_track_source>=0&&step_track_source<2**EXT_TRACK&&step_source>0&&step_source<2**(EXT_SAMPLE_TRACK-1)?re_source[31:0]:datab_mult_source[0]);
		dataa_mult_source[1]<=(step_track_source>=0&&step_track_source<2**EXT_TRACK&&step_source>0&&step_source<2**(EXT_SAMPLE_TRACK-1)?im_source[31:0]:dataa_mult_source[1]);
		datab_mult_source[1]<=(step_track_source>=0&&step_track_source<2**EXT_TRACK&&step_source>0&&step_source<2**(EXT_SAMPLE_TRACK-1)?im_source[31:0]:datab_mult_source[1]);
		dataa_add_source<=(step_track_source>=0&&step_track_source<2**EXT_TRACK&&step_source>6&&step_source<2**(EXT_SAMPLE_TRACK-1)+6?out_mult_source[0]:dataa_add_source);
		datab_add_source<=(step_track_source>=0&&step_track_source<2**EXT_TRACK&&step_source>6&&step_source<2**(EXT_SAMPLE_TRACK-1)+6?out_mult_source[1]:datab_add_source);
		for(i=0;i<2;i=i+1) begin
			we_source[i]<=
				(i==step_track_source[0]?
					(step_track_source>=0&&step_track_source<2**EXT_TRACK&&step_source>6+9&&step_source<2**(EXT_SAMPLE_TRACK-1)+6+9?1:0):0);
			wr_source[i]<=
				(i==step_track_source[0]?
					(step_track_source>=0&&step_track_source<2**EXT_TRACK&&step_source==6+9+1?2:
					(step_track_source>=0&&step_track_source<2**EXT_TRACK&&step_source>6+9+1&&step_source<2**(EXT_SAMPLE_TRACK-1)+6+9?wr_source[i]+2:wr_source[i])):wr_source[i]);
			in_source[i]<=
				(i==step_track_source[0]?
					(step_track_source>=0&&step_track_source<2**EXT_TRACK&&step_source>6+9&&step_source<2**(EXT_SAMPLE_TRACK-1)+6+9?out_add_source:in_source[i]):in_source[i]);
		end
		step_calc<=
			(step_track_calc==2**EXT_TRACK&&step_track_source==0&&step_source==2**(EXT_SAMPLE_TRACK-1)+6+9-1?0:
			(step_track_calc>=0&&step_track_calc<2**EXT_TRACK?(step_calc==2**EXT_SAMPLE_TRACK+2-1?0:step_calc+1):step_calc));
		step_track_calc<=
			(step_track_calc==2**EXT_TRACK&&step_track_source==0&&step_source==2**(EXT_SAMPLE_TRACK-1)+6+9+29+15-1?0:
			(step_calc==2**EXT_SAMPLE_TRACK+2-1?(step_track_calc==2**EXT_TRACK?step_track_calc:step_track_calc+1):step_track_calc));
		for(i=0;i<2;i=i+1) begin
			rd_source[i]<=
				(i==step_track_calc[0]?
					(step_track_calc>=0&&step_track_calc<2**EXT_TRACK&&step_calc==0?0:
					(step_track_calc>=0&&step_track_calc<2**EXT_TRACK&&step_calc>0&&step_calc<2**(EXT_SAMPLE_TRACK-1)?rd_source[i]+1:rd_source[i])):rd_source[i]);
		end
	end
	
	//data_out
	reg clk_12p5_impulse=0, clk_12p5_impulse_old=0;
	always @(posedge clk_12p5) clk_12p5_impulse<=~clk_12p5_impulse;
	always @(posedge clk_100) clk_12p5_impulse_old<=clk_12p5_impulse;
	
`ifdef SEND_SENSORS
	reg [EXT_SENSORS-1:0] step_ft245_sensors=CNT_SENSORS/2;
	reg [EXT_SENSORS-2:0] step_ft245_sensors_half=CNT_SENSORS/4;
	reg [EXT_SAMPLE:0] step_ft245_sample=2**EXT_SAMPLE;
	reg [EXT_TRACK+EXT_CNT_SAMPLE_OUT:0] step_ft245_fft=(2**EXT_TRACK)*CNT_SAMPLE_OUT+1;
	reg switch_ft245=0;
	reg [EXT_SAMPLE-1:0] wr_interim_buf_ft245;
	always @(posedge clk_100) begin
		wr_interim_buf_ft245<=(step_sensors!=step_sensors_old&&step_sensors==26-8?wr_interim_buf:wr_interim_buf_ft245);
		step_ft245_sensors_half<=
			(switch_ft245==1?CNT_SENSORS/4:
			(step_ft245_sensors_half==CNT_SENSORS/4&&step_sensors!=step_sensors_old&&step_sensors==27-8?0:
			(step_ft245_sensors_half==CNT_SENSORS/4&&step_sensors!=step_sensors_old&&step_sensors==59-8?0:
			(step_ft245_sensors_half==CNT_SENSORS/4?step_ft245_sensors_half:step_ft245_sensors_half+1))));
		step_ft245_sensors<=
			(switch_ft245==1?CNT_SENSORS/2:
			(step_ft245_sensors==CNT_SENSORS/2&&step_sensors!=step_sensors_old&&step_sensors==27-8?0:
			(step_ft245_sensors==CNT_SENSORS/2&&step_sensors!=step_sensors_old&&step_sensors==59-8?CNT_SENSORS/4:
			(step_ft245_sensors==CNT_SENSORS/4-1?CNT_SENSORS/2:
			(step_ft245_sensors==CNT_SENSORS/2?step_ft245_sensors:step_ft245_sensors+1)))));
		step_ft245_sample<=
			(switch_ft245==1?2**EXT_SAMPLE:
			(step_ft245_sample==2**EXT_SAMPLE&&step_sensors!=step_sensors_old&&step_sensors==27-8&&wr_interim_buf_ft245==0?0:
			(step_ft245_sensors==CNT_SENSORS/2-1?(step_ft245_sample==2**EXT_SAMPLE?step_ft245_sample:step_ft245_sample+1):step_ft245_sample)));
		step_ft245_fft<=
			(clk_12p5_impulse!=clk_12p5_impulse_old?
				(switch_ft245==0?(2**EXT_TRACK)*CNT_SAMPLE_OUT+1:
				(step_ft245_fft==(2**EXT_TRACK)*CNT_SAMPLE_OUT+1&&step_track_calc==2**EXT_TRACK&&step_track_source==0&&step_source==2**(EXT_SAMPLE_TRACK-1)+6+9-1?0:
				(step_ft245_fft>=0&&step_ft245_fft<(2**EXT_TRACK)*CNT_SAMPLE_OUT+1&&step_track_calc>=0&&step_track_calc<2**EXT_TRACK?
					(step_calc>=2&&step_calc<CNT_SAMPLE_OUT+2?step_ft245_fft+1:
					(step_track_calc==2**EXT_TRACK-1&&step_calc==CNT_SAMPLE_OUT+2?step_ft245_fft+1:step_ft245_fft)):step_ft245_fft))):step_ft245_fft);
		switch_ft245<=
			(step_ft245_sensors==CNT_SENSORS/2-1&&step_ft245_sample==2**EXT_SAMPLE-1?1:
			(clk_12p5_impulse!=clk_12p5_impulse_old&&step_ft245_fft==(2**EXT_TRACK)*CNT_SAMPLE_OUT+1-1&&step_track_calc==2**EXT_TRACK-1&&step_calc==CNT_SAMPLE_OUT+2?0:switch_ft245));
		we_out[0]<=
			(switch_ft245==0&&step_ft245_sample==2**EXT_SAMPLE&&step_sensors!=step_sensors_old&&step_sensors==27-8&&wr_interim_buf_ft245==0?1:
			(step_ft245_sample>=0&&step_ft245_sample<2**EXT_SAMPLE&&step_ft245_sensors>=0&&step_ft245_sensors<CNT_SENSORS/2?1:
			(clk_12p5_impulse!=clk_12p5_impulse_old?
				(step_ft245_fft>=0&&step_ft245_fft<(2**EXT_TRACK)*CNT_SAMPLE_OUT+1&&step_track_calc>=0&&step_track_calc<2**EXT_TRACK?
					(step_calc>=2&&step_calc<CNT_SAMPLE_OUT+2?1:
					(step_track_calc==2**EXT_TRACK-1&&step_calc==CNT_SAMPLE_OUT+2?1:0)):0):0)));
		in_out_0<=
			(switch_ft245==0&&step_ft245_sample==2**EXT_SAMPLE&&step_sensors!=step_sensors_old&&step_sensors==27-8&&wr_interim_buf_ft245==0?32'hCCCCCCCC:
			(step_ft245_sample>=0&&step_ft245_sample<2**EXT_SAMPLE&&step_ft245_sensors>=0&&step_ft245_sensors<CNT_SENSORS/2?{data[(step_ft245_sensors_half<<1)+1],data[step_ft245_sensors_half<<1]}:
			(clk_12p5_impulse!=clk_12p5_impulse_old?
				(step_ft245_fft>=0&&step_ft245_fft<(2**EXT_TRACK)*CNT_SAMPLE_OUT+1&&step_track_calc>=0&&step_track_calc<2**EXT_TRACK?
					(step_calc>=2&&step_calc<CNT_SAMPLE_OUT+2?out_source[step_track_calc[0]]:
					(step_track_calc==2**EXT_TRACK-1&&step_calc==CNT_SAMPLE_OUT+2?32'hAAAAAAAA:in_out_0)):in_out_0):in_out_0)));
	end
`else
 	always @(posedge clk_100) begin
		we_out[0]<=
			(clk_12p5_impulse!=clk_12p5_impulse_old?
				(step_track_calc>=0&&step_track_calc<2**EXT_TRACK?
					(step_track_calc==0&&step_calc==2-1?1:
					(step_calc>=2&&step_calc<CNT_SAMPLE_OUT+2?1:
					(step_track_calc==2**EXT_TRACK-1&&step_calc==CNT_SAMPLE_OUT+2?1:0))):0):0);
		in_out_0<=
			(clk_12p5_impulse!=clk_12p5_impulse_old?
				(step_track_calc>=0&&step_track_calc<2**EXT_TRACK?
					(step_track_calc==0&&step_calc==2-1?32'hCCCCCCCC:
					(step_calc>=2&&step_calc<CNT_SAMPLE_OUT+2?out_source[step_track_calc[0]]:
					(step_track_calc==2**EXT_TRACK-1&&step_calc==CNT_SAMPLE_OUT+2?32'hAAAAAAAA:in_out_0))):in_out_0):in_out_0);
	end
`endif
	
endmodule
