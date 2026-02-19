onbreak {quit -f}
onerror {quit -f}

vsim -voptargs="+acc" -t 1ps -L xil_defaultlib -L xpm -L unisims_ver -L unimacro_ver -L secureip -lib xil_defaultlib xil_defaultlib.altddio_out_clk_ethernet_module xil_defaultlib.glbl

do {wave.do}

view wave
view structure
view signals

do {altddio_out_clk_ethernet_module.udo}

run -all

quit -force
