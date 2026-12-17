library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity accumulator_tb is
end accumulator_tb;

architecture sim of accumulator_tb is
	signal clk : std_logic := '0'; signal rst_n : std_logic := '1';
	signal x : unsigned(4 downto 0);
	signal y : unsigned(4 downto 0);
	signal o : unsigned(9 downto 0);
begin
	accumulator_inst: entity work.accumulator
	 port map(
	    clock_50 => clk,
	    switches(9 downto 5) => std_logic_vector(y),
	    switches(4 downto 0) => std_logic_vector(x),
	    rst_n => rst_n,
	    unsigned(leds) => o
	);

	process
	begin
		for x_loop in 0 to 2**x'length-1 loop
			x <= to_unsigned(x_loop, x'length);
			for y_loop in 0 to 2**y'length-1 loop
				rst_n <= '0';
				y <= to_unsigned(y_loop, y'length);
				wait for 10 ns;
				rst_n <= '1';

				for i in 0 to y_loop - 1 loop
					clk <= '1';
					wait for 10 ns;
					clk <= '0';
					wait for 10 ns;
				end loop;

				assert o = x_loop * y_loop
				report "acc = " & integer'image(to_integer(o)) & " with x = " & integer'image(x_loop) & " and y = " & integer'image(y_loop)
				severity error;
				wait for 10 ns;
			end loop;
		end loop;
	
	wait;
	end process;
	
	
end sim;
