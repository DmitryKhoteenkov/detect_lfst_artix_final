vlib work
vlib activehdl

vlib activehdl/xil_defaultlib
vlib activehdl/xpm

vmap xil_defaultlib activehdl/xil_defaultlib
vmap xpm activehdl/xpm

vlog -work xil_defaultlib  -sv2k12 \
"D:/Xilinx/Vivado/2017.3/data/ip/xpm/xpm_cdc/hdl/xpm_cdc.sv" \
"D:/Xilinx/Vivado/2017.3/data/ip/xpm/xpm_memory/hdl/xpm_memory.sv" \

vcom -work xpm -93 \
"D:/Xilinx/Vivado/2017.3/data/ip/xpm/xpm_VCOMP.vhd" \

vlog -work xil_defaultlib  -v2k5 \
"../../../../detect_lfst_kintex.srcs/sources_1/ip/altddio_out_clk_ethernet_module/altddio_out_clk_ethernet_module_selectio_wiz.v" \
"../../../../detect_lfst_kintex.srcs/sources_1/ip/altddio_out_clk_ethernet_module/altddio_out_clk_ethernet_module.v" \

vlog -work xil_defaultlib \
"glbl.v"

