`timescale 1ns/1ps
module tb_filter_control;
    bit clk = 0, rst = 1, finished = 0;
    initial while (!finished) #5 clk = ~clk;
    avalon_mm_intf #(.ADDR_WIDTH(5)) avalon();
    wire irq;
    filter_ip dut(.clk(clk), .rst(rst), .avalon(avalon), .irq(irq));

    always @(posedge clk) if (!dut.rst_core) begin
        if (dut.out_count !== dut.output_fifo.usedw)
            $fatal(1,"FIFO count mismatch");
        if (!dut.busy && (dut.reg_en || dut.ram_re || dut.out_wren))
            $fatal(1,"Activity during pause");
    end

    // Avalon addresses below are word offsets.
    task write_word(input integer address, value);
        begin
            avalon.address = address;
            avalon.writedata = value;
            avalon.write = 1;
            @(posedge clk);
            while (avalon.waitrequest) @(posedge clk);
            @(negedge clk);
            avalon.write = 0;
        end
    endtask
    task read_word(input integer address, output integer value);
        begin
            avalon.address = address;
            avalon.read = 1;
            @(posedge clk);
            while (avalon.waitrequest) @(posedge clk);
            @(negedge clk);
            avalon.read = 0;
            while (!avalon.readdatavalid) @(negedge clk);
            value = avalon.readdata;
        end
    endtask

    reg [7:0] pixels [0:65535], golden [0:64515], weights [0:8];
    integer i, base, size, count, value, checked, blocks, pass;
    initial begin
        repeat (1000000) @(posedge clk);
        if (!finished) $fatal(1,"Timeout");
    end
    initial begin
        $readmemh("../input_data/pixels.hex",pixels);
        $readmemh("../input_data/sharpen.hex",weights);
        $readmemh("../python/expected_pixels.hex",golden);
        avalon.read = 0;
        avalon.write = 0;
        avalon.byteenable = 15;
        repeat (3) @(negedge clk);
        rst = 0;
        write_word(5,256);
        write_word(6,256);
        for (i=0;i<9;i=i+1) write_word(12+i,weights[8-i]);
        write_word(1,0);
        write_word(7,1001);
        write_word(2,1);
        @(negedge clk);
        if (!irq || !dut.config_error || !dut.start_error || dut.busy) $fatal(1,"Bad start accepted");

        write_word(1,1);
        write_word(1,0);
        write_word(7,1);
        // Upper-byte transactions must not affect either pixel port.
        avalon.byteenable = 4'b0010;
        write_word(8,32'hAB00);
        read_word(9,value);
        if (dut.in_count !== 0 || dut.fifo_underflow || irq)
            $fatal(1,"Masked pixel access changed state");
        avalon.byteenable = 4'b0001;
        write_word(8,42);
        avalon.byteenable = 4'b1111;
        write_word(8,99);
        @(negedge clk);
        if (!dut.ram_overflow || !irq || dut.in_count!==1 || dut.input_ram.ram[0]!==42)
            $fatal(1,"RAM overflow protection");
        read_word(9,value);
        if (!dut.fifo_underflow || value!==0) $fatal(1,"Empty FIFO read");
        write_word(2,1);
        write_word(2,1);
        @(negedge clk);
        if (!dut.start_error || !dut.busy) $fatal(1,"Repeated start");
        $display("PASS: error flags and IRQ");

        // Second pass splits the frame inside the first row (zero results).
        for (pass=0;pass<2;pass=pass+1) begin
            write_word(1,1);
            write_word(1,0);
            base=0;
            checked=0;
            blocks=0;
            while (base<65536) begin
                size = 65536-base;
                if (size>1000) size=1000;
                if (pass==1 && base==0) size=1;
                if (!dut.ready || irq) $fatal(1,"Expected LOAD");
                write_word(7,size);
                for (i=0;i<size;i=i+1) write_word(8,pixels[base+i]);
                @(negedge clk);
                if (!dut.in_valid || dut.in_count!==size) $fatal(1,"Load count");
                write_word(2,1);
                @(negedge clk);
                if (!dut.busy || dut.done) $fatal(1,"Start failed");
                wait(dut.done);
                repeat (7) @(negedge clk);
                read_word(11,count);
                if (irq !== (count!=0)) $fatal(1,"IRQ mismatch");
                if (count==0 && !(pass==1 && base==0)) $fatal(1,"Missing output");
                if (base==0 || base+size==65536)
                    $display("base=%0d input=%0d output=%0d",base,size,count);
                if (base==0 && count>0) begin
                    avalon.byteenable = 4'b1100;
                    read_word(9,value);
                    if (dut.out_count !== count || !irq)
                        $fatal(1,"Masked DATA_OUT read consumed a pixel");
                end
                for (i=0;i<count;i=i+1) begin
                    avalon.byteenable = (i==0) ? 4'b0001 : 4'b1111;
                    read_word(9,value);
                    if (value!==golden[checked]) $fatal(1,"Pixel %0d got %0d expected %0d",checked,value,golden[checked]);
                    checked=checked+1;
                end
                avalon.byteenable = 4'b1111;
                base=base+size;
                blocks=blocks+1;
                repeat (4) @(negedge clk);
                if (irq || !dut.fifo_empty || dut.frame_done!==(base==65536)) $fatal(1,"Completion flags");
            end
            read_word(4,value);
            if (value!==0 || checked!=64516 || dut.ready) $fatal(1,"Final status");
            $display("PASS: %0d blocks, %0d pixels",blocks,checked);
        end
        finished=1;
    end
endmodule
