-- new_component.vhd

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity into_extfunc is
Port (
clk, reset: in std_logic;--
Address: in std_logic_vector(1 downto 0);--
nBE: in std_logic_vector(3 downto 0);--
chipselect,RD, WR: in std_logic;--
writedata: in std_logic_vector(31 downto 0);--
readdata: out std_logic_vector(31 downto 0);
waitrequest: out std_logic;
readdatavalid: out std_logic;
ex_writedataA,ex_writedataB: out std_logic_vector(31 downto 0);
ex_readdata: in std_logic_vector(31 downto 0);
ex_nwait, ex_rdy: in std_logic;
ex_wrstrobe, ex_rdstrobe, ex_clk, ex_reset: out std_logic
);
end entity into_extfunc;

architecture rtl of into_extfunc is

component RegD
    port ( clk, reset, en: in std_logic;
				D_in : in std_logic_vector(7 downto 0);
           Q_out : out std_logic_vector(7 downto 0) 
			 );
end component;
--
signal chstrobe, l_rdy: std_logic;
signal strobe: std_logic_vector(3 downto 0);
signal l_readdataA,l_writedataA,l_writedataB: std_logic_vector(31 downto 0);
begin
readdata <= l_readdataA;
ex_writedataA <= l_writedataA;
ex_writedataB <= l_writedataB;
ex_clk <= clk;
ex_reset <= reset;
chstrobe <= chipselect and (WR or RD);
ex_wrstrobe <= strobe(1);
ex_rdstrobe <= chipselect and RD;
waitrequest <= (not (chstrobe)) or ex_nwait;
readdatavalid <= l_rdy;

DC: process(chipselect, WR, address) 
begin
strobe <= (others => '0');    
if (chipselect = '1') and (WR = '1') then
case address is
	when "00" => strobe <= "0001";
	when "01" => strobe <= "0010";
	when others => strobe <= (others => '0');    
end case;
else  strobe <= (others => '0');    
end if;
end process;

delay: process(clk, reset, chipselect, RD) 
begin
if (reset = '1') then
l_rdy <= '0';
elsif clk = '1' and clk'event then
	if (chipselect = '1') and (RD = '1') then
		l_rdy <= ex_rdy;
	else 	l_rdy <= '0';
	end if;
end if;
end process;

regDataA0: RegD port map (clk => clk, reset => reset, en => nBE(0) and strobe(0), D_in => writedata(7 downto 0), Q_out => l_writedataA(7 downto 0));
regDataA1: RegD port map (clk => clk, reset => reset, en => nBE(1) and strobe(0), D_in => writedata(15 downto 8), Q_out => l_writedataA(15 downto 8));
regDataA2: RegD port map (clk => clk, reset => reset, en => nBE(2) and strobe(0), D_in => writedata(23 downto 16), Q_out => l_writedataA(23 downto 16));
regDataA3: RegD port map (clk => clk, reset => reset, en => nBE(3) and strobe(0), D_in => writedata(31 downto 24), Q_out => l_writedataA(31 downto 24));
regDataB0: RegD port map (clk => clk, reset => reset, en => nBE(0) and strobe(1), D_in => writedata(7 downto 0), Q_out => l_writedataB(7 downto 0));
regDataB1: RegD port map (clk => clk, reset => reset, en => nBE(1) and strobe(1), D_in => writedata(15 downto 8), Q_out => l_writedataB(15 downto 8));
regDataB2: RegD port map (clk => clk, reset => reset, en => nBE(2) and strobe(1), D_in => writedata(23 downto 16), Q_out => l_writedataB(23 downto 16));
regDataB3: RegD port map (clk => clk, reset => reset, en => nBE(3) and strobe(1), D_in => writedata(31 downto 24), Q_out => l_writedataB(31 downto 24));

regDataIn0: RegD port map (clk => clk, reset => reset, en => ex_rdy, D_in => ex_readdata(7 downto 0), Q_out => l_readdataA(7 downto 0));
regDataIn1: RegD port map (clk => clk, reset => reset, en => ex_rdy, D_in => ex_readdata(15 downto 8), Q_out => l_readdataA(15 downto 8));
regDataIn2: RegD port map (clk => clk, reset => reset, en => ex_rdy, D_in => ex_readdata(23 downto 16), Q_out => l_readdataA(23 downto 16));
regDataIn3: RegD port map (clk => clk, reset => reset, en => ex_rdy, D_in => ex_readdata(31 downto 24), Q_out => l_readdataA(31 downto 24));

end architecture rtl; -- of new_component

