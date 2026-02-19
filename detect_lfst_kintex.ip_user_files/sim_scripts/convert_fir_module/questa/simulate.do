onbreak {quit -f}
onerror {quit -f}

vsim -t 1ps -lib xil_defaultlib convert_fir_module_opt

do {wave.do}

view wave
view structure
view signals

do {convert_fir_module.udo}

run -all

quit -force
