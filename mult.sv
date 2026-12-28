module mult (
    input  wire                    clk,
    input  wire signed [7:0]       dataa,
    input  wire signed [7:0]       datab,
    output reg  signed [15:0]      q
);

    always @(posedge clk)
    begin
        q <= dataa * datab;
    end

endmodule