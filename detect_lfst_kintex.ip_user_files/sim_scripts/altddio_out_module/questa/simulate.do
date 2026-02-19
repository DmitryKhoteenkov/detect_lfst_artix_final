onbreak {quit -f}
onerror {quit -f}

vsim -t 1ps -lib xil_defaultlib altddio_out_module_opt

do {wave.do}

view wave
view structure
view signals

do {altddio_out_module.udo}

run -all

quit -force
