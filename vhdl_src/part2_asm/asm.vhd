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

    type state_type is (
        reset_state,
        test_state,
        increment_state,
        reload_term_state,
        generate_state,
        div_2_state,
        mult_add_state,
        done_state
    );

    signal state, next_state : state_type;
    signal number_out : unsigned(6 downto 0);
    signal term_out : unsigned(6 downto 0);
    signal length : unsigned(3 downto 0);
    signal done : std_logic;

    signal term_3k1 : unsigned(6 downto 0);  
    signal term_mux : unsigned(6 downto 0);  

    signal reset_number : std_logic;
    signal inc_number : std_logic;
    signal reset_term : std_logic;
    signal load_term : std_logic;          
    signal shift_term : std_logic;            
    signal sel_3k1 : std_logic;            
    signal reset_length : std_logic;
    signal inc_length : std_logic;
    signal reset_done : std_logic;
    signal load_done : std_logic;

    signal term_eq_1 : std_logic;
    signal term_is_even : std_logic;
    signal length_lt_9 : std_logic;

    signal clk_div_1hz : unsigned(25 downto 0);
    signal clk_1hz : std_logic;
    signal refresh_cnt : unsigned(17 downto 0);
    signal mux_sel : std_logic_vector(2 downto 0);
    signal current_hex : std_logic_vector(3 downto 0);
    signal hex_sseg : std_logic_vector(7 downto 0);  
    signal ch7, ch6, ch5, ch4 : std_logic_vector(7 downto 0);

    constant L_BLANK : std_logic_vector(7 downto 0) := "11111111";
    constant L_A : std_logic_vector(7 downto 0) := "00010001";
    constant L_c : std_logic_vector(7 downto 0) := "11100101";
    constant L_d : std_logic_vector(7 downto 0) := "10000101";
    constant L_E : std_logic_vector(7 downto 0) := "01100001";
    constant L_F : std_logic_vector(7 downto 0) := "01110001";
    constant L_G : std_logic_vector(7 downto 0) := "01000011";
    constant L_H : std_logic_vector(7 downto 0) := "10010001";
    constant L_I : std_logic_vector(7 downto 0) := "11110011";
    constant L_L : std_logic_vector(7 downto 0) := "11100011";
    constant L_n : std_logic_vector(7 downto 0) := "11010101";
    constant L_o : std_logic_vector(7 downto 0) := "11000101";
    constant L_r : std_logic_vector(7 downto 0) := "11110101";
    constant L_S : std_logic_vector(7 downto 0) := "01001001";
    constant L_t : std_logic_vector(7 downto 0) := "11100001";

