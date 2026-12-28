exec py -3 ../python/model.py
if {![file exists work/_info]} {vlib work}
vlog -sv ../rdl/avalon_mm_intf.sv ../rdl/generate_dir/filter_regs_pkg.sv ../rdl/generate_dir/filter_regs.sv ../rdl/filter_regs_wrapper.sv
vlog -sv ../fifo.sv ../shift_register.sv ../mult.sv ../add.sv ../top.sv ../filter_control.sv ../RAM.sv ../output_fifo.sv ../filter_ip.sv tb_filter_control.sv
vsim -onfinish stop -voptargs=+acc work.tb_filter_control
add wave sim:/tb_filter_control/clk sim:/tb_filter_control/dut/ctrl/state sim:/tb_filter_control/irq
foreach signal {start ready busy done frame_done in_valid out_valid ram_re reg_en window_valid result_valid out_wren fifo_rden} {
    add wave sim:/tb_filter_control/dut/$signal
}
foreach signal {in_count out_count ram_raddr ctrl/row ctrl/col pixel_out} {
    add wave -radix unsigned sim:/tb_filter_control/dut/$signal
}
run -all
wave zoom range 19800ns 20800ns
