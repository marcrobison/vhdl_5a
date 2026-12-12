library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity adder4_tb is
end adder4_tb;

architecture arch of adder4_tb is
	signal A_tb : std_logic_vector(3 downto 0)  := "0000";
	signal B_tb : std_logic_vector(3 downto 0)  := "0000";
	signal Cin_tb : std_logic  := '0';
	signal Cout_tb : std_logic;
	signal res_tb : std_logic_vector(3 downto 0);

	component adder4 is
		port(
			A: in std_logic_vector(3 downto 0);
			B: in std_logic_vector(3 downto 0);
			Cin: in std_logic;
			Cout: out std_logic;
			res: out std_logic_vector(3 downto 0));
	end component adder4;
begin
	adder4_inst : adder4
	port map (
		A => A_tb,
		B => B_tb,
		Cin => Cin_tb,
		Cout => Cout_tb,
		res => res_tb
		 );
	process is
	begin
		for c in 0 to 1 loop
			for a in 0 to 15 loop
				for b in 0 to 15 loop
					A_tb <= std_logic_vector(to_unsigned(a, A_tb'length));
					B_tb <= std_logic_vector(to_unsigned(b, B_tb'length));
					Cin_tb <= std_logic(to_unsigned(c,1)(0));
					wait for 10 ns;
					assert unsigned(Cout_tb & res_tb) = a + b + c
						report integer'image(a) & " + " & integer'image(b) & " + " & integer'image(c)
						     & " gave " & integer'image(to_integer(unsigned(Cout_tb & res_tb)))
						severity error;
				end loop;
			end loop;
		end loop;
		report "Finished simulating";
		wait;
	end process;
end arch;
