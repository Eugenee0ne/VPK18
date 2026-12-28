module filter_regs_wrapper #(
    parameter logic [31:0] VERSION = 32'h0001_0000
) (
    input wire clk, rst,
    avalon_mm_intf.agent avalon,

    output wire soft_reset, start,
    output wire [15:0] img_width, img_height,
    output wire [9:0] block_size,
    output wire signed [7:0] coeff0, coeff1, coeff2,
    output wire signed [7:0] coeff3, coeff4, coeff5,
    output wire signed [7:0] coeff6, coeff7, coeff8,

    input wire ready, busy, done, in_valid, out_valid, frame_done,
    input wire fifo_full, fifo_empty,
    input wire [9:0] in_count, out_count,
    // Sticky flags supplied by the controller.
    input wire ram_overflow, fifo_underflow, fifo_overflow,
    input wire start_error, config_error,

    output wire [7:0] ram_wdata,
    output logic data_in_write,
    output wire ram_we,
    // FIFO head must be available before the read (show-ahead or prefetch).
    input wire [7:0] fifo_head,
    output wire data_out_read, fifo_rden
);
    filter_regs_pkg::filter_regs__in_t hwif_in;
    filter_regs_pkg::filter_regs__out_t hwif_out;

    filter_regs regs (
        .clk        (clk), 
        .rst(rst), 
        .avalon(avalon),
        .hwif_in(hwif_in), 
        .hwif_out(hwif_out)
    );

    assign hwif_in.VERSION.version_id.next = VERSION;
    assign hwif_in.STATUS.READY.next = ready;
    assign hwif_in.STATUS.BUSY.next = busy;
    assign hwif_in.STATUS.DONE.next = done;
    assign hwif_in.STATUS.IN_VALID.next = in_valid;
    assign hwif_in.STATUS.OUT_VALID.next = out_valid;
    assign hwif_in.STATUS.FIFO_FULL.next = fifo_full;
    assign hwif_in.STATUS.FIFO_EMPTY.next = fifo_empty;
    assign hwif_in.STATUS.FRAME_DONE.next = frame_done;
    assign hwif_in.ERROR.RAM_OVERFLOW.next = ram_overflow;
    assign hwif_in.ERROR.FIFO_UNDERFLOW.next = fifo_underflow;
    assign hwif_in.ERROR.FIFO_OVERFLOW.next = fifo_overflow;
    assign hwif_in.ERROR.START_ERROR.next = start_error;
    assign hwif_in.ERROR.CONFIG_ERROR.next = config_error;
    assign hwif_in.IN_COUNT.count.next = in_count;
    assign hwif_in.OUT_COUNT.count.next = out_count;

    assign soft_reset = hwif_out.RESET.hold.value;
    assign start = hwif_out.START.go.value;
    assign img_width = hwif_out.IMG_WIDTH.width_px.value;
    assign img_height = hwif_out.IMG_HEIGHT.height_px.value;
    assign block_size = hwif_out.BLOCK_SIZE.count.value;
    assign coeff0 = hwif_out.COEFF0.weight.value;
    assign coeff1 = hwif_out.COEFF1.weight.value;
    assign coeff2 = hwif_out.COEFF2.weight.value;
    assign coeff3 = hwif_out.COEFF3.weight.value;
    assign coeff4 = hwif_out.COEFF4.weight.value;
    assign coeff5 = hwif_out.COEFF5.weight.value;
    assign coeff6 = hwif_out.COEFF6.weight.value;
    assign coeff7 = hwif_out.COEFF7.weight.value;
    assign coeff8 = hwif_out.COEFF8.weight.value;

    // swmod precedes the updated DATA_IN value by one rising edge.
    always_ff @(posedge clk)
        data_in_write <= !rst && !soft_reset && hwif_out.DATA_IN.pixel.swmod;

    assign ram_wdata = hwif_out.DATA_IN.pixel.value;
    assign ram_we = data_in_write && ready && !rst && !soft_reset &&
                    (in_count < block_size) && (in_count < 1000);

    wire can_read = !rst && !soft_reset && out_valid && !fifo_empty;
    assign hwif_in.DATA_OUT.pixel.next = can_read ? fifo_head : 8'd0;

    assign data_out_read = hwif_out.DATA_OUT.pixel.swacc;
    
    assign fifo_rden = data_out_read && can_read;
endmodule
