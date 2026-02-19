onbreak {quit -f}
onerror {quit -f}

vsim -t 1ps -lib xil_defaultlib sub_fp_fft_module_opt

do {wave.do}

view wave
view structure
view signals

do {sub_fp_fft_module.udo}

run -all

quit -force
