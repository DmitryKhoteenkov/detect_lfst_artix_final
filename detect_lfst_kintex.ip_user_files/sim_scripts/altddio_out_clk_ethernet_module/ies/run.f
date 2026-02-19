-makelib ies_lib/xil_defaultlib -sv \
  "D:/Xilinx/Vivado/2017.3/data/ip/xpm/xpm_cdc/hdl/xpm_cdc.sv" \
  "D:/Xilinx/Vivado/2017.3/data/ip/xpm/xpm_memory/hdl/xpm_memory.sv" \
-endlib
-makelib ies_lib/xpm \
  "D:/Xilinx/Vivado/2017.3/data/ip/xpm/xpm_VCOMP.vhd" \
-endlib
-makelib ies_lib/xil_defaultlib \
  "../../../../detect_lfst_kintex.srcs/sources_1/ip/altddio_out_clk_ethernet_module/altddio_out_clk_ethernet_module_selectio_wiz.v" \
  "../../../../detect_lfst_kintex.srcs/sources_1/ip/altddio_out_clk_ethernet_module/altddio_out_clk_ethernet_module.v" \
-endlib
-makelib ies_lib/xil_defaultlib \
  glbl.v
-endlib

