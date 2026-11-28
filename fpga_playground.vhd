library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity fpga_playground is
  port (

    i_Switch_1 : in std_logic;
    i_Switch_2 : in std_logic;

    o_Segment2_A : out std_logic;
    o_Segment2_B : out std_logic;
    o_Segment2_C : out std_logic;
    o_Segment2_D : out std_logic;
    o_Segment2_E : out std_logic;
    o_Segment2_F : out std_logic;
    o_Segment2_G : out std_logic;

    o_Segment1_A : out std_logic;
    o_Segment1_B : out std_logic;
    o_Segment1_C : out std_logic;
    o_Segment1_D : out std_logic;
    o_Segment1_E : out std_logic;
    o_Segment1_F : out std_logic;
    o_Segment1_G : out std_logic;

    i_Clk   : in std_logic);
end entity fpga_playground;

architecture RTL of fpga_playground is

  constant CLOCK_FREQ : integer := 25_000_000;
  constant DEBOUNCE_LIMIT : integer := CLOCK_FREQ / 100;
  constant TENS_LIMIT : integer := 6;

  signal w_Switch_1 : std_logic;
  signal r_Start : std_logic := '0';
  signal w_Reset : std_logic;

  signal w_Tick : std_logic;
  signal w_Segment2_A, w_Segment2_B, w_Segment2_C, w_Segment2_D, w_Segment2_E, w_Segment2_F, w_Segment2_G : std_logic;
  signal w_Segment1_A, w_Segment1_B, w_Segment1_C, w_Segment1_D, w_Segment1_E, w_Segment1_F, w_Segment1_G : std_logic;
  signal r_Counter_ones : integer range 0 to 9 := 0;
  signal r_Counter_tens : integer range 0 to TENS_LIMIT := 0;

begin

  Debounce_SW1 : entity work.Debounce_Filter
    generic map (
      DEBOUNCE_LIMIT => DEBOUNCE_LIMIT)
    port map (
      i_Clk       => i_Clk,
      i_Bouncy    => i_Switch_1,
      o_Debounced => w_Switch_1);

  process (i_Clk) is
  begin
    if rising_edge(i_Clk) then
      if w_Reset = '1' then
        r_Start <= '0';
      elsif w_Switch_1 = '1' then
        r_Start <= '1';
      end if;
    end if;
  end process;

  Debounce_SW2 : entity work.Debounce_Filter
    generic map (
      DEBOUNCE_LIMIT => DEBOUNCE_LIMIT)
    port map (
      i_Clk       => i_Clk,
      i_Bouncy    => i_Switch_2,
      o_Debounced => w_Reset);

  Start_Counter : entity work.Count_And_Pulse
    generic map (
      COUNT_LIMIT => CLOCK_FREQ)
    port map (
      i_Enable => r_Start,
      o_Pulse => w_Tick,
      i_Clk => i_Clk);

  process (i_Clk) is
  begin
    if rising_edge(i_Clk) then
      if w_Reset = '1' then
        r_Counter_ones <= 0;
        r_Counter_tens <= 0;
      elsif r_Start = '1' and w_Tick = '1' then
        if r_Counter_ones = 9 then
          r_Counter_ones <= 0;
          if r_Counter_tens = TENS_LIMIT - 1 then
            r_Counter_tens <= 0;
          else
            r_Counter_tens <= r_Counter_tens + 1;
          end if;
        else
          r_Counter_ones <= r_Counter_ones + 1;
        end if;
      end if;
    end if;
  end process;

  OnesPlace : entity work.Binary_To_7Segment
    port map (
      i_Binary_Num => std_logic_vector(to_unsigned(r_Counter_ones, 4)),
      o_Segment_A  => w_Segment2_A,
      o_Segment_B  => w_Segment2_B,
      o_Segment_C  => w_Segment2_C,
      o_Segment_D  => w_Segment2_D,
      o_Segment_E  => w_Segment2_E,
      o_Segment_F  => w_Segment2_F,
      o_Segment_G  => w_Segment2_G,
      i_Clk        => i_Clk);

  TensPlace : entity work.Binary_To_7Segment
    port map (
      i_Binary_Num => std_logic_vector(to_unsigned(r_Counter_tens, 4)),
      o_Segment_A  => w_Segment1_A,
      o_Segment_B  => w_Segment1_B,
      o_Segment_C  => w_Segment1_C,
      o_Segment_D  => w_Segment1_D,
      o_Segment_E  => w_Segment1_E,
      o_Segment_F  => w_Segment1_F,
      o_Segment_G  => w_Segment1_G,
      i_Clk        => i_Clk);

  o_Segment2_A  <= not w_Segment2_A;
  o_Segment2_B  <= not w_Segment2_B;
  o_Segment2_C  <= not w_Segment2_C;
  o_Segment2_D  <= not w_Segment2_D;
  o_Segment2_E  <= not w_Segment2_E;
  o_Segment2_F  <= not w_Segment2_F;
  o_Segment2_G  <= not w_Segment2_G;

  o_Segment1_A  <= not w_Segment1_A;
  o_Segment1_B  <= not w_Segment1_B;
  o_Segment1_C  <= not w_Segment1_C;
  o_Segment1_D  <= not w_Segment1_D;
  o_Segment1_E  <= not w_Segment1_E;
  o_Segment1_F  <= not w_Segment1_F;
  o_Segment1_G  <= not w_Segment1_G;

end architecture RTL;
