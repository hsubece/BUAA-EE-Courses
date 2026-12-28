----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date:    21:51:11 03/07/2017 
-- Design Name: 
-- Module Name:    signal_generate - Behavioral 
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

entity signal_generate is
    Port ( CLK : in  STD_LOGIC;
           RESET : in  STD_LOGIC;
           DATA_out : out  STD_LOGIC_VECTOR (13 downto 0));
end signal_generate;

architecture Behavioral of signal_generate is

COMPONENT ROM_sin
  PORT (
    clka : IN STD_LOGIC;
    addra : IN STD_LOGIC_VECTOR(4 DOWNTO 0);
    douta : OUT STD_LOGIC_VECTOR(13 DOWNTO 0)
  );
END COMPONENT;

signal ROM_ADDR					:STD_LOGIC_VECTOR(4 downto 0);
signal DATA_reg					:STD_LOGIC_VECTOR(13 downto 0);

begin

Inst_ROM_sin : ROM_sin
  PORT MAP (
    clka => CLK,
    addra => ROM_ADDR,
    douta => DATA_out
  );

process(CLK,RESET)
begin
	if(RESET = '0')then
		ROM_ADDR <= (others => '0');
	else
		if(rising_edge(CLK))then
			if(ROM_ADDR = "10011")then
				ROM_ADDR	<= (OTHERS => '0');
			ELSE
				ROM_ADDR <= ROM_ADDR + '1';
			END IF;
		end if;
	end if;
end process;

end Behavioral;

