----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/26/2021 11:09:51 PM
-- Design Name: 
-- Module Name: SHA256 - Behavioral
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
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity SHA256_S1 is
generic (
    word_len : Integer  := 640;  -- actual data input len
    chunk_len: Integer  := 512;  -- sha256 works with 512 bit chunks size
    num_iter : Integer  := 2     -- ceil(word_len/chunk_len)
);
Port (
    aresetn     : in std_logic;
    clk         : in std_logic;
    -- Input data
    data_i      : in std_logic_vector(word_len-1 downto 0); -- max input data len = 1024
    -- Input control
    valid_i     : in std_logic;
    ready_o     : in std_logic;
    -- Output control
    valid_o     : out std_logic;
    ready_i     : out std_logic;
    -- Output data
    data_o      : out std_logic_vector(255 downto 0)
);
end SHA256_S1;

architecture Behavioral of SHA256_S1 is

signal valid_in_r   : std_logic;

type hv_mem_type is array ( 0 to 7 ) of unsigned(31 downto 0);
constant hv_mem: hv_mem_type := (   x"6a09e667", x"bb67ae85", x"3c6ef372", x"a54ff53a",
                                    x"510e527f", x"9b05688c", x"1f83d9ab", x"5be0cd19");

type k_mem_type is array ( 0 to 63 ) of unsigned(31 downto 0);
constant k_mem: k_mem_type   := (   x"428a2f98", x"71374491", x"b5c0fbcf", x"e9b5dba5", 
                                    x"3956c25b", x"59f111f1", x"923f82a4", x"ab1c5ed5",
                                    x"d807aa98", x"12835b01", x"243185be", x"550c7dc3", 
                                    x"72be5d74", x"80deb1fe", x"9bdc06a7", x"c19bf174",
                                    x"e49b69c1", x"efbe4786", x"0fc19dc6", x"240ca1cc",
                                    x"2de92c6f", x"4a7484aa", x"5cb0a9dc", x"76f988da",
                                    x"983e5152", x"a831c66d", x"b00327c8", x"bf597fc7",
                                    x"c6e00bf3", x"d5a79147", x"06ca6351", x"14292967",
                                    x"27b70a85", x"2e1b2138", x"4d2c6dfc", x"53380d13", 
                                    x"650a7354", x"766a0abb", x"81c2c92e", x"92722c85",
                                    x"a2bfe8a1", x"a81a664b", x"c24b8b70", x"c76c51a3", 
                                    x"d192e819", x"d6990624", x"f40e3585", x"106aa070",
                                    x"19a4c116", x"1e376c08", x"2748774c", x"34b0bcb5", 
                                    x"391c0cb3", x"4ed8aa4a", x"5b9cca4f", x"682e6ff3",
                                    x"748f82ee", x"78a5636f", x"84c87814", x"8cc70208", 
                                    x"90befffa", x"a4506ceb", x"bef9a3f7", x"c67178f2");

signal hv_t: hv_mem_type;
                                    
-- Input vector
signal raw_in_vctr      : std_logic_vector((chunk_len*num_iter)-1 downto 0);

type in_vctr_chunk_type is array ( 0 to num_iter-1 ) of std_logic_vector(chunk_len-1 downto 0);
signal in_vctr_chunk    : in_vctr_chunk_type;

-- Input Message schedule
type in_MS_type is array ( 0 to 63 ) of unsigned(31 downto 0);
signal in_MS    :in_MS_type;

-- Internal variables
--signal s0       : unsigned(31 downto 0);
--signal s0_1     : unsigned(31 downto 0);
--signal s0_2     : unsigned(31 downto 0);
--signal s0_3     : unsigned(31 downto 0);

--signal s1       : unsigned(31 downto 0);
--signal s1_1     : unsigned(31 downto 0);
--signal s1_2     : unsigned(31 downto 0);
--signal s1_3     : unsigned(31 downto 0);

