module output_fifo (
    input  wire       clk, rst,
    input  wire       wren, rden,
    input  wire [7:0] data,
    output wire [7:0] q,
    output wire       full, empty
);
    localparam DEPTH = 1000;
    reg [7:0] mem [0:DEPTH-1];
    reg [9:0] wr_ptr, rd_ptr, usedw;

    assign full = usedw == DEPTH;
    assign empty = usedw == 0;
    // The Avalon wrapper samples the head before asserting rden.
    assign q = empty ? 8'd0 : mem[rd_ptr];

    wire push = wren && !full;
    wire pop = rden && !empty;

    always @(posedge clk)
        if (!rst && push) mem[wr_ptr] <= data;

    always @(posedge clk or posedge rst)
        if (rst) wr_ptr <= 0;
        else if (push) wr_ptr <= (wr_ptr == DEPTH-1) ? 10'd0 : wr_ptr + 1'b1;

    always @(posedge clk or posedge rst)
        if (rst) rd_ptr <= 0;
        else if (pop) rd_ptr <= (rd_ptr == DEPTH-1) ? 10'd0 : rd_ptr + 1'b1;

    always @(posedge clk or posedge rst)
        if (rst) usedw <= 0;
        else case ({push, pop})
            2'b10: usedw <= usedw + 1'b1;
            2'b01: usedw <= usedw - 1'b1;
            default: ;
        endcase
endmodule
