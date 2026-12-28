// Wire the discrete SOPC ports to the existing interface without decoding requests.
module filter_sopc_bridge (
    input wire clk, reset,
    input wire [4:0] address,
    input wire read, write,
    input wire [31:0] writedata,
    input wire [3:0] byteenable,
    output wire [31:0] readdata,
    output wire readdatavalid, waitrequest, writeresponsevalid,
    output wire [1:0] response
);
    avalon_mm_intf #(.ADDR_WIDTH(5), .DATA_WIDTH(32)) bus();
    assign bus.address = address;
    assign bus.read = read;
    assign bus.write = write;
    assign bus.writedata = writedata;
    assign bus.byteenable = byteenable;
    assign readdata = bus.readdata;
    assign readdatavalid = bus.readdatavalid;
    assign waitrequest = bus.waitrequest;
    assign writeresponsevalid = bus.writeresponsevalid;
    assign response = bus.response;

    filter_ip ip (.clk(clk), .rst(reset), .avalon(bus), .irq());
endmodule
