library verilog;
use verilog.vl_types.all;
entity fifo is
    generic(
        DATA_WIDTH      : integer := 8;
        DEPTH           : integer := 256
    );
    port(
        clk             : in     vl_logic;
        rst             : in     vl_logic;
        wren            : in     vl_logic;
        rden            : in     vl_logic;
        data            : in     vl_logic_vector;
        q               : out    vl_logic_vector;
        full            : out    vl_logic;
        empty           : out    vl_logic
    );
end fifo;
