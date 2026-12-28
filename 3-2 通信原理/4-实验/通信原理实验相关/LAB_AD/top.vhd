----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 2016/08/27 20:16:53
-- Design Name: 
-- Module Name: top - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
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
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity top is
    Port ( GCLK                  : in STD_LOGIC;
           FPGA_RESET            : in STD_LOGIC;
           FPGA_LEDs            	: out STD_LOGIC_VECTOR(3 downto 0);
           
           AD_RESET              : out STD_LOGIC;
           AD_SEN                : out STD_LOGIC;
           AD_SCLK               : out STD_LOGIC;
           AD_CTRL               : out STD_LOGIC_VECTOR(2 downto 0);
                   
           AD_DA_P               : in STD_LOGIC_VECTOR(6 downto 0);
           AD_DA_N               : in STD_LOGIC_VECTOR(6 downto 0);
           AD_DB_P               : in STD_LOGIC_VECTOR(6 downto 0);
           AD_DB_N               : in STD_LOGIC_VECTOR(6 downto 0);
                   
           AD_CLKOUTP            : in STD_LOGIC;
           AD_CLKOUTM            : in STD_LOGIC;
           FPGA_AD_CLK_P         : out STD_LOGIC;
           FPGA_AD_CLK_M         : out STD_LOGIC                   
           );
end top;

architecture Behavioral of top is

component ADS4246 is
port(
	CLK				    		: IN std_logic;
	rst 							: IN std_logic;
	
	AD_CLK_P 					: IN std_logic;
	AD_CLK_M 					: IN std_logic;
    AD_CLK              	: OUT std_logic;
    
    F_AD_RESET					:out std_logic;
	F_AD_CTRL1					:out std_logic;
	F_AD_CTRL2					:out std_logic;
	F_AD_CTRL3					:out std_logic;
	F_AD_SEN						:out std_logic;
	F_AD_SCLK					:out std_logic;
	
	AD_DA_P			     		: IN std_logic_vector(6 downto 0);
	AD_DA_N			     		: IN std_logic_vector(6 downto 0);
	AD_DB_P			     		: IN std_logic_vector(6 downto 0);
    AD_DB_N             	: IN std_logic_vector(6 downto 0);

	F_AD_CLKP					:OUT STD_LOGIC;      ---------FPGA give the AD clk (dcx 2016.07.28)
	F_AD_CLKN					:OUT STD_LOGIC;		---------FPGA give the AD clk (dcx 2016.07.28)
	
	AD_DA							:OUT STD_LOGIC_VECTOR(13 downto 0);
	AD_DB							:OUT STD_LOGIC_VECTOR(13 downto 0)

);
end component;

signal AD_CLK           :STD_LOGIC;
signal AD_DA,AD_DB      :STD_LOGIC_VECTOR(13 downto 0);

component DCM_top
port
 (-- Clock in ports
  clk_in1           : in     std_logic;
  -- Clock out ports
  clk_out1          : out    std_logic;
  -- Status and control signals
  reset             : in     std_logic;
  locked            : out    std_logic
 );
end component;

signal CLK          		:STD_LOGIC;
signal DCM_top_LOCKED  	:STD_LOGIC;

	COMPONENT LED_module
	PORT(
		CLK 				: IN std_logic;
		RESET 			: IN std_logic;          
		LEDs 				: OUT std_logic_vector(3 downto 0)
		);
	END COMPONENT;

begin

Inst_ADS4246_module: ADS4246
port map(
	CLK				    	=> CLK,
	rst 						=> FPGA_RESET,
	
	AD_CLK_P 				=>AD_CLKOUTP,
	AD_CLK_M 				=>AD_CLKOUTM,

    F_AD_RESET				=>AD_RESET,
	F_AD_CTRL1				=>AD_CTRL(0),
	F_AD_CTRL2				=>AD_CTRL(1),
	F_AD_CTRL3				=>AD_CTRL(2),
	F_AD_SEN					=>AD_SEN,
	F_AD_SCLK				=>AD_SCLK,
	
	AD_DA_P			   	=>AD_DA_P,
	AD_DA_N			   	=>AD_DA_N,
	AD_DB_P			    	=>AD_DB_P,
    AD_DB_N             =>AD_DB_N,

	F_AD_CLKP				=>FPGA_AD_CLK_P,      ---------FPGA give the AD clk (dcx 2016.07.28)
	F_AD_CLKN				=>FPGA_AD_CLK_M,   	  ---------FPGA give the AD clk (dcx 2016.07.28)
	
	AD_DA						=>AD_DA,
	AD_DB						=>AD_DB

);

Inst_LED_module: LED_module PORT MAP(
	CLK 						=> CLK,
	RESET 					=> FPGA_RESET,
	LEDs 						=> FPGA_LEDs
	);

Inst_DCM_top : DCM_top
   port map ( 

   -- Clock in ports
   clk_in1 => GCLK,
  -- Clock out ports  
   clk_out1 => CLK,
  -- Status and control signals                
   reset => '0',
   locked => DCM_top_LOCKED            
 );

end Behavioral;
