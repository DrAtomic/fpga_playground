-- Counts up to COUNT_LIMIT Events when i_Enable is high.
-- for each event it will increment o_Counter
-- when COUNT_LIMIT is reached it will set o_Rollover and set o_Counter to zero

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Cascade_Counter_4Bit is
  generic (
    COUNT_LIMIT : positive range 1 to 16 := 10);
  port (
    i_Reset  : in std_logic;
    i_Enable : in std_logic;
    i_Event  : in std_logic;

    o_Counter  : out std_logic_vector(3 downto 0);
    o_Rollover : out std_logic;

    i_Clk    : in  std_logic);
end Cascade_Counter_4Bit;

architecture RTL of Cascade_Counter_4Bit is

  -- Create the signal to do the actual counting
  -- Subtract 1, since counter starts at 0
  signal r_Counter : natural range 0 to COUNT_LIMIT - 1 := 0;

begin

  process (i_Clk) is
  begin
    if rising_edge(i_Clk) then

      if i_Reset = '1' then
        r_Counter <= 0;
      elsif i_Enable = '1' then
        if i_Event = '1' then
          if r_Counter = COUNT_LIMIT - 1 then
            r_Counter <= 0;
          else
            r_Counter <= r_Counter + 1;
          end if;
        end if;
      end if;
    end if;
  end process;

  o_Counter <= std_logic_vector(to_unsigned(r_Counter, o_Counter'length));

  o_Rollover <= '1' when r_Counter = COUNT_LIMIT - 1
                       and i_Enable = '1'
                       and i_Event = '1'
                       and i_Reset = '0'
              else '0';

end RTL;
