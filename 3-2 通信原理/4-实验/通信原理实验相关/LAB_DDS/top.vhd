----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date:    22:12:01 09/02/2016 
-- Design Name: 
-- Module Name:    top - Behavioral 
-- Project Name: 
-- Target Devices: 
-- Tool versions: 
-- Description: 
--
-- Dependencies: 
--
-- Revision: 
-- Revision 0.01 - File Created
-- Additional Comments: 
--
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx primitives in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity top is
    Port ( 
			  GCLK : in  STD_LOGIC;
           FPGA_RESET : in  STD_LOGIC;
           FPGA_LEDs : out  STD_LOGIC_VECTOR (3 downto 0);
			  
			  DA_DBP1				: out STD_LOGIC_VECTOR(13 downto 0);
			  DA_DBP2				: out STD_LOGIC_VECTOR(13 downto 0);
--		     DA_WRT1				: out STD_LOGIC;
--		     DA_WRT2				: out STD_LOGIC;
		     DA_CLK1				: out STD_LOGIC;
		     DA_CLK2 				: out STD_LOGIC;
			  
			  DA_MODE				: out STD_LOGIC;
			  DA_SLEEP				: out STD_LOGIC;
			  DA_GSET				: out STD_LOGIC
			  );
end top;

architecture Behavioral of top is

component DCM_top
port
 (-- Clock in ports
  CLK_IN1           : in     std_logic;
  -- Clock out ports
  CLK_OUT1          : out    std_logic;
  -- Status and control signals
  RESET             : in     std_logic;
  LOCKED            : out    std_logic
 );
end component;

signal DCM_LOCKED	:STD_LOGIC;
signal CLK			:STD_LOGIC;

	COMPONENT signal_generate
	PORT(
		CLK : IN std_logic;
		RESET : IN std_logic;          
		DATA_out : OUT std_logic_vector(13 downto 0)
		);
	END COMPONENT;
	
signal DATA_DDS	:STD_LOGIC_VECTOR(13 downto 0);

component DAC5672 
    Port ( CLK 					: in  STD_LOGIC;
           RESET 					: in  STD_LOGIC;
			  
			  DATA_in				: in  STD_LOGIC_VECTOR(13 downto 0);
			  
           DA_GSET 				: out  STD_LOGIC;
           DA_SLEEP 				: out  STD_LOGIC;
           DA_MODE 				: out  STD_LOGIC;
			  
			  DA_DBP1				: out STD_LOGIC_VECTOR(13 downto 0);
			  DA_DBP2				: out STD_LOGIC_VECTOR(13 downto 0);
--		     DA_WRT1				: out STD_LOGIC;
--		     DA_WRT2				: out STD_LOGIC;
		     DA_CLK1 				: out STD_LOGIC;
		     DA_CLK2 				: out STD_LOGIC
			  );
end component;

	COMPONENT LED_module
	PORT(
		CLK : IN std_logic;
		RESET : IN std_logic;          
		LEDs : OUT std_logic_vector(3 downto 0)
		);
	END COMPONENT;

begin

Inst_DCM_top : DCM_top
  port map
   (-- Clock in ports
    CLK_IN1 => GCLK,
    -- Clock out ports
    CLK_OUT1 => CLK,
    -- Status and control signals
    RESET  => '0',
    LOCKED => DCM_LOCKED
	 );
	 
Inst_signal_generate: signal_generate PORT MAP(
	CLK 					=> CLK,
	RESET 				=> FPGA_RESET,
	DATA_out 			=> DATA_DDS
	);	 	

Inst_DAC5672 : DAC5672
  port map
   (CLK 				=> CLK,
    RESET 			=> FPGA_RESET,
	 
	 DATA_in			=> DATA_DDS,
			  
    DA_GSET 		=> DA_GSET,
    DA_SLEEP 		=> DA_SLEEP,
    DA_MODE 		=> DA_MODE,
			  
	 DA_DBP1			=> DA_DBP1,
	 DA_DBP2			=> DA_DBP2,
--	 DA_WRT1			=> DA_WRT1,
--	 DA_WRT2			=> DA_WRT2,
	 DA_CLK1			=> DA_CLK1,
	 DA_CLK2			=> DA_CLK2
	 );

Inst_LED_module: LED_module PORT MAP(
	CLK 				=> CLK,
	RESET 			=> FPGA_RESET,
	LEDs 				=> FPGA_LEDs
	);

end Behavioral;

