onbreak {quit -f}
onerror {quit -f}

vsim -t 1ps -lib xil_defaultlib mult_fp_fft_module_opt

do {wave.do}

view wave
view structure
view signals

do {mult_fp_fft_module.udo}

run -all

quit -force
