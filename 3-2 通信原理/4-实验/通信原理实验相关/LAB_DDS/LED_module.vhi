
-- VHDL Instantiation Created from source file LED_module.vhd -- 22:03:00 03/07/2017
--
-- Notes: 
-- 1) This instantiation template has been automatically generated using types
-- std_logic and std_logic_vector for the ports of the instantiated module
-- 2) To use this template to instantiate this entity, cut-and-paste and then edit

	COMPONENT LED_module
	PORT(
		CLK : IN std_logic;
		RESET : IN std_logic;          
		LEDs : OUT std_logic_vector(3 downto 0)
		);
	END COMPONENT;

	Inst_LED_module: LED_module PORT MAP(
		CLK => ,
		RESET => ,
		LEDs => 
	);


