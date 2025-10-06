----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 26.04.2021 12:04:56
-- Design Name: 
-- Module Name: swap_end - Behavioral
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity swap_enda is
generic (
    length: Integer  := 4  -- byte numbers
);
Port ( 
    data_i: in std_logic_vector(length*8-1 downto 0);
    data_o: out std_logic_vector(length*8-1 downto 0)
);
end swap_end;

architecture Behavioral of swap_end is

begin

gen: for i in 1 to length generate
    data_o(length*8 - i*8 + 7 downto length*8 - i*8) <= data_i(i*8 - 1 downto i*8 - 8);
end generate gen;


end Behavioral;
