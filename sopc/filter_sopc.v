// Verilog-2001 entry point for the legacy SOPC Builder Component Editor.
module filter_sopc (
    input  wire        clk,
    input  wire        reset,
    input  wire [4:0]  avs_address,
    input  wire        avs_read,
    input  wire        avs_write,
    input  wire [31:0] avs_writedata,
    input  wire [3:0]  avs_byteenable,
    output wire [31:0] avs_readdata,
    output wire        avs_readdatavalid,
    output wire        avs_waitrequest,
    output wire        avs_writeresponsevalid,
    output wire [1:0]  avs_response
);
    filter_sopc_bridge bridge (
        .clk(clk),
        .reset(reset),
        .address(avs_address),
        .read(avs_read),
        .write(avs_write),
        .writedata(avs_writedata),
        .byteenable(avs_byteenable),
        .readdata(avs_readdata),
        .readdatavalid(avs_readdatavalid),
        .waitrequest(avs_waitrequest),
        .writeresponsevalid(avs_writeresponsevalid),
        .response(avs_response)
    );
endmodule
