----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 26.04.2021 11:12:48
-- Design Name: 
-- Module Name: miner_top - Behavioral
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
USE ieee.std_logic_arith.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity hasher_top is
Port (
    aresetn     : in std_logic;
    clk         : in std_logic;
    -- Input data
    version_i   : in std_logic_vector(31 downto 0);
    prevHash_i  : in std_logic_vector(255 downto 0);
    mrklHash_i  : in std_logic_vector(255 downto 0);
    timestamp_i : in std_logic_vector(31 downto 0);
    bits_i      : in std_logic_vector(31 downto 0);
    nonce_i     : in std_logic_vector(31 downto 0);
    -- Input Control
    valid_i     : in std_logic;
    ready_o     : in std_logic;
    -- Output Control
    ready_i     : out std_logic;
    valid_o     : out std_logic;
    -- Output data
    data_o      : out std_logic_vector(255 downto 0)
);
end miner_top;

architecture Behavioral of miner_top is

-- Little endian swapped signals                                
signal s_version_sw   : std_logic_vector(31 downto 0);
signal s_prevHash_sw  : std_logic_vector(255 downto 0);
signal s_mrklHash_sw  : std_logic_vector(255 downto 0);
signal s_timestamp_sw : std_logic_vector(31 downto 0);
signal s_bits_sw      : std_logic_vector(31 downto 0);
signal s_nonce_sw     : std_logic_vector(31 downto 0);

signal s_data_in      : std_logic_vector(1023 downto 0);
signal s_data_out_t   : std_logic_vector(1023 downto 0);
signal s_data_out_f   : std_logic_vector(255 downto 0);
signal s_data_out_f_sw: std_logic_vector(255 downto 0);

component swap_end is
generic (
    length: Integer  := 4  -- byte number
);
Port ( 
    --clk   : in std_logic;
    data_i: in std_logic_vector(length*8-1 downto 0);
    data_o: out std_logic_vector(length*8-1 downto 0)
);
end component swap_end;

component SHA256 is
generic (
    word_len : Integer  := 256;  -- actual data input len
    chunk_len: Integer  := 512;  -- sha256 works with 512 bit chunks size
    num_iter : Integer  := 1     -- ceil(word_len/chunk_len)
);
Port (
    aresetn     : in std_logic;
    clk         : in std_logic;
    -- Input data
    data_i      : in std_logic_vector(1023 downto 0);
    -- Input control
    valid_i     : in std_logic;
    ready_o     : in std_logic;
    -- Output control
    valid_o     : out std_logic;
    ready_i     : out std_logic;
    -- Output data
    data_o      : out std_logic_vector(255 downto 0)
);
end component SHA256;


signal s_ready_t: std_logic;
signal s_valid_t: std_logic;


begin

swap_end_i_version: swap_end
generic map(
    length  => 4 -- byte
)
port map(
    data_i => version_i,
    data_o => s_version_sw
);

swap_end_i_prevHash: swap_end
generic map(
    length  => 32 -- byte
)
port map(
    data_i => prevHash_i,
    data_o => s_prevHash_sw
);

swap_end_i_mrklHash: swap_end
generic map(
    length  => 32 -- byte
)
port map(
    data_i => mrklHash_i,
    data_o => s_mrklHash_sw
);

swap_end_i_timestamp: swap_end
generic map(
    length  => 4 -- byte
)
port map(
    data_i => timestamp_i,
    data_o => s_timestamp_sw
);

swap_end_i_bits: swap_end
generic map(
    length  => 4 -- byte
)
port map(
    data_i => bits_i,
    data_o => s_bits_sw
);

swap_end_i_nonce: swap_end
generic map(
    length  => 4 -- byte
)
port map(
    data_i => nonce_i,
    data_o => s_nonce_sw
);

s_data_in (1023 downto 640) <= (others =>'0');
s_data_in (639 downto 0) <= s_version_sw & 
                            s_prevHash_sw & 
                            s_mrklHash_sw & 
                            s_timestamp_sw & 
                            s_bits_sw & 
                            s_nonce_sw;

--s_data_in (1023 downto 88) <= (others =>'0');

   --s_data_in (87 downto 0) <= "0110100001100101011011000110110001101111001000000111011101101111011100100110110001100100";


SHA256_i_t: SHA256
generic map(
    word_len    => 640,
    chunk_len   => 512,
    num_iter    => 2
)
port map(
    aresetn     => aresetn,
    clk         => clk,
    data_i      => s_data_in,
    valid_i     => valid_i,
    ready_o     => ready_o,
    valid_o     => s_valid_t,
    ready_i     => s_ready_t,
    data_o      => s_data_out_t(255 downto 0)
);

SHA256_i_f: SHA256
generic map(
    word_len    => 256,
    chunk_len   => 512,
    num_iter    => 1
)
port map(
    aresetn     => aresetn,
    clk         => clk,
    data_i      => s_data_out_t,
    valid_i     => s_valid_t,
    ready_o     => s_ready_t,
    valid_o     => valid_o,
    ready_i     => ready_i,
    data_o      => s_data_out_f
);

swap_end_i_out: swap_end
generic map(
    length  => 32 -- byte
)
port map(
    data_i => s_data_out_f,
    data_o => s_data_out_f_sw
);

data_o <= s_data_out_f_sw;

end Behavioral;
