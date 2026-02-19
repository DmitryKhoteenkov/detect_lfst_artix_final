onbreak {quit -f}
onerror {quit -f}

vsim -t 1ps -lib xil_defaultlib crc32_module_opt

do {wave.do}

view wave
view structure
view signals

do {crc32_module.udo}

run -all

quit -force
