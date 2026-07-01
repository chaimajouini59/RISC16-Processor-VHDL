----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date:    15:32:31 04/07/2022 
-- Design Name: 
-- Module Name:    alu - Behavioral 
-- Project Name: 
-- Target Devices: 
-- Tool versions: 
-- Description: 
--
-- Dependencies: 
--
-- Revision: 
-- Revision 0.01 - File Created
-- Additional Comments: 
--
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.std_logic_unsigned.all;
use ieee.numeric_std.all;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx primitives in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity alu is
	port ( op : in  std_logic_vector(3 downto 0);
         i1 : in  std_logic_vector(15 downto 0);
         i2 : in  std_logic_vector(15 downto 0);
         o  : out std_logic_vector(15 downto 0);
         st : out std_logic_vector(3 downto 0) );
end alu;

architecture arch of alu is

signal Z,N,C,V,sou,som,shift : std_logic;
signal s : std_logic_vector(16 downto 0); 







begin

process(i1,i2,op)
variable in2 : integer := to_integer(unsigned('0'&i2));
begin
case (op) is 
when "0000" => s <= '0' & i1 and '0' & i2;
when "0001" => s <= '0'&i1 or '0'&i2;
when "0010" => s <= '0'&i1 xor '0'&i2;
when "0011" => s(15 downto 0) <= not(i2);
when "0100" => s <= ('0'&i1) +('0'&i2) ; som <='1';sou <='0';
when "0101" => s <= ('0'&i1) -('0'&i2); sou <='1'; som <='0';
when "0110" => shift <='1'; som <='0' ; sou <='0';
							s<=to_stdlogicvector( to_bitvector('0'&i1) sll to_integer(signed(i2)));
when "0111" => s <= to_stdlogicvector( to_bitvector('0'&i1) srl to_integer(signed(i2))) ;shift <='1'; som <='0' ; sou <='0';
when "1010" => s <= '0'&i2; shift <='0'; som <='0' ; sou <='0';
when "1011" => s <= '0'&i1; shift <='0'; som <='0' ; sou <='0';
when "1100" => s <=  ('0'&i1) +('0'&i2) ;shift <='0'; som <='1' ; sou <='0';
when "1101" => s <= ('0'&i1) -('0'&i2) ;shift <='0'; som <='0' ; sou <='1';
when "1110" => s <= '0'&i2;
when "1111" => s <= '0'&i2;
when others => null;
end case;
end process;

o <= s(15 downto 0);
C <= not s(16) when (sou = '1') else
		s(16);

V <= '1' when (
	(som = '1' and s(15) = '1' and i1(15) = '0' and i2(15) = '0') or
	(som = '1' and s(15) = '0' and i1(15) = '1' and i2(15) = '1') or
	(sou = '1' and s(15) = '1' and i1(15) ='0' and i2(15) ='1') or 
	(sou = '1' and s(15) = '0' and i1(15) ='1' and i2(15) = '0') or
	(shift ='1' and s(15) = '0' and i1(15) = '1') or
	(shift ='1' and s(15) = '1' and i1(15) = '0') 
	 )else '0';
	 

Z <= '1' when(s(15 downto 0) =x"0000") else '0';
N <= '1' when (s(15) = '1') else '0';
 



st <= Z&N&C&V;


end arch;