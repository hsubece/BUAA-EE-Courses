----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date:    17:06:08 02/27/2017 
-- Design Name: 
-- Module Name:    LED_module - Behavioral 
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

entity LED_module is
    Port ( CLK 		: in  STD_LOGIC;
           RESET 		: in  STD_LOGIC;
           LEDs	 	: out  STD_LOGIC_VECTOR (3 downto 0));
end LED_module;

architecture Behavioral of LED_module is

signal cnt			:STD_LOGIC_VECTOR(23 downto 0);
signal LED_Reg		:STD_LOGIC_VECTOR(3 downto 0);

begin

 process(CLK,RESET)
 begin
     if(RESET = '0')then
         cnt <=(others =>'0');
         LED_Reg <="0001";
     elsif(rising_edge(CLK))then
         if(cnt = X"FFFFFF")then
             cnt <= (others => '0');
             LED_Reg <= LED_Reg(2 downto 0) & LED_Reg(3);
         else
             cnt <= cnt + '1';
         end if;
     end if;
 end process;
 
 LEDs <= LED_Reg;

end Behavioral;

