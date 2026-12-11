library ieee;
use ieee.std_logic_1164.all;
use ieee.NUMERIC_STD.all;

entity adder4 is
	port(
		A : in std_logic_vector(3 downto 0);
		B : in std_logic_vector(3 downto 0);
		Cin : in std_logic;
		Cout : out std_logic;
		res : out std_logic_vector(3 downto 0)
	    );
end adder4;


architecture arch of adder4 is
	signal temp : unsigned(4 downto 0);
begin
	temp <= ('0' & unsigned(A)) + ('0' & unsigned(B)) + ("0000" & Cin);
	res <= std_logic_vector(temp(3 downto 0));
	Cout <= temp(4);
end arch;
