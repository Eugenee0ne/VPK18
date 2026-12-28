module add #(
    parameter WIDTH = 16
)(
    input  wire                    clk,
    input  wire signed [WIDTH-1:0] dataa,
    input  wire signed [WIDTH-1:0] datab,
    output reg  signed [WIDTH:0]   q
);

    always @(posedge clk)
    begin
        q <= {dataa[WIDTH-1], dataa}
           + {datab[WIDTH-1], datab};
    end

endmodule