signal a        : unsigned(31 downto 0);
signal b        : unsigned(31 downto 0);
signal c        : unsigned(31 downto 0);
signal d        : unsigned(31 downto 0);
signal e        : unsigned(31 downto 0);
signal f        : unsigned(31 downto 0);
signal g        : unsigned(31 downto 0);
signal h        : unsigned(31 downto 0);

--signal UP_s0    : std_logic_vector(31 downto 0);
--signal UP_s1    : std_logic_vector(31 downto 0);
--signal ch       : std_logic_vector(31 downto 0);
--signal maj      : std_logic_vector(31 downto 0);
--signal temp1    : std_logic_vector(31 downto 0);
--signal temp2    : std_logic_vector(31 downto 0);

signal elab_idx_en : std_logic;
signal k_idx_en    : std_logic;
signal iter_idx_en : std_logic;
signal chunk_idx_en: std_logic;

signal elab_idx : integer;
signal k_idx    : integer;
signal iter_idx : integer;
signal chunk_idx: integer;

type state_type is (st0_idle, st1_samp, st2_elab, st3_comp, st4_modh, st5_outh);
signal state, next_state : state_type;

signal hv_t_init    : std_logic;
signal in_MS_init   : std_logic;
signal in_MS_update : std_logic;
signal abc_samp     : std_logic;
signal in_MS_elab   : std_logic;
signal in_MS_comp   : std_logic;
signal hv_t_mod     : std_logic;
signal hv_t_out     : std_logic;

signal error        : std_logic;

signal s_data_o     : std_logic_vector(255 downto 0);
signal s_valid_o    : std_logic;

begin

