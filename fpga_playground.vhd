library ieee;
use ieee.std_logic_1164.all;

entity fpga_playground is
  port (
    i_Switch_1 : in std_logic;

    o_LED_1 : out std_logic;
    o_LED_2 : out std_logic;
    o_LED_3 : out std_logic;
    o_LED_4 : out std_logic;

    i_Clk   : in std_logic);
end entity fpga_playground;

architecture RTL of fpga_playground is

  type integer_array is array (natural range <>) of integer;

  constant LEDS : integer := 3;
  constant COUNT_LIMITS : integer_array(0 to LEDS) := (8388608, 4194304, 16777216, 33554432);

  signal w_Counter_Toggle : std_logic_vector(0 to LEDS);

begin

  GEN_COUNTERS : for i in 0 to LEDS generate
    Toggle_Counter : entity work.Count_And_Toggle
      generic map (
        COUNT_LIMIT => COUNT_LIMITS(i))
      port map (
        i_Enable => i_Switch_1,
        o_Toggle => w_Counter_Toggle(i),
        i_Clk    => i_Clk);
  end generate GEN_COUNTERS;

  o_LED_1 <= w_Counter_Toggle(0);
  o_LED_2 <= w_Counter_Toggle(1);
  o_LED_3 <= w_Counter_Toggle(2);
  o_LED_4 <= w_Counter_Toggle(3);

end architecture RTL;
