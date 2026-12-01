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
  constant ONES_LIMIT : integer := 10;
  constant TENS_LIMIT : integer := 6;

  signal w_Switch_1 : std_logic;
  signal r_Start : std_logic := '0';
  signal w_Reset : std_logic;

  signal w_Tick : std_logic;
  signal w_Segment2_A, w_Segment2_B, w_Segment2_C, w_Segment2_D, w_Segment2_E, w_Segment2_F, w_Segment2_G : std_logic;
  signal w_Segment1_A, w_Segment1_B, w_Segment1_C, w_Segment1_D, w_Segment1_E, w_Segment1_F, w_Segment1_G : std_logic;

  signal w_Counter_Ones : std_logic_vector(3 downto 0);
  signal w_Counter_Tens : std_logic_vector(3 downto 0);
  signal w_Ones_Rollover : std_logic;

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

  BCD_Counter_Ones : entity work.Cascade_Counter_4Bit
    generic map (
      COUNT_LIMIT => ONES_LIMIT)
    port map (
      i_Reset => w_Reset,
      i_Enable => r_Start,
      i_Event => w_Tick,

      o_Counter => w_Counter_Ones,
      o_Rollover => w_Ones_Rollover,
      i_Clk => i_Clk);

    BCD_Counter_Tens : entity work.Cascade_Counter_4Bit
    generic map (
      COUNT_LIMIT => TENS_LIMIT)
    port map (
      i_Reset => w_Reset,
      i_Enable => r_Start,
      i_Event => w_Ones_Rollover,

      o_Counter => w_Counter_Tens,
      o_Rollover => open,
      i_Clk => i_Clk);

  OnesPlace : entity work.Binary_To_7Segment
    port map (
      i_Binary_Num => w_Counter_Ones,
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
      i_Binary_Num => w_Counter_Tens,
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
