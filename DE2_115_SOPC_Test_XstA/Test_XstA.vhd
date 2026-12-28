-- Copyright (C) 1991-2011 Altera Corporation
-- Your use of Altera Corporation's design tools, logic functions 
-- and other software and tools, and its AMPP partner logic 
-- functions, and any output files from any of the foregoing 
-- (including device programming or simulation files), and any 
-- associated documentation or information are expressly subject 
-- to the terms and conditions of the Altera Program License 
-- Subscription Agreement, Altera MegaCore Function License 
-- Agreement, or other applicable license agreement, including, 
-- without limitation, that your use is for the sole purpose of 
-- programming logic devices manufactured by Altera and sold by 
-- Altera or its authorized distributors.  Please refer to the 
-- applicable agreement for further details.

-- PROGRAM		"Quartus II"
-- VERSION		"Version 11.0 Build 208 07/03/2011 Service Pack 1 SJ Full Version"
-- CREATED		"Sun Dec 17 18:09:21 2023"

LIBRARY ieee;
USE ieee.std_logic_1164.all; 

LIBRARY work;

ENTITY Test_XstA IS 
	PORT
	(
		clk :  IN  STD_LOGIC;
		reset :  IN  STD_LOGIC;
		clk_enable :  IN  STD_LOGIC;
		Start :  IN  STD_LOGIC;
		A :  IN  STD_LOGIC_VECTOR(31 DOWNTO 0);
		X :  IN  STD_LOGIC_VECTOR(31 DOWNTO 0);
		ce_out :  OUT  STD_LOGIC;
		rdy :  OUT  STD_LOGIC;
		Y1 :  OUT  STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
END Test_XstA;

ARCHITECTURE bdf_type OF Test_XstA IS 

COMPONENT hdl_dut
	PORT(clk : IN STD_LOGIC;
		 reset : IN STD_LOGIC;
		 clk_enable : IN STD_LOGIC;
		 A : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 X : IN STD_LOGIC_VECTOR(31 DOWNTO 0);
		 ce_out : OUT STD_LOGIC;
		 Y1 : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
	);
END COMPONENT;

COMPONENT cu_delay
GENERIC (CNTDLY : INTEGER
			);
	PORT(reset : IN STD_LOGIC;
		 clk : IN STD_LOGIC;
		 data : IN STD_LOGIC;
		 rd : IN STD_LOGIC;
		 rdy : OUT STD_LOGIC
	);
END COMPONENT;

SIGNAL	SYNTHESIZED_WIRE_0 :  STD_LOGIC;


BEGIN 



b2v_inst : hdl_dut
PORT MAP(clk => clk,
		 reset => reset,
		 clk_enable => clk_enable,
		 A => A,
		 X => X,
		 ce_out => ce_out,
		 Y1 => Y1);


b2v_inst1 : cu_delay
GENERIC MAP(CNTDLY => 60
			)
PORT MAP(reset => reset,
		 clk => clk,
		 data => Start,
		 rd => SYNTHESIZED_WIRE_0,
		 rdy => rdy);


SYNTHESIZED_WIRE_0 <= NOT(Start);



END bdf_type;