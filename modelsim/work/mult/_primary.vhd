library verilog;
use verilog.vl_types.all;
entity mult is
    port(
        clk             : in     vl_logic;
        dataa           : in     vl_logic_vector(7 downto 0);
        datab           : in     vl_logic_vector(7 downto 0);
        q               : out    vl_logic_vector(15 downto 0)
    );
end mult;
