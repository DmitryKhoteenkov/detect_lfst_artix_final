onbreak {quit -force}
onerror {quit -force}

asim -t 1ps +access +r +m+CRC_16_CCITT_module -L xil_defaultlib -L xpm -L blk_mem_gen_v8_4_0 -L unisims_ver -L unimacro_ver -L secureip -O5 xil_defaultlib.CRC_16_CCITT_module xil_defaultlib.glbl

do {wave.do}

view wave
view structure

do {CRC_16_CCITT_module.udo}

run -all

endsim

quit -force
