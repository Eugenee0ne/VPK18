module shift_register(
    input  wire       clk,
    input  wire       rst,
    input  wire       en,

    input  wire [7:0] data,
    output reg  [7:0] q
);

always @(posedge clk or posedge rst)
begin
    if (rst)
        q <= 8'd0;
    else if (en)
        q <= data;
end

endmodule