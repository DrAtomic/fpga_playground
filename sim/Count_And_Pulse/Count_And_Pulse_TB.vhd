library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.finish;

entity Count_And_Pulse_TB is
end Count_And_Pulse_TB;

architecture RTL of Count_And_Pulse_TB is

  signal r_Clk : std_logic := '0';
  constant CLK_PERIOD : time := 5 ns;
  constant COUNT_AMOUNT : integer := 5;
  signal w_Pulse : std_logic := '0';
  signal r_Enable : std_logic := '0';

begin

  r_Clk <= not r_Clk after CLK_PERIOD/2;

  dut : entity work.Count_And_Pulse
    generic map (
      COUNT_LIMIT => COUNT_AMOUNT)
    port map (
      o_Pulse => w_Pulse,
      i_Enable => r_Enable,
      i_Clk => r_Clk);

  process is
    alias counter is << signal .Count_And_Pulse_TB.dut.r_Counter : natural range 0 to COUNT_AMOUNT - 1 >>;
    begin
      wait for CLK_PERIOD;

      -- test for enabled
      r_Enable <= '1';
      wait for CLK_PERIOD * COUNT_AMOUNT;
      assert w_Pulse = '1' severity failure;
      assert counter = 0 report "Counter has incorrect value" severity failure;

      -- test that it de asserts
      wait for CLK_PERIOD;
      assert w_Pulse = '0' severity failure;
      assert counter = 1 report "Counter has incorrect value" severity failure;

      -- test for not enabled
      r_Enable <= '0';
      wait for CLK_PERIOD * COUNT_AMOUNT - CLK_PERIOD; -- normally at this
                                                       -- point it would pulse
      assert w_Pulse = '0' severity failure;
      assert counter = 0 report "Counter has incorrect value" severity failure;
      wait for CLK_PERIOD;

      finish;
    end process;
end RTL;
