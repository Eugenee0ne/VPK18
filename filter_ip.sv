module filter_ip #(
    parameter FIFO_DEPTH = 256
)(
    input wire clk, rst,
    avalon_mm_intf.agent avalon,
    output wire irq
);
    wire soft_reset, start, ready, busy, done, in_valid, out_valid, frame_done;
    wire ram_overflow, fifo_underflow, fifo_overflow, start_error, config_error;
    wire data_in_write, ram_we, data_out_read, fifo_rden;
    wire [15:0] img_width, img_height;
    wire [9:0] block_size, in_count, out_count, ram_waddr, ram_raddr;
    wire signed [7:0] coeff0, coeff1, coeff2, coeff3, coeff4, coeff5, coeff6, coeff7, coeff8;
    wire [7:0] ram_wdata, pixel_out;
    wire ram_re, rst_core, reg_en, fifo1_wren, fifo1_rden, fifo2_wren, fifo2_rden;
    wire window_valid, result_valid, out_wren;

    wire [7:0] ram_q, fifo_head;
    wire fifo_empty, fifo_full;
    RAM input_ram(
        .clk(clk), .wren(ram_we), .rden(ram_re),
        .addr_a(ram_waddr), .data_a(ram_wdata),
        .addr_b(ram_raddr), .q_b(ram_q)
    );
    output_fifo output_fifo(
        .clk(clk), .rst(rst_core), .wren(out_wren), .rden(fifo_rden),
        .data(pixel_out), .q(fifo_head), .full(fifo_full), .empty(fifo_empty)
    );
    filter_regs_wrapper registers(.*);
    filter_control #(.FIFO_DEPTH(FIFO_DEPTH)) ctrl(.*);
    top #(.FIFO_DEPTH(FIFO_DEPTH)) core(.rst(rst_core), .data_in(ram_q ^ 8'h80), .result(),
             .fifo1_full(), .fifo1_empty(), .fifo2_full(), .fifo2_empty(), .*);

endmodule
