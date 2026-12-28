library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

library UNISIM;
use UNISIM.VComponents.all;


entity AD4246_module is
port(
		clk				:IN STD_LOGIC;
		reset				:IN STD_LOGIC;
		AD_P				:IN STD_LOGIC_VECTOR(6 DOWNTO 0);
		AD_N				:IN STD_LOGIC_VECTOR(6 DOWNTO 0);
		AD_DATA_O		:OUT STD_LOGIC_VECTOR(13 DOWNTO 0)
--		J_CLKP			:OUT STD_LOGIC;		
--		J_CLKN			:OUT STD_LOGIC;		
--		J_AD_P			:OUT STD_LOGIC_VECTOR(13 DOWNTO 0);		
--		J_AD_N			:OUT STD_LOGIC_VECTOR(13 DOWNTO 0)		

);
end AD4246_module;

architecture Behavioral of AD4246_module is
SIGNAL AD_D			:STD_LOGIC_VECTOR(6 DOWNTO 0);
SIGNAL AD_DDR			:STD_LOGIC_VECTOR(13 DOWNTO 0);
SIGNAL AD_DATA_I		:STD_LOGIC_VECTOR(13 DOWNTO 0);
ATTRIBUTE KEEP : STRING;
ATTRIBUTE KEEP OF AD_DATA_I 	: SIGNAL IS "TRUE";


begin
AD_DATA_O		<= AD_DATA_I;               ---------make the data from the DDR to output 

ad_ibufds_generate : for i in 6 downto 0 generate
  AD_DATA_inst : IBUFDS
   generic map (
      DIFF_TERM => FALSE, -- Differential Termination 
      IOSTANDARD => "DEFAULT")
   port map (
      O => 	AD_D(i),  -- Buffer output
      I => 	AD_P(i),  -- Diff_p buffer input (connect directly to top-level port)
      IB => AD_N(i) -- Diff_n buffer input (connect directly to top-level port)
   );
end generate ad_ibufds_generate;

ad_iddr_generate : for i in 6 downto 0 generate
   ad_iddr_inst : IDDR 
   generic map (
      DDR_CLK_EDGE => "OPPOSITE_EDGE", -- "OPPOSITE_EDGE", "SAME_EDGE" 
                                       -- or "SAME_EDGE_PIPELINED" 
      INIT_Q1 => '0', -- Initial value of Q1: '0' or '1'
      INIT_Q2 => '0', -- Initial value of Q2: '0' or '1'
      SRTYPE => "SYNC") -- Set/Reset type: "SYNC" or "ASYNC" 
   port map (
      Q1 => AD_DDR(2*i), -- 1-bit output for positive edge of clock 
      Q2 => AD_DDR(2*i+1), -- 1-bit output for negative edge of clock
      C =>	clk,   -- 1-bit clock input
      CE => '1', -- 1-bit clock enable input
      D => 	AD_D(i),   -- 1-bit DDR data input
      R => 	'0',   -- 1-bit reset
      S => 	'0'    -- 1-bit set
      );
end generate ad_iddr_generate;

PROCESS(clk,reset)
BEGIN
	IF reset = '0' THEN 
		AD_DATA_I		<=(OTHERS =>'0');
	ELSIF(RISING_EDGE(clk)) THEN 
		AD_DATA_I		<=AD_DDR;
	END IF;
END PROCESS;	

--ad_dataout_generate : for i in 13 downto 0 generate
--   OBUFDS_inst : OBUFDS   -- the data output of the AD3(dcx 2016.08.01)        
--   generic map (
--      IOSTANDARD => "DEFAULT")
--   port map (
--      O 	=> J_AD_P(i),     	-- Diff_p output (connect directly to top-level port)
--      OB =>	J_AD_N(i),   		-- Diff_n output (connect directly to top-level port)
--      I 	=> AD_DATA_I(i)      	-- Buffer input 
--   );
--end generate ad_dataout_generate;
--  
--  OBUFDS_inst1 : OBUFDS   -- the AD clk output (dcx 2016.08.01)        
--   generic map (
--      IOSTANDARD => "DEFAULT")
--   port map (
--      O 	=> J_CLKP,     	-- Diff_p output (connect directly to top-level port)
--      OB =>	J_CLKN,   		-- Diff_n output (connect directly to top-level port)
--      I 	=> clk      	-- Buffer input 
--   );


end Behavioral;

