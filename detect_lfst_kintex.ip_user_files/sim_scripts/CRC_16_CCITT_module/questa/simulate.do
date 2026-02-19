onbreak {quit -f}
onerror {quit -f}

vsim -t 1ps -lib xil_defaultlib CRC_16_CCITT_module_opt

do {wave.do}

view wave
view structure
view signals

do {CRC_16_CCITT_module.udo}

run -all

quit -force