begin


    clk_1hz_gen : process(clk_in, reset)
    begin
        if reset = '1' then
            clk_div_1hz <= (others => '0');
            clk_1hz <= '0';
        elsif rising_edge(clk_in) then
            if clk_div_1hz = to_unsigned(49_999_999, 26) then
                clk_div_1hz <= (others => '0');
                clk_1hz <= not clk_1hz;
            else
                clk_div_1hz <= clk_div_1hz + 1;
            end if;
        end if;
    end process clk_1hz_gen;

    number_reg : process(clk_1hz)
    begin
        if rising_edge(clk_1hz) then
            if reset_number = '1' then
                number_out <= to_unsigned(1, 7);
            elsif inc_number = '1' then
                number_out <= number_out + 1;
            end if;
        end if;
    end process number_reg;

    three_k_unit : process(term_out)
    begin
        term_3k1 <= resize(term_out * 3, 7) + 1;
    end process three_k_unit;

    term_mux_proc : process(sel_3k1, number_out, term_3k1)
    begin
        if sel_3k1 = '1' then
            term_mux <= term_3k1;          
        else
            term_mux <= number_out;        
        end if;
    end process term_mux_proc;

    term_reg : process(clk_1hz)
    begin
        if rising_edge(clk_1hz) then
            if reset_term = '1' then
                term_out <= to_unsigned(1, 7);
            elsif load_term = '1' then
                term_out <= term_mux;
            elsif shift_term = '1' then
                term_out <= shift_right(term_out, 1);
            end if;
        end if;
    end process term_reg;

    length_reg : process(clk_1hz)
    begin
        if rising_edge(clk_1hz) then
            if reset_length = '1' then
                length <= to_unsigned(1, 4);
            elsif inc_length = '1' then
                length <= length + 1;
            end if;
        end if;
    end process length_reg;

    done_reg : process(clk_1hz)
    begin
        if rising_edge(clk_1hz) then
            if reset_done = '1' then
                done <= '0';
            elsif load_done = '1' then
                done <= '1';
            end if;
        end if;
    end process done_reg;

    status_logic : process(term_out, length)
    begin
        if term_out = to_unsigned(1, 7) then
            term_eq_1 <= '1';
        else
            term_eq_1 <= '0';
        end if;

        term_is_even <= not term_out(0);    

        if length < to_unsigned(9, 4) then
            length_lt_9 <= '1';
        else
            length_lt_9 <= '0';
        end if;
    end process status_logic;

    state_reg : process(clk_1hz, reset)
    begin
        if reset = '1' then
            state <= reset_state;
        elsif rising_edge(clk_1hz) then
            state <= next_state;
        end if;
    end process state_reg;


    fsm_comb : process(state, term_eq_1, term_is_even, length_lt_9)
    begin
        reset_number <= '0';
        inc_number <= '0';
        reset_term <= '0';
        load_term <= '0';
        shift_term <= '0';
        sel_3k1 <= '0';
        reset_length <= '0';
        inc_length <= '0';
        reset_done <= '0';
        load_done <= '0';
        next_state <= state;

        case state is
            when reset_state =>                
                reset_number <= '1';
                reset_term <= '1';
                reset_length <= '1';
                reset_done <= '1';
                next_state <= test_state;

            when test_state =>                
                if term_eq_1 = '1' then
                    if length_lt_9 = '1' then
                        next_state <= increment_state;
                    else
                        next_state <= done_state;
                    end if;
                else
                    next_state <= generate_state;
                end if;

            when increment_state =>            
                inc_number <= '1';
                next_state <= reload_term_state;

            when reload_term_state =>          
                load_term <= '1';
                reset_length <= '1';
                next_state <= test_state;

            when generate_state =>            
                inc_length <= '1';
                if term_is_even = '1' then
                    next_state <= div_2_state;
                else
                    next_state <= mult_add_state;
                end if;

            when div_2_state =>                
                shift_term <= '1';
                next_state <= test_state;

            when mult_add_state =>              
                load_term  <= '1';
                sel_3k1 <= '1';
                next_state <= test_state;

            when done_state =>                
                load_done <= '1';
                next_state <= done_state;
        end case;
    end process fsm_comb;

    refresh_proc : process(clk_in, reset)
    begin
        if reset = '1' then
            refresh_cnt <= (others => '0');
        elsif rising_edge(clk_in) then
            refresh_cnt <= refresh_cnt + 1;
        end if;
    end process refresh_proc;

    mux_sel <= std_logic_vector(refresh_cnt(17 downto 15));

state_name : process(state)
begin
    case state is
        when reset_state       => ch7 <= L_r; ch6 <= L_E; ch5 <= L_S; ch4 <= L_t;
        when test_state        => ch7 <= L_t; ch6 <= L_E; ch5 <= L_S; ch4 <= L_t;
        when increment_state   => ch7 <= L_I; ch6 <= L_n; ch5 <= L_c; ch4 <= L_BLANK;
        when reload_term_state => ch7 <= L_L; ch6 <= L_o; ch5 <= L_A; ch4 <= L_d;
        when generate_state    => ch7 <= L_G; ch6 <= L_E; ch5 <= L_n; ch4 <= L_BLANK;
        when div_2_state       => ch7 <= L_H; ch6 <= L_A; ch5 <= L_L; ch4 <= L_F;
        when mult_add_state    => ch7 <= L_A; ch6 <= L_d; ch5 <= L_d; ch4 <= L_BLANK;
        when done_state        => ch7 <= L_d; ch6 <= L_o; ch5 <= L_n; ch4 <= L_E;
    end case;
end process state_name;

    with mux_sel select
        an <= "11111110" when "000",      
              "11111101" when "001",      
              "11111111" when "010",      
              "11110111" when "011",      
              "11101111" when "100",      
              "11011111" when "101",      
              "10111111" when "110",      
              "01111111" when others;      

    with mux_sel select
        current_hex <= std_logic_vector(term_out(3 downto 0)) when "000",
                       '0' & std_logic_vector(term_out(6 downto 4)) when "001",
                       std_logic_vector(number_out(3 downto 0)) when "011",
                       "0000" when others;

    with current_hex select
        hex_sseg <= "00000011" when "0000",  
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

    with mux_sel select
        sseg <= hex_sseg when "000" | "001" | "011",
                L_BLANK  when "010",
                ch4  when "100",
                ch5  when "101",
                ch6  when "110",
                ch7  when others;

    done_out <= done;

end rtl;
