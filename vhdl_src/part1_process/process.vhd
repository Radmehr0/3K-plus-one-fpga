library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity three_k_plus_one is
    port (
        reset    : in  std_logic;                      
        clk_in   : in  std_logic;                      
        an       : out std_logic_vector(7 downto 0);  
        sseg     : out std_logic_vector(7 downto 0);  
        done_out : out std_logic                      
    );
end three_k_plus_one;

architecture rtl of three_k_plus_one is

    signal number_out : unsigned(6 downto 0);
    signal term_out   : unsigned(6 downto 0);
    signal length     : unsigned(3 downto 0);
    signal done       : std_logic;

    signal clk_divider_1hz  : unsigned(25 downto 0);
    signal clk_1hz          : std_logic;
    signal refresh_counter  : unsigned(17 downto 0);
    signal mux_sel        : std_logic_vector(1 downto 0);

    signal current_hex  : std_logic_vector(3 downto 0);

begin

    threeKPlusOne : process(clk_1hz, reset)
    begin
        if reset = '1' then
            number_out <= to_unsigned(1, 7);
            term_out   <= to_unsigned(1, 7);
            length     <= to_unsigned(1, 4);
            done       <= '0';

        elsif clk_1hz'event and clk_1hz = '1' then
            if done = '0' then
                if term_out = to_unsigned(1, 7) then
                    if length < to_unsigned(9, 4) then
                        number_out <= number_out + 1;
                        term_out   <= number_out + 1;
                        length     <= to_unsigned(1, 4);
                    else
                        done <= '1';
                    end if;
                else
                    length <= length + 1;
                    if term_out(0) = '0' then
                        term_out <= shift_right(term_out, 1);
                    else
                        term_out <= resize(term_out * 3 + 1, 7);
                    end if;
                end if;
            end if;
        end if;
    end process threeKPlusOne;

    clk_1hz_generator : process(clk_in, reset)
    begin
        if reset = '1' then
            clk_divider_1hz <= (others => '0');
            clk_1hz     <= '0';
        elsif clk_in'event and clk_in = '1' then
            if clk_divider_1hz = to_unsigned(49_999_999, 26) then
                clk_divider_1hz <= (others => '0');
                clk_1hz     <= not clk_1hz;
            else
                clk_divider_1hz <= clk_divider_1hz + 1;
            end if;
        end if;
    end process clk_1hz_generator;

    refresh_proc : process(clk_in, reset)
    begin
        if reset = '1' then
            refresh_counter <= (others => '0');
        elsif clk_in'event and clk_in = '1' then
            refresh_counter <= refresh_counter + 1;
        end if;
    end process refresh_proc;

    mux_sel <= std_logic_vector(refresh_counter(17 downto 16));

    with mux_sel select
        an <= "11111110" when "00",  
              "11111101" when "01",  
              "11101111" when "10",  
              "11111111" when others;

    with mux_sel select
        current_hex <= std_logic_vector(term_out(3 downto 0))         when "00",
                       '0' & std_logic_vector(term_out(6 downto 4))    when "01",
                       std_logic_vector(number_out(3 downto 0))       when "10",
                       "0000"                                         when others;

    with current_hex select
        sseg <= "00000011" when "0000",
                "10011111" when "0001",
                "00100101" when "0010",
                "00001101" when "0011",
                "10011001" when "0100",
                "01001001" when "0101",
                "01000001" when "0110",
                "00011111" when "0111",
                "00000001" when "1000",
                "00001001" when "1001",
                "00010001" when "1010",
                "11000001" when "1011",
                "01100011" when "1100",
                "10000101" when "1101",
                "01100001" when "1110",
                "01110001" when others;
   
    done_out <= done;

end rtl;
