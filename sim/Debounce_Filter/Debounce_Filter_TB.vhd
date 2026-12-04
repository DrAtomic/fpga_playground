library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.finish;

entity Debounce_Filter_TB is
end Debounce_Filter_TB;

architecture RTL of Debounce_Filter_TB is

  signal r_Clk : std_logic := '0';
  signal r_Bouncy : std_logic := '0';
  signal w_Debounced : std_logic := '0';
  constant CLK_PERIOD : time := 5 ns;
  constant DEBOUNCE_AMOUNT : integer := 2;

begin

  r_Clk <= not r_Clk after CLK_PERIOD/2;

  dut : entity work.Debounce_Filter
    generic map (
      DEBOUNCE_LIMIT => DEBOUNCE_AMOUNT)
    port map (
      i_Bouncy => r_Bouncy,
      o_Debounced => w_Debounced,
      i_Clk => r_Clk);

  process is
    begin
      wait for CLK_PERIOD;
      r_Bouncy <= '1';
      wait for CLK_PERIOD * DEBOUNCE_AMOUNT;
      assert w_Debounced = '1' severity failure;
      r_Bouncy <= '0';
      wait for CLK_PERIOD * DEBOUNCE_AMOUNT;
      assert w_Debounced = '0' severity failure;

      wait for CLK_PERIOD;
      r_Bouncy <= '1';
      wait for CLK_PERIOD;
      assert w_Debounced = '0' severity failure;
      wait for CLK_PERIOD;
      finish;
    end process;
end RTL;
