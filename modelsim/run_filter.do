exec py -3 ../python/model.py
if {[file exists work/_info] == 0} {vlib work}
vlog -sv ../fifo.sv ../shift_register.sv ../mult.sv ../add.sv ../top.sv tb_filter_top.sv
vsim -onfinish stop -voptargs=+acc work.tb_filter_top
add wave sim:/tb_filter_top/clk
foreach signal {mult8_q mult8_d1 mult8_d2 mult8_d3 sum07 mult8_aligned} {
    add wave -radix decimal sim:/tb_filter_top/dut/$signal
}
add wave -radix decimal sim:/tb_filter_top/result sim:/tb_filter_top/expected_result
add wave -divider "Pixel stream"
foreach signal {data_in row col window_valid} {
    add wave -radix decimal sim:/tb_filter_top/$signal
}
foreach line {top mid bot} {
    add wave -radix hexadecimal sim:/tb_filter_top/window_$line
}
add wave -radix decimal sim:/tb_filter_top/dut/intensity
add wave -radix unsigned sim:/tb_filter_top/brightness sim:/tb_filter_top/pixel_out sim:/tb_filter_top/expected_pixel
add wave sim:/tb_filter_top/result_valid
run -all
puts [exec py -3 ../python/export_images.py]
wave zoom range 5300ns 5600ns

