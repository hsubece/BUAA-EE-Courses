
-- VHDL Instantiation Created from source file signal_generate.vhd -- 21:58:24 03/07/2017
--
-- Notes: 
-- 1) This instantiation template has been automatically generated using types
-- std_logic and std_logic_vector for the ports of the instantiated module
-- 2) To use this template to instantiate this entity, cut-and-paste and then edit

	COMPONENT signal_generate
	PORT(
		CLK : IN std_logic;
		RESET : IN std_logic;          
		DATA_out : OUT std_logic_vector(13 downto 0)
		);
	END COMPONENT;

	Inst_signal_generate: signal_generate PORT MAP(
		CLK => ,
		RESET => ,
		DATA_out => 
	);