sample_valid_in:process (clk)
begin
    if (aresetn = '0') then
        valid_in_r <= '0';
    elsif (clk'event and clk = '1') then
        if (valid_i = '1') then 
            valid_in_r <= '1';
        else
            valid_in_r <= '0';
        end if;
    end if;
end process sample_valid_in;

sample_data_in:process (clk)
begin
    if (aresetn = '0') then
        raw_in_vctr <= (others => '0');
        --in_vctr_chunk <= (others => (others => '0'));
    elsif (clk'event and clk = '1') then
        if (valid_in_r = '1') then 
            raw_in_vctr((num_iter*chunk_len-1) downto (num_iter*chunk_len - word_len - 1)) <= data_i((word_len - 1) downto 0) & '1';
            raw_in_vctr( (num_iter*chunk_len - word_len - 2) downto 64 ) <= (others => '0');
            raw_in_vctr( 63 downto 0 ) <= std_logic_vector(to_unsigned(word_len,64));
--        else
--            raw_in_vctr <= (others => '0');
        end if;
    end if;
end process sample_data_in;

generatechuncks:
for g in 1 to num_iter generate
begin
    in_vctr_chunk(g-1) <=  raw_in_vctr(((2-g)*chunk_len)-1 downto ((1-g)*chunk_len)) when num_iter = 1 else
                           raw_in_vctr(((3-g)*chunk_len)-1 downto ((2-g)*chunk_len)); -- sampled with same timing as raw_in_vctr
end generate;

-- FUNCTIONAL BLOCKS CONTROLLED BY THE FSM

--sample_in_MS:process (clk)
--begin
--    if (aresetn = '0') then
--        in_MS <= (others => (others => '0'));
--    elsif (clk'event and clk = '1') then
--        if    (in_MS_init = '1') then 
--            for i in 0 to 15 loop
--               in_MS(i) <= unsigned(in_vctr_chunk(chunk_idx)(511 - i*32 downto 512 - i*32 - 32 ));
--            end loop;
--            for i in 16 to 63 loop
--               in_MS(i) <= (others => '0');
--            end loop;
            
--        elsif (in_MS_update = '1') then        
--            in_MS(elab_idx) <= in_MS(elab_idx-16) + s0 + in_MS(elab_idx-7) + s1;            
--        end if;
--    end if;
--end process sample_in_MS;

elaborate_in_MS:process (clk)
variable vs0   : unsigned(31 downto 0);
variable vs0_1 : unsigned(31 downto 0);
variable vs0_2 : unsigned(31 downto 0);
variable vs0_3 : unsigned(31 downto 0);
variable vs1   : unsigned(31 downto 0);
variable vs1_1 : unsigned(31 downto 0);
variable vs1_2 : unsigned(31 downto 0);
variable vs1_3 : unsigned(31 downto 0);
variable vin_MS: in_MS_type;
begin
    if (aresetn = '0') then
        in_MS <= (others => (others => '0'));
        
    elsif (clk'event and clk = '1') then
    
        if    (in_MS_init = '1') then 
            for i in 0 to 15 loop
               in_MS(i) <= unsigned(in_vctr_chunk(chunk_idx)(511 - i*32 downto 512 - i*32 - 32 ));
            end loop;
            for i in 16 to 63 loop
               in_MS(i) <= (others => '0');
            end loop;
        elsif (in_MS_elab = '1') then 
        
            vs0_1    := in_MS(elab_idx-15)(6 downto 0) & in_MS(elab_idx-15)(31 downto 7);
            vs0_2    := in_MS(elab_idx-15)(17 downto 0) & in_MS(elab_idx-15)(31 downto 18);
            vs0_3    := "000" & in_MS(elab_idx-15)(31 downto 3);
            vs0      := vs0_1 xor vs0_2 xor vs0_3;
            
            vs1_1    := in_MS(elab_idx-2)(16 downto 0) & in_MS(elab_idx-2)(31 downto 17);
            vs1_2    := in_MS(elab_idx-2)(18 downto 0) & in_MS(elab_idx-2)(31 downto 19);
            vs1_3    := "0000000000" & in_MS(elab_idx-2)(31 downto 10);
            vs1      := vs1_1 xor vs1_2 xor vs1_3;
            
            in_MS(elab_idx) <= in_MS(elab_idx-16) + vs0 + in_MS(elab_idx-7) + vs1;
            
        end if;
    end if;
end process elaborate_in_MS;



compression:process (clk)
variable UP_s1  : unsigned(31 downto 0);
variable ch     : unsigned(31 downto 0);
variable temp1  : unsigned(31 downto 0);
variable UP_s0  : unsigned(31 downto 0);
variable maj    : unsigned(31 downto 0);
variable temp2  : unsigned(31 downto 0);
begin
    if (aresetn = '0') then
        a       <= (others => '0');
        b       <= (others => '0');
        c       <= (others => '0');
        d       <= (others => '0');
        e       <= (others => '0');
        f       <= (others => '0');
        g       <= (others => '0');
        h       <= (others => '0');
    elsif (clk'event and clk = '1') then
        if (in_MS_comp = '1') then
            UP_s1   := (e(5 downto 0) & e(31 downto 6)) xor (e(10 downto 0) & e(31 downto 11)) xor (e(24 downto 0) & e(31 downto 25));
            ch      := (e and f) xor (not(e) and g);
            temp1   := h + UP_s1 + ch + k_mem(k_idx) + in_MS(k_idx);
            UP_s0   := (a(1 downto 0) & a(31 downto 2)) xor (a(12 downto 0) & a(31 downto 13)) xor (a(21 downto 0) & a(31 downto 22));
            maj     := (a and b) xor (a and c) xor (b and c);
            temp2   := UP_s0 + maj;
            h       <= g;
            g       <= f;
            f       <= e;
            e       <= d + temp1;
            d       <= c;
            c       <= b;
            b       <= a;
            a       <= temp1 + temp2;
        elsif (abc_samp = '1') then 
            a <= hv_t(0);
            b <= hv_t(1);
            c <= hv_t(2);
            d <= hv_t(3);
            e <= hv_t(4);
            f <= hv_t(5);
            g <= hv_t(6);
            h <= hv_t(7);
        end if;
    end if;
end process compression;

mod_hash:process (clk)
begin
    if (aresetn = '0') then
        hv_t <= (others => (others => '0'));
    elsif (clk'event and clk = '1') then
        if (hv_t_mod = '1' and iter_idx < num_iter ) then 
            hv_t(0) <= hv_t(0) + a;
            hv_t(1) <= hv_t(1) + b;
            hv_t(2) <= hv_t(2) + c;
            hv_t(3) <= hv_t(3) + d;
            hv_t(4) <= hv_t(4) + e;
            hv_t(5) <= hv_t(5) + f;
            hv_t(6) <= hv_t(6) + g;
            hv_t(7) <= hv_t(7) + h;
        elsif (hv_t_init = '1') then 
            hv_t <= hv_mem; -- initialize first hash values
        end if;
    end if;
end process mod_hash;

out_sync:process (clk)
begin
    if (aresetn = '0') then

    elsif (clk'event and clk = '1') then
        if (hv_t_out = '1') then 
            s_data_o <= std_logic_vector(hv_t(0)) & 
                        std_logic_vector(hv_t(1)) & 
                        std_logic_vector(hv_t(2)) & 
                        std_logic_vector(hv_t(3)) & 
                        std_logic_vector(hv_t(4)) & 
                        std_logic_vector(hv_t(5)) & 
                        std_logic_vector(hv_t(6)) & 
                        std_logic_vector(hv_t(7));
            s_valid_o <= '1';
        else
            s_valid_o <= '0';
        end if;
    end if;
end process out_sync;

-- Output
data_o <= s_data_o;
valid_o <= s_valid_o;

counters:process(clk)
begin
  if (clk'event and clk = '1') then
     if (aresetn = '0') then
        elab_idx  <= 16;
        k_idx     <= 0;
        iter_idx  <= 0;
        chunk_idx <= 0;
     else
         if (elab_idx_en  = '1') then
            elab_idx <= elab_idx +1;
         else
            elab_idx <= 16;
         end if;
         if (k_idx_en     = '1') then
            k_idx <= k_idx +1;
         else
            k_idx <= 0;
         end if;
         if (iter_idx_en  = '1') then
            iter_idx <= iter_idx +1;
         end if;
         if (chunk_idx_en = '1') then
            chunk_idx <= chunk_idx +1;
         end if;
         if (hv_t_init = '1') then 
            iter_idx  <= 0;
            chunk_idx <= 0;
         end if;
     end if;
  end if;
end process;



-- CONTROL FSM (Moore)

--Insert the following in the architecture after the begin keyword
   SYNC_PROC: process (clk)
   begin
      if (clk'event and clk = '1') then
         if (aresetn = '0') then
            state <= st0_idle;
            --<output> <= '0';
         else
            state <= next_state;
            --<output> <= <output>_i;
         -- assign other outputs to internal signals
         end if;
      end if;
   end process;

--MOORE State-Machine - Outputs based on state only
   OUTPUT_DECODE: process (state)
   begin
      --insert statements to decode internal output signals
      if    state = st0_idle then
                ready_i         <= '1';
                hv_t_init       <= '1';
                in_MS_init      <= '0';
                abc_samp        <= '0';
                in_MS_elab      <= '0';
                in_MS_update    <= '0';
                in_MS_comp      <= '0';
                iter_idx_en     <= '0';
                chunk_idx_en    <= '0';
                elab_idx_en     <= '0';
                k_idx_en        <= '0';
                hv_t_mod        <= '0';
                hv_t_out        <= '0';
                error           <= '0';
      elsif state = st1_samp then 
                ready_i         <= '0';
                hv_t_init       <= '0';
                in_MS_init      <= '1';
                abc_samp        <= '1';
                in_MS_elab      <= '0';
                in_MS_update    <= '0';
                in_MS_comp      <= '0';
                iter_idx_en     <= '0';
                chunk_idx_en    <= '0';
                elab_idx_en     <= '0';
                k_idx_en        <= '0';
                hv_t_mod        <= '0';
                hv_t_out        <= '0';
                error           <= '0';
      elsif state = st2_elab then
                ready_i         <= '0';
                hv_t_init       <= '0';
                in_MS_init      <= '0';
                abc_samp        <= '0';
                in_MS_elab      <= '1';
                in_MS_update    <= '1';
                in_MS_comp      <= '0';
                iter_idx_en     <= '0';
                chunk_idx_en    <= '0';
                elab_idx_en     <= '1';
                k_idx_en        <= '0';
                hv_t_mod        <= '0';
                hv_t_out        <= '0';
                error           <= '0';
      elsif state = st3_comp then
                ready_i         <= '0';
                hv_t_init       <= '0';
                in_MS_init      <= '0';
                abc_samp        <= '0';
                in_MS_elab      <= '0';
                in_MS_update    <= '0';
                in_MS_comp      <= '1';
                iter_idx_en     <= '0';
                chunk_idx_en    <= '0';
                elab_idx_en     <= '0';
                k_idx_en        <= '1';
                hv_t_mod        <= '0';
                hv_t_out        <= '0';
                error           <= '0';
      elsif state = st4_modh  then
                ready_i         <= '0';
                hv_t_init       <= '0';
                in_MS_init      <= '0';
                abc_samp        <= '0';
                in_MS_elab      <= '0';
                in_MS_update    <= '0';
                in_MS_comp      <= '0';
                iter_idx_en     <= '1';
                chunk_idx_en    <= '1';
                elab_idx_en     <= '0';
                k_idx_en        <= '0';
                hv_t_mod        <= '1';
                hv_t_out        <= '0';
                error           <= '0';
      elsif state = st5_outh  then
                ready_i         <= '0';
                hv_t_init       <= '0';
                in_MS_init      <= '0';
                abc_samp        <= '0';
                in_MS_elab      <= '0';
                in_MS_update    <= '0';
                in_MS_comp      <= '0';
                iter_idx_en     <= '0';
                chunk_idx_en    <= '0';
                elab_idx_en     <= '0';
                k_idx_en        <= '0';
                hv_t_mod        <= '0';
                hv_t_out        <= '1';
                error           <= '0';
      else
                ready_i         <= '0';
                hv_t_init       <= '0';
                in_MS_init      <= '0';
                abc_samp        <= '0';
                in_MS_elab      <= '0';
                in_MS_update    <= '0';
                in_MS_comp      <= '0';
                iter_idx_en     <= '0';
                chunk_idx_en    <= '0';
                elab_idx_en     <= '0';
                k_idx_en        <= '0';
                hv_t_mod        <= '0';
                hv_t_out        <= '0';
                error           <= '1';
      end if;
   end process;
   

   NEXT_STATE_DECODE: process (state, valid_in_r, elab_idx, k_idx, iter_idx) --, <input2>, ...)
   begin
      --declare default state for next_state to avoid latches
      next_state <= state;  --default is to stay in current state
      --insert statements to decode next_state
      --below is a simple example
      case (state) is
        when st0_idle =>
        
            if valid_in_r = '1' then
                next_state <= st1_samp;
            end if;
            
         when st1_samp =>
         
                next_state <= st2_elab;
            
         when st2_elab =>
         
            if (elab_idx = 63) then
                next_state <= st3_comp;
            else
                next_state <= st2_elab;
            end if;
            
         when st3_comp =>
            
            if (k_idx = 63) then
                next_state <= st4_modh;
            else
                next_state <= st3_comp;
            end if;
            
         when st4_modh =>
         
                if(iter_idx < num_iter - 1) then
                    next_state <= st1_samp;
                else
                    next_state <= st5_outh;
                end if;
                
         when st5_outh =>
         
                next_state <= st0_idle;
            
         when others =>
         
                next_state <= st0_idle;
      end case;
   end process;


end Behavioral;
