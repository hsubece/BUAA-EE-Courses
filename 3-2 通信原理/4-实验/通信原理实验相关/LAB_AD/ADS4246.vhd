----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date:    17:31:01 08/26/2016 
-- Design Name: 
-- Module Name:    AD - Behavioral 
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
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

library UNISIM;
use UNISIM.VComponents.all;

-- Uncomment the following library declaration if instantiating
-- any Xilinx primitives in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity ADS4246 is
port(
	CLK				: IN std_logic;
	rst 				: IN std_logic;
	
	AD_CLK_P 			: IN std_logic;
	AD_CLK_M 			: IN std_logic;
   AD_CLK              :OUT STD_LOGIC;
   F_AD_RESET			:out std_logic;
	F_AD_CTRL1			:out std_logic;
	F_AD_CTRL2			:out std_logic;
	F_AD_CTRL3			:out std_logic;
	F_AD_SEN			:out std_logic;
	F_AD_SCLK			:out std_logic;
	
	AD_DA_P			: IN std_logic_vector(6 downto 0);
	AD_DA_N			: IN std_logic_vector(6 downto 0);
	AD_DB_P			: IN std_logic_vector(6 downto 0);
   AD_DB_N            : IN std_logic_vector(6 downto 0);

	F_AD_CLKP			:OUT STD_LOGIC;      ---------FPGA give the AD clk (dcx 2016.07.28)
	F_AD_CLKN			:OUT STD_LOGIC;		---------FPGA give the AD clk (dcx 2016.07.28)
	
	AD_DA				:OUT STD_LOGIC_VECTOR(13 downto 0);
	AD_DB				:OUT STD_LOGIC_VECTOR(13 downto 0)

);
end ADS4246;

architecture Behavioral of ADS4246 is
-----------------------------AD_module---------------------------------------------------(mcy 2016.08.19)
signal AD_CLK1           :STD_LOGIC;
COMPONENT AD4246_module
PORT(
	clk 				: IN std_logic;
	reset 			    : IN std_logic;
	AD_P 				: IN std_logic_vector(6 downto 0);
	AD_N 				: IN std_logic_vector(6 downto 0);
	AD_DATA_O		    : OUT STD_LOGIC_VECTOR(13 DOWNTO 0)
	);
END COMPONENT;

component DCM_AD
port
 (-- Clock in ports
  clk_in1_p         : in     std_logic;
  clk_in1_n         : in     std_logic;
  -- Clock out ports
  clk_out1          : out    std_logic;
  -- Status and control signals
  reset             : in     std_logic;
  locked            : out    std_logic
 );
END COMPONENT; 
signal AD_LOCKED    : STD_LOGIC;

begin
-----------------------------------------------------------------------------------
---------------------the four group AD data ---------------------------------------------(dcx 2016.08.02)
-----------------------------------------------------------------------------------
Inst_AD4246_DA: AD4246_module PORT MAP(							-----------group1 AD data(dcx 2016.08.02)
	clk 					=> AD_CLK1,
	reset				 	=> rst,
	AD_P 					=> AD_DA_P,
	AD_N 					=> AD_DA_N,
	AD_DATA_O			    => AD_DA
);

Inst_AD4246_DB: AD4246_module PORT MAP(							-----------group1 AD data(dcx 2016.08.02)
	clk 					=> AD_CLK1,
	reset				 	=> rst,
	AD_P 					=> AD_DB_P,
	AD_N 					=> AD_DB_N,
	AD_DATA_O			    => AD_DB
);

-----------------------------------------------------------------------------------
---------------------the four AD clk  ---------------------------------------------(dcx 2016.08.02)
-----------------------------------------------------------------------------------
Inst_DCM_AD : DCM_AD
   port map ( 

   -- Clock in ports
   clk_in1_p => AD_CLK_P,
   clk_in1_n => AD_CLK_M,
  -- Clock out ports  
   clk_out1 => AD_CLK1,
  -- Status and control signals                
   reset => '0',
   locked => AD_LOCKED            
 );

F_AD_RESET			<= '1';
F_AD_CTRL1			<= '0';
F_AD_CTRL2			<= '0';
F_AD_CTRL3			<= '0';
F_AD_SEN			<= '1';
F_AD_SCLK			<= '0';

AD_CLK <=AD_CLK1;
F_AD1_inst : OBUFDS						-----------FPGA give the clk to AD ,and the clk is 100M(dcx 2016.07.28)
generic map (
	IOSTANDARD => "DEFAULT")
port map (
	O => 	F_AD_CLKP,     -- Diff_p output (connect directly to top-level port)
	OB =>     F_AD_CLKN,   	-- Diff_n output (connect directly to top-level port)
	I => 	clk     			-- Buffer input 
);


end Behavioral;

