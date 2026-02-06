vlog -sv arithmetic.v arithmetic_tb.v +define+ADDITION_TEST
vsim -voptargs=+acc tb
add wave -r *
run -all

