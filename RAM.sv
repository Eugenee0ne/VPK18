// Adapted from memory_module in lab8.docx. Runtime-loaded input pixels.
module RAM (
    input  wire       clk,
    input  wire       wren,
    input  wire       rden,
    input  wire [9:0] addr_a,
    input  wire [7:0] data_a,
    input  wire [9:0] addr_b,
    output reg  [7:0] q_b
);
    reg [7:0] ram [0:999];

    always @(posedge clk)
        if (wren && addr_a < 10'd1000)
            ram[addr_a] <= data_a;

    always @(posedge clk)
        if (rden && addr_b < 10'd1000)
            q_b <= ram[addr_b];
endmodule
