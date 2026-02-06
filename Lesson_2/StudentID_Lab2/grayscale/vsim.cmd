vlog -sv grayscale.v grayscale_tb.v
vsim -voptargs=+acc grayscale_tb
add wave -r *
run -all
