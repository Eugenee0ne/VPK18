`timescale 1ns/1ps

module tb_filter_top;
    reg clk = 0;
    integer output_file;
    reg finished = 0;
    initial while (!finished) #5 clk = ~clk;

    reg rst = 1;
    reg stream_en = 0;
    reg signed [7:0] data_in = 1;
    reg signed [7:0] coeff [0:8];
    wire signed [19:0] result;
    reg signed [19:0] expected_result;
    integer i, cycle, errors = 0;

    localparam WIDTH = 256, HEIGHT = 256, LATENCY = 5;
    reg [7:0] image [0:WIDTH*HEIGHT-1];
    reg signed [7:0] kernel [0:8];
    reg [7:0] brightness;
    wire [7:0] pixel_out;
    reg [7:0] expected_pixel;
    localparam OUTPUT_SIZE = (WIDTH-2)*(HEIGHT-2);
    reg [7:0] reference_pixels [0:OUTPUT_SIZE-1];
    reg frame_phase = 0;
    integer sample, row, col, r, c, total, checked = 0;
    reg window_valid = 0, result_valid = 0;
    reg signed [19:0] sums [0:LATENCY];
    reg [LATENCY:0] valid_pipe = 0;
    wire [23:0] window_top = {dut.reg8_q, dut.reg7_q, dut.reg6_q} ^ (frame_phase ? 24'h808080 : 0);
    wire [23:0] window_mid = {dut.reg5_q, dut.reg4_q, dut.reg3_q} ^ (frame_phase ? 24'h808080 : 0);
    wire [23:0] window_bot = {dut.reg2_q, dut.reg1_q, dut.reg0_q} ^ (frame_phase ? 24'h808080 : 0);

    function integer pixel(input integer y, input integer x);
        pixel = image[y*WIDTH+x];
    endfunction

    // A registered FIFO output adds one clock to the line delay.
    // Hold WIDTH-1 pixels before starting reads from each FIFO.
    top #(.FIFO_DEPTH(WIDTH)) dut (
        .clk(clk), .rst(rst), .reg_en(stream_en), .data_in(data_in),
        .fifo1_wren(stream_en), .fifo1_rden(stream_en && (!frame_phase || sample >= WIDTH-1)),
        .fifo2_wren(stream_en && (!frame_phase || sample >= WIDTH)), .fifo2_rden(stream_en && (!frame_phase || sample >= 2*WIDTH-1)),
        .coeff0(coeff[0]), .coeff1(coeff[1]), .coeff2(coeff[2]),
        .coeff3(coeff[3]), .coeff4(coeff[4]), .coeff5(coeff[5]),
        .coeff6(coeff[6]), .coeff7(coeff[7]), .coeff8(coeff[8]),
        .fifo1_full(), .fifo1_empty(), .fifo2_full(), .fifo2_empty(),
        .result(result), .pixel_out(pixel_out)
    );

    initial begin
        for (i = 0; i < 9; i = i + 1)
            coeff[i] = 0;
        repeat (2) @(negedge clk);
        rst = 0;
        stream_en = 1;
        // Fill both FIFOs and all nine window registers with ones.
        repeat (12) @(negedge clk);
        // One nonzero coefficient vector: first eight sum to 36.
        for (i = 0; i < 8; i = i + 1)
            coeff[i] = i + 1;
        coeff[8] = -7;

        for (cycle = 0; cycle < 8; cycle = cycle + 1) begin
            expected_result = (cycle == 4) ? 29 : 0;
            @(posedge clk);
            #1; // Sample after registered outputs update.
            if (dut.mult8_q !== ((cycle == 0) ? -7 : 0) ||
                dut.mult8_d1 !== ((cycle == 1) ? -7 : 0) ||
                dut.mult8_d2 !== ((cycle == 2) ? -7 : 0) ||
                dut.mult8_aligned !== ((cycle == 3) ? -7 : 0) ||
                dut.sum07 !== ((cycle == 3) ? 36 : 0) ||
                result !== expected_result) begin
                errors = errors + 1;
                $display("FAIL cycle=%0d sum07=%0d datab=%0d result=%0d expected=%0d",
                         cycle, dut.sum07, dut.mult8_aligned, result, expected_result);
            end
            if (cycle < 7) @(negedge clk);
            for (i = 0; i < 9; i = i + 1)
                coeff[i] = 0;
        end
        if (errors == 0)
            $display("PASS: 3-cycle alignment and final result");
        else
            $fatal(1, "Failed on %0d cycles", errors);
        $readmemh("../input_data/pixels.hex", image);
        $readmemh("../python/expected_pixels.hex", reference_pixels);
        for (i=0; i<OUTPUT_SIZE; i=i+1)
            if (^reference_pixels[i] === 1'bx) $fatal(1,"Invalid reference pixel %d",i);
        $readmemh("../input_data/sharpen.hex", kernel);
        for (i=0; i<WIDTH*HEIGHT; i=i+1)
            if (^image[i] === 1'bx) $fatal(1,"Invalid pixel %d",i);
        for (i=0; i<9; i=i+1)
            if (^kernel[i] === 1'bx) $fatal(1,"Invalid coefficient %d",i);
        @(negedge clk);
        rst = 1;
        stream_en = 0;
        frame_phase = 1;
        for (i=0; i<9; i=i+1)
            coeff[i] = kernel[8-i];
        output_file = $fopen("rtl_pixels.hex", "w");
        if (!output_file) $fatal(1,"Cannot open rtl_pixels.hex");
        run_frame();
        $fclose(output_file);
        stream_en = 0;
        finished = 1;
    end

    task run_frame;
    begin
        for (sample = 0; sample < WIDTH*HEIGHT + LATENCY; sample = sample + 1) begin
            @(negedge clk);
            rst = 0;
            stream_en = 1;
            row = sample / WIDTH;
            col = sample % WIDTH;
            brightness = (row < HEIGHT) ? pixel(row, col) : 0;
            // Center unsigned samples. Sharpen restores the offset at the output.
            data_in = brightness ^ 8'h80;
            @(posedge clk);
            #1;
            window_valid = row >= 2 && row < HEIGHT && col >= 2;
            valid_pipe = {valid_pipe[LATENCY-1:0], window_valid};
            for (i = LATENCY; i > 0; i = i - 1)
                sums[i] = sums[i-1];
            total = 0;
            if (window_valid) begin
                // Raster order: top left uses coeff8, bottom right uses coeff0.
                for (r = 0; r < 3; r = r + 1)
                    for (c = 0; c < 3; c = c + 1)
                        total = total + pixel(row-2+r, col-2+c) * $signed(kernel[3*r+c]);
                for (c = 0; c < 3; c = c + 1)
                    if (window_top[16-8*c +: 8] !== pixel(row-2, col-2+c) ||
                        window_mid[16-8*c +: 8] !== pixel(row-1, col-2+c) ||
                        window_bot[16-8*c +: 8] !== pixel(row, col-2+c))
                        $fatal(1, "Window mismatch at row=%0d col=%0d", row, col);
            end
            sums[0] = total;
            result_valid = valid_pipe[LATENCY];
            expected_result = result_valid ? sums[LATENCY] - 128 : 'x;
            expected_pixel = 'x;
            if (result_valid) begin
                expected_pixel = reference_pixels[checked];
                if (result !== expected_result || pixel_out !== expected_pixel)
                    $fatal(1,"sample=%0d result=%0d expected=%0d pixel=%0d expected_pixel=%0d",
                           sample,result,expected_result,pixel_out,expected_pixel);
                $fwrite(output_file, "%02h ", pixel_out);
                if ((checked+1) % (WIDTH-2) == 0) $fwrite(output_file, "\n");
                checked = checked + 1;
            end
        end
        if (checked != (WIDTH-2)*(HEIGHT-2))
            $fatal(1, "Unexpected window count %0d", checked);
        $display("PASS: %0d pixel windows and results", checked);
    end
    endtask
endmodule
