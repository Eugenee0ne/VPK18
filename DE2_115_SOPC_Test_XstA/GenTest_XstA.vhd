
LIBRARY ieee;                                               
USE ieee.std_logic_1164.all;  
use ieee.std_logic_arith.all;
use ieee.std_logic_unsigned.all;                               

ENTITY GenTest_XstA IS
port(
	reset   : in STD_LOGIC:='1';
	clk	: in STD_LOGIC:='1';
	OutCNT: out std_logic_vector(2 downto 0);
	OutA, OutX, 
	OutY	: out std_logic_vector(31 downto 0);
	OutRDY, OutStart, strobe  : out std_logic
); 
END GenTest_XstA;
ARCHITECTURE GenTest_XstA_arch OF GenTest_XstA IS
-- constants          
constant numberw : natural := 8;
type rom_typeFloat is array (natural range <>) of std_logic_vector(31 downto 0);   
constant Test_vectorA : rom_typeFloat (0 to numberw-1) := ( 
X"3F000000", X"3FA66666", X"40000000", X"3FC00000", X"40133333", X"3F800000",  X"3FD9999A", X"3E99999A");                                    
constant Test_vectorX : rom_typeFloat (0 to numberw-1) := ( 
X"3C23D70A", X"401CCCCD", X"41373B64", X"41C48937", X"4173EB85", X"4204EC8B", X"41B5AE14", X"4008624E");                                                                                                        
-- signals                                                   
SIGNAL A : STD_LOGIC_VECTOR(31 DOWNTO 0) :=X"3f800000";
SIGNAL ce_out : STD_LOGIC;
--SIGNAL clk : STD_LOGIC :='1';
SIGNAL clk_enable : STD_LOGIC :='1';
--SIGNAL reset : STD_LOGIC :='1';
SIGNAL X : STD_LOGIC_VECTOR(31 DOWNTO 0):=X"3f800000";
SIGNAL Y1 : STD_LOGIC_VECTOR(31 DOWNTO 0);
SIGNAL clock : STD_LOGIC :='1';
SIGNAL rdy : STD_LOGIC;
SIGNAL Start : STD_LOGIC;
SIGNAL e_start : STD_LOGIC:='0';
SIGNAL lcnt  : UNSIGNED(2 DOWNTO 0):= (others => '0');

COMPONENT Test_XstA
	PORT (
	A : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
	ce_out : OUT STD_LOGIC;
	clk : IN STD_LOGIC;
	clk_enable : IN STD_LOGIC;
	rdy : OUT STD_LOGIC;
	reset : IN STD_LOGIC;
	Start : IN STD_LOGIC;
	X : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
	Y1 : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
END COMPONENT;
BEGIN
--reset <= '0' after 25 ns;
--clk <= not clk after 10 ns;
clock <= not clk after 1 ns;
OutRDY <= rdy;
OutStart <=Start;
OutCNT <= conv_std_logic_vector(lcnt, 3);
OutA <= A;
OutX <= X;
OutY <= Y1;
	i1 : Test_XstA
	PORT MAP (
-- list connections between master ports and signals
	A => A,
	ce_out => ce_out,
	clk => clk,
	clk_enable => clk_enable,
	rdy => rdy,
	reset => reset,
	Start => Start,
	X => X,
	Y1 => Y1
	);
	
ialways : PROCESS                                              
-- optional sensitivity list                                  
        (clock, reset, rdy, e_start, lcnt)                                                 
-- variable declarations            
variable k : std_logic_vector(2 downto 0);                          
BEGIN                                                         
        -- code executes for every event on sensitivity list  

		        if (Reset = '1') then
			         lcnt <= (others => '0');
			         e_start <= '1';
						k:=(others =>'0');
						strobe <= '0';
								  
		        else
					  if (clock'event and clock = '1') then
						 if e_start = '1' then
			            Start <= '1';
			            e_start <= '0';
			         else 
			            Start <= '0';
			           if (rdy = '1') then 
								
								  lcnt <= lcnt + 1;
								  k:= conv_std_logic_vector(lcnt,3); 
								  if (k = "111") then
									strobe <= '1';
									else 
									strobe <= '0';
								  end if;
								  e_start <= '1'; 
								 end if;
		     			  end if;
		     		  end if;
		       X <= Test_vectorX(conv_integer(lcnt));
			    A <= Test_vectorA(conv_integer(lcnt)); 
    	       end if;  
			   
--WAIT;                                                        
END PROCESS ialways;  
                                        
END GenTest_XstA_arch;
