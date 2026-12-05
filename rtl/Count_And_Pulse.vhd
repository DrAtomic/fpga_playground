-- Counts up to COUNT_LIMIT clock cycles when i_Enable is high.
-- When COUNT_LIMIT clocs occur, will pulse o_Pulse output.

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Count_And_Pulse is
  generic (
    COUNT_LIMIT : natural);
  port (
    i_Clk    : in  std_logic;
    i_Enable : in  std_logic;
    o_Pulse : out std_logic);
end Count_And_Pulse;

architecture RTL of Count_And_Pulse is

  -- Create the signal to do the actual counting
  -- Subtract 1, since counter starts at 0
  signal r_Counter : natural range 0 to COUNT_LIMIT - 1;
  signal r_Pulse : std_logic := '0';

begin

  -- This process pulses the output at desired frequency
  process (i_Clk) is
  begin
    if rising_edge(i_Clk) then
      r_Pulse <= '0';

      if i_Enable = '1' then
        if r_Counter = COUNT_LIMIT - 1 then
          r_Pulse  <= '1';
          r_Counter <= 0;
        else
          r_Counter <= r_Counter + 1;
        end if;
      else
        r_Counter <= 0;
      end if;
    end if;
  end process;

  o_Pulse <= r_Pulse;

end RTL;
