module fifo #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH = 256
)(
    input  wire                      clk,
    input  wire                      rst,

    input  wire                      wren,
    input  wire                      rden,

    input  wire [DATA_WIDTH-1:0]     data,
    output reg  [DATA_WIDTH-1:0]     q,

    output wire                      full,
    output wire                      empty
);

localparam ADDR_WIDTH = (DEPTH > 1) ? $clog2(DEPTH) : 1;

reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

reg [ADDR_WIDTH-1:0] wr_ptr;
reg [ADDR_WIDTH-1:0] rd_ptr;

reg [ADDR_WIDTH:0] usedw;

assign empty = (usedw == 0);
assign full  = (usedw == DEPTH);

always @(posedge clk or posedge rst)
begin
    if (rst)
    begin
        wr_ptr <= 0;
        rd_ptr <= 0;
        usedw  <= 0;
        q      <= 0;
    end
    else
    begin

        // запись

        if (wren && !full)
        begin
            mem[wr_ptr] <= data;
            wr_ptr <= (wr_ptr == DEPTH-1) ? '0 : wr_ptr + 1'b1;
        end

        // чтение

        if (rden && !empty)
        begin
            q <= mem[rd_ptr];
            rd_ptr <= (rd_ptr == DEPTH-1) ? '0 : rd_ptr + 1'b1;
        end

        // подсчёт количества слов

        case ({wren && !full, rden && !empty})
            2'b10: usedw <= usedw + 1'b1;
            2'b01: usedw <= usedw - 1'b1;
            default: usedw <= usedw;
        endcase

    end
end

endmodule