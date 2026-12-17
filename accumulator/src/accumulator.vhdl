library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity accumulator is
	port(
		CLOCK_50 : in std_logic;
		switches : in std_logic_vector(9 downto 0); -- provides acc input and num of itterations (x and y respectively)
		rst_n : in std_logic;
		leds : out std_logic_vector(9 downto 0)
	    );
end entity;

architecture rtl of accumulator is
	signal x : unsigned(4 downto 0);
	signal y : unsigned(4 downto 0);
	signal count : unsigned(4 downto 0);
	signal sum : unsigned(9 downto 0); -- we need this since in VHDL-93 we cannot read the out port from inside the arch
begin
	x <= unsigned(switches(4 downto 0));
	y <= unsigned(switches(9 downto 5));
	leds <= std_logic_vector(sum);

	process(CLOCK_50, rst_n)
	begin
		if rst_n = '0' then
			sum <= (others => '0');
			count <= (others => '0');
		elsif rising_edge(clock_50) then
			if count < y then
				sum <= sum + x;
				count <= count + 1;
			end if;
		end if;
	end process;

end rtl;
