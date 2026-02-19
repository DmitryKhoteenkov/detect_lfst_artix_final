onbreak {quit -f}
onerror {quit -f}

vsim -voptargs="+acc" -t 1ps -L xil_defaultlib -L xpm -L blk_mem_gen_v8_4_0 -L unisims_ver -L unimacro_ver -L secureip -lib xil_defaultlib xil_defaultlib.CRC_16_CCITT_module xil_defaultlib.glbl

do {wave.do}

view wave
view structure
view signals

do {CRC_16_CCITT_module.udo}

run -all

quit -force
