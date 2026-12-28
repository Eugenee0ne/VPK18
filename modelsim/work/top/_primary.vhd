library verilog;
use verilog.vl_types.all;
entity top is
    generic(
        FIFO_DEPTH      : integer := 256
    );
    port(
        clk             : in     vl_logic;
        rst             : in     vl_logic;
        reg_en          : in     vl_logic;
        data_in         : in     vl_logic_vector(7 downto 0);
        fifo1_wren      : in     vl_logic;
        fifo1_rden      : in     vl_logic;
        fifo2_wren      : in     vl_logic;
        fifo2_rden      : in     vl_logic;
        coeff0          : in     vl_logic_vector(7 downto 0);
        coeff1          : in     vl_logic_vector(7 downto 0);
        coeff2          : in     vl_logic_vector(7 downto 0);
        coeff3          : in     vl_logic_vector(7 downto 0);
        coeff4          : in     vl_logic_vector(7 downto 0);
        coeff5          : in     vl_logic_vector(7 downto 0);
        coeff6          : in     vl_logic_vector(7 downto 0);
        coeff7          : in     vl_logic_vector(7 downto 0);
        coeff8          : in     vl_logic_vector(7 downto 0);
        fifo1_full      : out    vl_logic;
        fifo1_empty     : out    vl_logic;
        fifo2_full      : out    vl_logic;
        fifo2_empty     : out    vl_logic;
        result          : out    vl_logic_vector(19 downto 0);
        pixel_out       : out    vl_logic_vector(7 downto 0)
    );
end top;
