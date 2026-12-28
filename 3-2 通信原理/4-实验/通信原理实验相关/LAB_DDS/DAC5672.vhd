----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date:    09:29:05 09/03/2016 
-- Design Name: 
-- Module Name:    DAC5672 - Behavioral 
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

entity DAC5672 is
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
		     DA_CLK2				: out STD_LOGIC
			  );
end DAC5672;

architecture Behavioral of DAC5672 is

begin

process(CLK,RESET)
begin
	if(RESET = '0')then
		DA_DBP1 <= (others => '0');
		DA_DBP2 <= (others => '0');
	else
		if(rising_edge(CLK))then
			DA_DBP1 <= DATA_in;
			DA_DBP2 <= DATA_in;
		end if;
	end if;
end process;

DA_CLK1 <= not CLK;
DA_CLK2 <= not CLK;
DA_GSET <= '1';
DA_MODE <= '1';
DA_SLEEP <= '0';
end Behavioral;

