library verilog;
use verilog.vl_types.all;
entity add is
    generic(
        WIDTH           : integer := 16
    );
    port(
        clk             : in     vl_logic;
        dataa           : in     vl_logic_vector;
        datab           : in     vl_logic_vector;
        q               : out    vl_logic_vector
    );
end add;
