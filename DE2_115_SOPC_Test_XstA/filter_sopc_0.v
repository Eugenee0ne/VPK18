// filter_sopc_0.v

// This file was auto-generated as part of a SOPC Builder generate operation.
// If you edit it your changes will probably be lost.

`timescale 1 ps / 1 ps
module filter_sopc_0 (
		input  wire [4:0]  avs_address,            //   avalon_slave_0.address
		input  wire        avs_read,               //                 .read
		input  wire        avs_write,              //                 .write
		input  wire [31:0] avs_writedata,          //                 .writedata
		input  wire [3:0]  avs_byteenable,         //                 .byteenable
		output wire [31:0] avs_readdata,           //                 .readdata
		output wire        avs_readdatavalid,      //                 .readdatavalid
		output wire        avs_waitrequest,        //                 .waitrequest
		input  wire        clk,                    //       clock_sink.clk
		input  wire        reset,                  // clock_sink_reset.reset
		output wire        avs_writeresponsevalid, //      conduit_end.export
		output wire [1:0]  avs_response            //                 .export
	);

	filter_sopc filter_sopc_0 (
		.avs_address            (avs_address),            //   avalon_slave_0.address
		.avs_read               (avs_read),               //                 .read
		.avs_write              (avs_write),              //                 .write
		.avs_writedata          (avs_writedata),          //                 .writedata
		.avs_byteenable         (avs_byteenable),         //                 .byteenable
		.avs_readdata           (avs_readdata),           //                 .readdata
		.avs_readdatavalid      (avs_readdatavalid),      //                 .readdatavalid
		.avs_waitrequest        (avs_waitrequest),        //                 .waitrequest
		.clk                    (clk),                    //       clock_sink.clk
		.reset                  (reset),                  // clock_sink_reset.reset
		.avs_writeresponsevalid (avs_writeresponsevalid), //      conduit_end.export
		.avs_response           (avs_response)            //                 .export
	);

endmodule
