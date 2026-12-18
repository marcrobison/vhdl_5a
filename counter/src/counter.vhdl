library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity counter4 is
	port (
		clock_50 : in std_logic;
		q : out std_logic_vector(3 downto 0)
	     );
end entity;

architecture rtl of counter4 is
signal counter : unsigned(3 downto 0);
begin
	q <= std_logic_vector(counter);
		process(clock_50)
		begin
			if rising_edge(clock_50) then
				counter <= counter + 1;
			end if;
		end process;
end rtl;
