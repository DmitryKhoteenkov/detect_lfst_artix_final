onbreak {quit -f}
onerror {quit -f}

vsim -t 1ps -lib xil_defaultlib subtract_module_opt

do {wave.do}

view wave
view structure
view signals

do {subtract_module.udo}

run -all

quit -force
