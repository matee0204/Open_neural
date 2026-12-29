----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 12/27/2026 15:37:34 PM
-- Design Name: 
-- Module Name: dependency_handler - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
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
use work.utilities.all;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

package dependency_rules is
    function register_read_rule(read_address_valid : std_logic; read_address : std_logic_vector; scoreboard : std_logic_vector) return std_logic;
    function systolic_array_bank_read_rule(read_address_valid : std_logic; read_address : std_logic_vector; scoreboard : std_logic_vector; systolic_array_size : natural) return std_logic;
    function systolic_array_bank_write_rule(write_address_valid : std_logic; write_address : std_logic_vector; scoreboard : data_vector) return std_logic;
end package;

package body dependency_rules is
    function register_read_rule (
        read_address_valid : std_logic;
        read_address : std_logic_vector;
        scoreboard : std_logic_vector
    ) return std_logic is
    begin
        return scoreboard(to_integer(unsigned(read_address))) and read_address_valid;
    end function;

    function systolic_array_bank_read_rule (
        read_address_valid : std_logic;
        read_address : std_logic_vector;
        scoreboard : std_logic_vector;
        systolic_array_size : natural
    ) return std_logic is
        constant number_of_banks : natural := scoreboard'length / systolic_array_size;
        variable bank_write_in_progress : std_logic_vector(number_of_banks - 1 downto 0);
        variable scoreboard_normalized : std_logic_vector(scoreboard'length - 1 downto 0) := scoreboard;
    begin
        for i in 0 to number_of_banks - 1 loop
            report "The value of i is " & integer'image(i);
            bank_write_in_progress(i) := or scoreboard_normalized((i + 1) * systolic_array_size - 1 downto i * systolic_array_size);
        end loop;
        return bank_write_in_progress(to_integer(unsigned(read_address))) and read_address_valid;
    end function;

    function systolic_array_bank_write_rule (
        write_address_valid : std_logic;
        write_address : std_logic_vector;
        scoreboard : data_vector
    ) return std_logic is
    begin
        return or scoreboard(to_integer(unsigned(write_address))) and write_address_valid;
    end function;
    

end dependency_rules;