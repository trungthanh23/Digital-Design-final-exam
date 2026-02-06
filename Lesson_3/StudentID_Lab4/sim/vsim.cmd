vlog -sv ../src/error_diffusion.v error_diffusion_tb.v +define+tb1
#vlog -sv ../src/error_diffusion.v error_diffusion_tb.v +define+tb2
#vlog -sv ../src/error_diffusion.v error_diffusion_tb.v +define+tb3
#vlog -sv ../src/error_diffusion.v error_diffusion_tb.v +define+tb4
vsim -voptargs=+acc tb
add wave -r *
run -all
