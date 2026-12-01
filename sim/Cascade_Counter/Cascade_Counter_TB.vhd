library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.finish;

entity Cascade_Counter_TB is
end Cascade_Counter_TB;

architecture RTL of Cascade_Counter_TB is

  constant CLK_PERIOD : time := 5 ns;

  signal r_Clk : std_logic := '0';
  signal r_Enable : std_logic := '0';
  signal r_Reset : std_logic := '0';
  signal r_Event : std_logic := '0';

  signal w_Counter : std_logic_vector(3 downto 0);
  signal w_Rollover : std_logic;

begin

  r_Clk <= not r_Clk after CLK_PERIOD/2;

  dut : entity work.Cascade_Counter_4Bit
    generic map (
      COUNT_LIMIT => 4)
    port map (
      i_Reset => r_Reset,
      i_Enable => r_Enable,
      i_Event  => r_Event,

      o_Counter  => w_Counter,
      o_Rollover => w_Rollover,

      i_Clk   => r_Clk);

  process is

  begin
    wait for CLK_PERIOD;

    r_Enable <= '1';
    wait for CLK_PERIOD;

    r_Event <= '1';
    wait for CLK_PERIOD;
    assert w_Counter = "0001" severity failure;
    assert w_Rollover = '0' severity failure;

    wait for CLK_PERIOD;
    assert w_Counter = "0010" report "event just needs to be high to increment the counter" severity failure;
    assert w_Rollover = '0' severity failure;

    r_Event <= '0';
    wait for CLK_PERIOD;
    assert w_Counter = "0010" severity failure;
    assert w_Rollover = '0' severity failure;

    r_Enable <= '0';
    wait for CLK_PERIOD;
    assert w_Counter = "0010" report "enable does not reset the counter" severity failure;
    assert w_Rollover = '0' severity failure;

    r_Enable <= '1';
    assert w_Counter = "0010" report "enable does not reset the counter" severity failure;
    assert w_Rollover = '0' severity failure;

    r_Event <= '1';
    wait for CLK_PERIOD;
    assert w_Counter = "0011" severity failure;
    assert w_Rollover = '0' severity failure;

    wait for CLK_PERIOD;
    assert w_Counter = "0100" severity failure;
    assert w_Rollover = '1' severity failure;

    wait for CLK_PERIOD;
    assert w_Counter = "0000" severity failure;
    assert w_Rollover = '0' severity failure;

    wait for CLK_PERIOD;
    assert w_Counter = "0001" severity failure;
    assert w_Rollover = '0' severity failure;

    wait for CLK_PERIOD;
    assert w_Counter = "0010" severity failure;
    assert w_Rollover = '0' severity failure;

    r_Reset <= '1';
    wait for CLK_PERIOD;
    assert w_Counter = "0000" severity failure;
    assert w_Rollover = '0' severity failure;

    r_Reset <= '0';
    wait for CLK_PERIOD;
    assert w_Counter = "0001" severity failure;
    assert w_Rollover = '0' severity failure;

    wait for CLK_PERIOD;
    finish;
  end process;
end RTL;
