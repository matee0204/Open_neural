----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/12/2026 01:36:44 PM
-- Design Name: 
-- Module Name: scoreboard_module - Behavioral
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity scoreboard_module is
    generic (
        NUM_OF_REGISTERS : natural := 128;
        ADDRESS_LENGTH : natural := 16
    );
    port (
        clk : in std_logic;
        rst : in std_logic;
        
        set_address_valid : in std_logic;
        set_address_ready : out std_logic;
        set_address : in std_logic_vector(ADDRESS_LENGTH - 1 downto 0);
        
        reset_address_valid : in std_logic;
        reset_address_ready : out std_logic;
        reset_address : in std_logic_vector(ADDRESS_LENGTH - 1 downto 0);

        scoreboard_out : out std_logic_vector(NUM_OF_REGISTERS - 1 downto 0)
    );
end scoreboard_module;

architecture Behavioral of scoreboard_module is
    signal scoreboard : std_logic_vector(NUM_OF_REGISTERS - 1 downto 0);
    signal scoreboard_write_out : std_logic;
begin

    scoreboard_out <= scoreboard;

    process (clk, rst) begin
        if rst = '1' then
            scoreboard <= (others => '0');
        else
            if rising_edge(clk) then
                if reset_address_valid = '1' then
                    scoreboard(to_integer(unsigned(reset_address))) <= '0';
                end if;
                if set_address_valid = '1' then
                    scoreboard(to_integer(unsigned(set_address))) <= '1';
                end if;
            end if;
        end if;
    end process;
    
    set_address_ready <= not scoreboard_write_out and not rst;
    reset_address_ready <= not rst;
    
    process (scoreboard, set_address, set_address_valid, reset_address_valid) begin
        scoreboard_write_out <= scoreboard(to_integer(unsigned(set_address))) and set_address_valid and not reset_address_valid;
    end process;

end Behavioral;
