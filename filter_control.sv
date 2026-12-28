// One clock, synchronous input RAM (one cycle), show-ahead output FIFO.
// The host keeps dimensions and coefficients stable for the entire frame.
module filter_control #(
    parameter FIFO_DEPTH = 256
)(
    input wire clk, rst, soft_reset, start,
    input wire [15:0] img_width, img_height,
    input wire [9:0] block_size,
    input wire signed [7:0] coeff0, coeff1, coeff2,
    input wire signed [7:0] coeff3, coeff4, coeff5,
    input wire signed [7:0] coeff6, coeff7, coeff8,
    input wire data_in_write, ram_we, data_out_read, fifo_rden,
    input wire fifo_full, fifo_empty,
    output wire ready, busy, in_valid, out_valid,
    output logic done, frame_done,
    output logic [9:0] in_count, out_count,
    output wire [9:0] ram_waddr,
    output logic [9:0] ram_raddr,
    output wire ram_re, rst_core, reg_en,
    output wire fifo1_wren, fifo1_rden, fifo2_wren, fifo2_rden,
    output wire window_valid, result_valid, out_wren,
    output logic ram_overflow, fifo_underflow, fifo_overflow,
    output logic start_error, config_error,
    output wire irq
);
    typedef enum logic [2:0] {LOAD, PROCESS, DRAIN, UNLOAD, FINISHED} state_t;
    state_t state, next_state;
    logic [15:0] row, col;
    logic [31:0] processed;
    logic [9:0] length;
    logic ram_valid;
    logic [5:0] valid_pipe;
    // The host configures dimensions before loading a portion.
    logic [31:0] frame_size;
    always_ff @(posedge clk)
        frame_size <= img_width * img_height;
    wire signed [11:0] weight_sum = coeff0 + coeff1 + coeff2 + coeff3 +
                                    coeff4 + coeff5 + coeff6 + coeff7 + coeff8;
    wire size_ok = block_size != 0 && block_size <= 1000 &&
                   processed + block_size <= frame_size;
    wire config_ok = img_width >= 3 && img_width <= FIFO_DEPTH &&
                     img_height >= 3 && weight_sum == 1 && size_ok;
    assign rst_core = rst || soft_reset;
    wire loading = !rst_core && state == LOAD;
    assign ready = loading && (in_count == 0 || in_count < block_size) && in_count < 1000;
    assign in_valid = loading && block_size != 0 && in_count == block_size;
    wire launch = start && in_valid && config_ok && fifo_empty;
    assign busy = !rst_core && (state == PROCESS || state == DRAIN);
    assign out_valid = !rst_core && state == UNLOAD && !fifo_empty;
    wire completed = state == DRAIN && !ram_valid && valid_pipe == 0;
    wire last_frame = processed == frame_size;

    always_comb begin
        next_state = state;
        case (state)
            LOAD: if (launch) next_state = PROCESS;
            PROCESS: if (ram_raddr == length-1) next_state = DRAIN;
            DRAIN: if (completed) begin
                if (out_count != 0) next_state = UNLOAD;
                else if (last_frame) next_state = FINISHED;
                else next_state = LOAD;
            end
            UNLOAD: if (fifo_rden && out_count == 1) begin
                if (frame_done) next_state = FINISHED;
                else next_state = LOAD;
            end
            FINISHED: next_state = FINISHED;
            default: next_state = LOAD;
        endcase
    end

    always_ff @(posedge clk)
        if (rst_core) state <= LOAD;
        else state <= next_state;

    always_ff @(posedge clk)
        if (rst_core || launch) done <= 0;
        else if (completed) done <= 1;

    always_ff @(posedge clk)
        if (rst_core) frame_done <= 0;
        else if (completed && last_frame) frame_done <= 1;

    assign ram_waddr = in_count;
    always_ff @(posedge clk)
        if (rst_core || completed) in_count <= 0;
        else if (ram_we) in_count <= in_count + 1'b1;

    always_ff @(posedge clk)
        if (rst_core) length <= 0;
        else if (launch) length <= block_size;

    assign ram_re = !rst_core && state == PROCESS;
    always_ff @(posedge clk)
        if (rst_core || launch) ram_raddr <= 0;
        else if (ram_re) ram_raddr <= ram_raddr + 1'b1;

    always_ff @(posedge clk)
        ram_valid <= ram_re;

    // Only accepted pixels advance the window, including the last RAM response.
    assign reg_en = ram_valid && !rst_core;
    wire end_of_line = col == img_width-1;
    always_ff @(posedge clk)
        if (rst_core) processed <= 0;
        else if (reg_en) processed <= processed + 1'b1;

    always_ff @(posedge clk)
        if (rst_core) col <= 0;
        else if (reg_en) col <= end_of_line ? 0 : col + 1'b1;

    always_ff @(posedge clk)
        if (rst_core) row <= 0;
        else if (reg_en && end_of_line) row <= row + 1'b1;

    assign fifo1_wren = reg_en;
    assign fifo1_rden = reg_en && (row >= 1 || end_of_line);
    assign fifo2_wren = reg_en && row >= 1;
    assign fifo2_rden = reg_en && (row >= 2 || (row == 1 && end_of_line));

    // Stage 0 marks the registered window, then MULT and four ADD stages.
    always_ff @(posedge clk)
        if (rst_core) valid_pipe <= 0;
        else valid_pipe <= {valid_pipe[4:0], reg_en && row >= 2 && col >= 2};

    assign window_valid = valid_pipe[0];
    assign result_valid = valid_pipe[5];
    assign out_wren = result_valid && !fifo_full && !rst_core;
    always_ff @(posedge clk)
        if (rst_core) out_count <= 0;
        else if (out_wren) out_count <= out_count + 1'b1;
        else if (fifo_rden) out_count <= out_count - 1'b1;

    always_ff @(posedge clk)
        if (rst_core) ram_overflow <= 0;
        else if (data_in_write && loading && in_count >= block_size) ram_overflow <= 1;
    always_ff @(posedge clk)
        if (rst_core) fifo_underflow <= 0;
        else if (data_out_read && fifo_empty) fifo_underflow <= 1;
    always_ff @(posedge clk)
        if (rst_core) fifo_overflow <= 0;
        else if (result_valid && fifo_full) fifo_overflow <= 1;
    always_ff @(posedge clk)
        if (rst_core) start_error <= 0;
        else if (start && !launch) start_error <= 1;
    always_ff @(posedge clk)
        if (rst_core) config_error <= 0;
        else if ((start && !config_ok) || (data_in_write && (!loading || !size_ok)) ||
                 (data_out_read && !fifo_empty && !out_valid)) config_error <= 1;

    assign irq = !rst_core && (out_valid || ram_overflow || fifo_underflow ||
                               fifo_overflow || start_error || config_error);
endmodule
