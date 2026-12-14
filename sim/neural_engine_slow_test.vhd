----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 06/15/2026 02:38:34 PM
-- Design Name: 
-- Module Name: neural_engine_test - Behavioral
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
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity neural_engine_slow_test is
end neural_engine_slow_test;

architecture Behavioral of neural_engine_slow_test is
    constant INSTRUCTION_LENGTH                   : natural := 32;
    constant OPERATION_CODE_WIDTH                 : natural := 6;
    constant MEMORY_ADDRESS_WIDTH                 : natural := 16;
    constant REGISTER_ADDRESS_WIDTH               : natural := 10;
    constant REGISTER_ARRAY_DEPTH                 : natural := 128;
    constant CONTROL_SIGNAL_FIFO_DEPTH            : natural := 16;
    constant SYSTOLIC_ARRAY_WEIGHT_ADDRESS_WIDTH  : natural := 6;
    constant BIAS_ADDRESS_WIDTH                   : natural := 6;
    constant BIAS_REGISTER_DEPTH                  : natural := 64;
    constant BIAS_OUTPUT_DATA_WIDTH               : natural := 32;
    constant ACCUMULATOR_ADDRESS_WIDTH            : natural := 6;
    constant ACCUMULATOR_DEPTH                    : natural := 64;
    constant ACCUMULATOR_OUTPUT_DATA_WIDTH        : natural := 32;
    constant ACCUMULATOR_MODE_LENGTH              : natural := 2;
    constant RESIZE_MODE_LENGTH                   : natural := 2;
    constant NUM_OF_ACCUMULATOR_REGISTERS         : natural := 64;
    constant DATA_WIDTH                           : natural := 8;
    constant SYSTOLIC_ARRAY_SIZE                  : natural := 8;
    constant SYSTOLIC_ARRAY_OUTPUT_DATA_WIDTH     : natural := 24;
    constant SYSTOLIC_ARRAY_WEIGHT_REGISTER_DEPTH : natural := 2;
    constant STREAM_DATA_WIDTH                    : natural := 32;

    signal clk : std_logic;
    signal rst : std_logic;
    signal rst_n : std_logic;
        
    signal sym_cntr : natural := 0;

    signal instruction_valid_inst : std_logic;
    signal instruction_ready_inst : std_logic;
    signal instruction_inst : std_logic_vector(INSTRUCTION_LENGTH - 1 downto 0);

    signal memory_write_address_out_valid_inst : std_logic;
    signal memory_write_address_out_ready_inst : std_logic;
    signal memory_write_address_out_inst : std_logic_vector(MEMORY_ADDRESS_WIDTH - 1 downto 0);

    signal memory_write_data_out_valid_inst : std_logic;
    signal memory_write_data_out_ready_inst : std_logic;
    signal memory_write_data_out_inst : std_logic_vector(DATA_WIDTH * SYSTOLIC_ARRAY_SIZE - 1 downto 0);

    signal memory_read_address_out_valid_inst : std_logic;
    signal memory_read_address_out_ready_inst : std_logic;
    signal memory_read_address_out_inst : std_logic_vector(MEMORY_ADDRESS_WIDTH - 1 downto 0);

    signal memory_read_data_in_valid_inst : std_logic;
    signal memory_read_data_in_ready_inst : std_logic;
    signal memory_read_data_in_inst : std_logic_vector(DATA_WIDTH * SYSTOLIC_ARRAY_SIZE - 1 downto 0);

begin

    process begin
        clk <= '0';
        wait for 1ns;
        clk <= '1';
        wait for 1ns;
    end process;
    
    process begin
        rst <= '1';
        wait for 10ns;
        rst <= '0';
        wait;
    end process;
    
    
    
    process (clk) begin
        if rising_edge(clk) and sym_cntr < natural'high then
            sym_cntr <= sym_cntr + 1;
        end if;
    end process;

    process (clk)
        variable opcode : std_logic_vector(OPERATION_CODE_WIDTH - 1 downto 0);
        variable memory_address : std_logic_vector(MEMORY_ADDRESS_WIDTH - 1 downto 0);
        variable register_read_address : std_logic_vector(REGISTER_ADDRESS_WIDTH - 1 downto 0);
        variable register_write_address : std_logic_vector(REGISTER_ADDRESS_WIDTH - 1 downto 0);
        variable systolic_array_bank_address : std_logic_vector(SYSTOLIC_ARRAY_WEIGHT_ADDRESS_WIDTH - 1 downto 0);
        variable accumulator_write_address : std_logic_vector(ACCUMULATOR_ADDRESS_WIDTH - 1 downto 0);
        variable accumulator_read_address : std_logic_vector(ACCUMULATOR_ADDRESS_WIDTH - 1 downto 0);
        variable accumulator_mode : std_logic_vector(ACCUMULATOR_MODE_LENGTH - 1 downto 0);
        variable bias_bank_address : std_logic_vector(BIAS_ADDRESS_WIDTH - 1 downto 0);
        variable resize_mode : std_logic_vector(RESIZE_MODE_LENGTH - 1 downto 0);
    begin
        if rising_edge(clk) then
            if sym_cntr = 5 then
                opcode := b"000001";
                memory_address := x"0000";
                register_write_address := b"00" & x"00";
                instruction_inst <= opcode & memory_address & register_write_address;
            elsif sym_cntr = 20 then
                opcode := b"000001";
                memory_address := x"0001";
                register_write_address := b"00" & x"01";
                instruction_inst <= opcode & memory_address & register_write_address;
             elsif sym_cntr = 40 then
                opcode := b"000010";
                memory_address := x"0001";
                register_read_address := b"00" & x"00";
                instruction_inst <= opcode & memory_address & register_read_address;
             elsif sym_cntr = 60 then
                opcode := b"000010";
                memory_address := x"0001";
                register_read_address := b"00" & x"01";
                instruction_inst <= opcode & memory_address & register_read_address;
             elsif sym_cntr = 80 then
                opcode := b"000001";
                memory_address := x"0001";
                register_write_address := b"10" & x"01";
                instruction_inst <= opcode & memory_address & register_write_address;
             elsif sym_cntr = 100 then
                opcode := b"000001";
                memory_address := x"0002";
                register_write_address := b"10" & x"03";
                instruction_inst <= opcode & memory_address & register_write_address;
             elsif sym_cntr = 120 then
                opcode := b"000001";
                memory_address := x"0003";
                register_write_address := b"10" & x"05";
                instruction_inst <= opcode & memory_address & register_write_address;
             elsif sym_cntr = 140 then
                opcode := b"000001";
                memory_address := x"0004";
                register_write_address := b"10" & x"07";
                instruction_inst <= opcode & memory_address & register_write_address;
             elsif sym_cntr = 160 then
                opcode := b"000001";
                memory_address := x"0005";
                register_write_address := b"10" & x"09";
                instruction_inst <= opcode & memory_address & register_write_address;
             elsif sym_cntr = 180 then
                opcode := b"000001";
                memory_address := x"0006";
                register_write_address := b"10" & x"0B";
                instruction_inst <= opcode & memory_address & register_write_address;
             elsif sym_cntr = 200 then
                opcode := b"000001";
                memory_address := x"0007";
                register_write_address := b"10" & x"0D";
                instruction_inst <= opcode & memory_address & register_write_address;
             elsif sym_cntr = 220 then
                opcode := b"000001";
                memory_address := x"0008";
                register_write_address := b"10" & x"0F";
                instruction_inst <= opcode & memory_address & register_write_address;
             elsif sym_cntr = 240 then
                opcode := b"000100";
                register_read_address := b"00" & x"00";
                accumulator_write_address := b"000001";
                systolic_array_bank_address := b"000001";
                accumulator_mode := b"01";
                instruction_inst <= opcode & register_read_address & accumulator_write_address & systolic_array_bank_address & accumulator_mode & b"00";
             elsif sym_cntr = 260 then
                opcode := b"000100";
                register_read_address := b"00" & x"01";
                accumulator_write_address := b"000001";
                systolic_array_bank_address := b"000001";
                accumulator_mode := b"00";
                instruction_inst <= opcode & register_read_address & accumulator_write_address & systolic_array_bank_address & accumulator_mode & b"00";
             elsif sym_cntr = 280 then
                opcode := b"000100";
                register_read_address := b"00" & x"01";
                accumulator_write_address := b"000010";
                systolic_array_bank_address := b"000001";
                accumulator_mode := b"01";
                instruction_inst <= opcode & register_read_address & accumulator_write_address & systolic_array_bank_address & accumulator_mode & b"00";
             elsif sym_cntr = 300 then
                opcode := b"000100";
                register_read_address := b"00" & x"00";
                accumulator_write_address := b"000001";
                systolic_array_bank_address := b"000001";
                accumulator_mode := b"00";
                instruction_inst <= opcode & register_read_address & accumulator_write_address & systolic_array_bank_address & accumulator_mode & b"00";
             elsif sym_cntr = 320 then
                opcode := b"000001";
                memory_address := x"0001";
                register_write_address :=  b"01" & x"00";
                instruction_inst <= opcode & memory_address & register_write_address;
             elsif sym_cntr = 340 then
                opcode := b"000101";
                register_write_address := b"00" & x"02";
                accumulator_read_address := b"000001";
                bias_bank_address := b"000000";
                resize_mode := b"01";
                instruction_inst <= opcode & register_write_address & accumulator_read_address & bias_bank_address & resize_mode & b"00";
             elsif sym_cntr = 360 then
                opcode := b"000011";
                register_read_address := b"00" & x"02";
                register_write_address := b"00" & x"00";
                instruction_inst <= opcode & register_read_address & register_write_address & b"000000";
             elsif sym_cntr = 380 then
                opcode := b"000010";
                memory_address := x"0002";
                register_read_address := b"10" & x"03";
                instruction_inst <= opcode & memory_address & register_read_address;
             elsif sym_cntr = 400 then
                opcode := b"000010";
                memory_address := x"0002";
                register_read_address := b"01" & x"01";
                instruction_inst <= opcode & memory_address & register_read_address;
            end if;
        end if;
    end process;

    process (clk) begin
        if rising_edge(clk) then
            if sym_cntr = 4 then
                instruction_valid_inst <= '0';
            elsif sym_cntr = 5 then
                instruction_valid_inst <= '1';
            elsif sym_cntr = 6 then
                instruction_valid_inst <= '0';
            elsif sym_cntr = 20 then
                instruction_valid_inst <= '1';
            elsif sym_cntr = 21 then
                instruction_valid_inst <= '0';
            elsif sym_cntr = 40 then
                instruction_valid_inst <= '1';
            elsif sym_cntr = 41 then
                instruction_valid_inst <= '0';
            elsif sym_cntr = 60 then
                instruction_valid_inst <= '1';
            elsif sym_cntr = 61 then
                instruction_valid_inst <= '0';
            elsif sym_cntr = 80 then
                instruction_valid_inst <= '1';
            elsif sym_cntr = 81 then
                instruction_valid_inst <= '0';
            elsif sym_cntr = 100 then
                instruction_valid_inst <= '1';
            elsif sym_cntr = 101 then
                instruction_valid_inst <= '0';
            elsif sym_cntr = 120 then
                instruction_valid_inst <= '1';
            elsif sym_cntr = 121 then
                instruction_valid_inst <= '0';
            elsif sym_cntr = 140 then
                instruction_valid_inst <= '1';
            elsif sym_cntr = 141 then
                instruction_valid_inst <= '0';
            elsif sym_cntr = 160 then
                instruction_valid_inst <= '1';
            elsif sym_cntr = 161 then
                instruction_valid_inst <= '0';

            elsif sym_cntr = 180 then
                instruction_valid_inst <= '1';
            elsif sym_cntr = 181 then
                instruction_valid_inst <= '0';
            elsif sym_cntr = 200 then
                instruction_valid_inst <= '1';
            elsif sym_cntr = 201 then
                instruction_valid_inst <= '0';
            elsif sym_cntr = 220 then
                instruction_valid_inst <= '1';
            elsif sym_cntr = 221 then
                instruction_valid_inst <= '0';
            elsif sym_cntr = 240 then
                instruction_valid_inst <= '1';
            elsif sym_cntr = 241 then
                instruction_valid_inst <= '0';
            elsif sym_cntr = 260 then
                instruction_valid_inst <= '1';
            elsif sym_cntr = 261 then
                instruction_valid_inst <= '0';
            elsif sym_cntr = 280 then
                instruction_valid_inst <= '1';
            elsif sym_cntr = 281 then
                instruction_valid_inst <= '0';
            elsif sym_cntr = 300 then
                instruction_valid_inst <= '1';
            elsif sym_cntr = 301 then
                instruction_valid_inst <= '0';
            elsif sym_cntr = 320 then
                instruction_valid_inst <= '1';
            elsif sym_cntr = 321 then
                instruction_valid_inst <= '0';
            elsif sym_cntr = 340 then
                instruction_valid_inst <= '1';
            elsif sym_cntr = 341 then
                instruction_valid_inst <= '0';
            elsif sym_cntr = 360 then
                instruction_valid_inst <= '1';
            elsif sym_cntr = 361 then
                instruction_valid_inst <= '0';
            elsif sym_cntr = 380 then
                instruction_valid_inst <= '1';
            elsif sym_cntr = 381 then
                instruction_valid_inst <= '0';
            elsif sym_cntr = 400 then
                instruction_valid_inst <= '1';
            elsif sym_cntr = 401 then
                instruction_valid_inst <= '0';
            end if;
        end if;
    end process;

    process (clk) begin
        if rising_edge(clk) then
            if sym_cntr = 4 then
                memory_write_address_out_ready_inst <= '1';
                memory_write_data_out_ready_inst <= '1';
                memory_read_address_out_ready_inst <= '1';
            end if;
        end if;
    end process;

    process (clk) begin
        if rising_edge(clk) then
            if sym_cntr = 4 then
                memory_read_data_in_valid_inst <= '0';
            elsif sym_cntr = 14 then
                memory_read_data_in_valid_inst <= '1';
            elsif sym_cntr = 15 then
                memory_read_data_in_valid_inst <= '0';
            elsif sym_cntr = 47 then
                memory_read_data_in_valid_inst <= '1';
            elsif sym_cntr = 48 then
                memory_read_data_in_valid_inst <= '0';
                
            elsif sym_cntr = 88 then
                memory_read_data_in_valid_inst <= '1';
            elsif sym_cntr = 89 then
                memory_read_data_in_valid_inst <= '0';
            elsif sym_cntr = 108 then
                memory_read_data_in_valid_inst <= '1';
            elsif sym_cntr = 109 then
                memory_read_data_in_valid_inst <= '0';
            elsif sym_cntr = 128 then
                memory_read_data_in_valid_inst <= '1';
            elsif sym_cntr = 129 then
                memory_read_data_in_valid_inst <= '0';
            elsif sym_cntr = 148 then
                memory_read_data_in_valid_inst <= '1';
            elsif sym_cntr = 149 then
                memory_read_data_in_valid_inst <= '0';
            elsif sym_cntr = 168 then
                memory_read_data_in_valid_inst <= '1';
            elsif sym_cntr = 169 then
                memory_read_data_in_valid_inst <= '0';
            elsif sym_cntr = 188 then
                memory_read_data_in_valid_inst <= '1';
            elsif sym_cntr = 189 then
                memory_read_data_in_valid_inst <= '0';
            elsif sym_cntr = 208 then
                memory_read_data_in_valid_inst <= '1';
            elsif sym_cntr = 209 then
                memory_read_data_in_valid_inst <= '0';
            elsif sym_cntr = 228 then
                memory_read_data_in_valid_inst <= '1';
            elsif sym_cntr = 229 then
                memory_read_data_in_valid_inst <= '0';
            elsif sym_cntr = 328 then
                memory_read_data_in_valid_inst <= '1';
            elsif sym_cntr = 329 then
                memory_read_data_in_valid_inst <= '0';
            /*elsif sym_cntr = 74 then
                memory_read_data_in_valid_inst <= '1';
            elsif sym_cntr = 75 then
                memory_read_data_in_valid_inst <= '0';
                
            elsif sym_cntr = 84 then
                memory_read_data_in_valid_inst <= '1';
            elsif sym_cntr = 85 then
                memory_read_data_in_valid_inst <= '0';*/
            end if;
        end if;
    end process;
    
    process (clk) begin
        if rising_edge(clk) then
            if sym_cntr = 4 then
                memory_read_data_in_inst <= (others => '0');
            elsif sym_cntr = 47 then
                memory_read_data_in_inst <= x"0101010101010101";
            elsif sym_cntr = 108 then
                memory_read_data_in_inst <= x"0202020202020202";
            elsif sym_cntr = 128 then
                memory_read_data_in_inst <= x"0303030303030303";
            elsif sym_cntr = 148 then
                memory_read_data_in_inst <= x"0404040404040404";
            elsif sym_cntr = 168 then
                memory_read_data_in_inst <= x"0505050505050505";
            elsif sym_cntr = 188 then
                memory_read_data_in_inst <= x"0606060606060606";
            elsif sym_cntr = 208 then
                memory_read_data_in_inst <= x"0707070707070707";
            elsif sym_cntr = 228 then
                memory_read_data_in_inst <= x"0808080808080808";
            elsif sym_cntr = 328 then
                memory_read_data_in_inst <= x"0101010101010101";
            end if;
        end if;
    end process;

    tb_neural_engine : entity work.neural_engine_top
        generic map(
            INSTRUCTION_LENGTH                   => INSTRUCTION_LENGTH,
            OPERATION_CODE_WIDTH                 => OPERATION_CODE_WIDTH,
            MEMORY_ADDRESS_WIDTH                 => MEMORY_ADDRESS_WIDTH,
            REGISTER_ADDRESS_WIDTH               => REGISTER_ADDRESS_WIDTH,
            REGISTER_ARRAY_DEPTH                 => REGISTER_ARRAY_DEPTH,
            CONTROL_SIGNAL_FIFO_DEPTH            => CONTROL_SIGNAL_FIFO_DEPTH,
            SYSTOLIC_ARRAY_WEIGHT_ADDRESS_WIDTH  => SYSTOLIC_ARRAY_WEIGHT_ADDRESS_WIDTH,
            BIAS_ADDRESS_WIDTH                   => BIAS_ADDRESS_WIDTH,
            BIAS_REGISTER_DEPTH                  => BIAS_REGISTER_DEPTH,
            BIAS_OUTPUT_DATA_WIDTH               => BIAS_OUTPUT_DATA_WIDTH,
            ACCUMULATOR_ADDRESS_WIDTH            => ACCUMULATOR_ADDRESS_WIDTH,
            ACCUMULATOR_DEPTH                    => ACCUMULATOR_DEPTH,
            ACCUMULATOR_OUTPUT_DATA_WIDTH        => ACCUMULATOR_OUTPUT_DATA_WIDTH,
            ACCUMULATOR_MODE_LENGTH              => ACCUMULATOR_MODE_LENGTH,
            RESIZE_MODE_LENGTH                   => RESIZE_MODE_LENGTH,
            NUM_OF_ACCUMULATOR_REGISTERS         => NUM_OF_ACCUMULATOR_REGISTERS,
            DATA_WIDTH                           => DATA_WIDTH,
            SYSTOLIC_ARRAY_SIZE                  => SYSTOLIC_ARRAY_SIZE,
            SYSTOLIC_ARRAY_OUTPUT_DATA_WIDTH     => SYSTOLIC_ARRAY_OUTPUT_DATA_WIDTH,
            SYSTOLIC_ARRAY_WEIGHT_REGISTER_DEPTH => SYSTOLIC_ARRAY_WEIGHT_REGISTER_DEPTH
        )
        port map(
            clk                            => clk,
            rst                            => rst,
            instruction_valid              => instruction_valid_inst,
            instruction_ready              => instruction_ready_inst,
            instruction                    => instruction_inst,
            memory_write_address_out_valid => memory_write_address_out_valid_inst,
            memory_write_address_out_ready => memory_write_address_out_ready_inst,
            memory_write_address_out       => memory_write_address_out_inst,
            memory_write_data_out_valid    => memory_write_data_out_valid_inst,
            memory_write_data_out_ready    => memory_write_data_out_ready_inst,
            memory_write_data_out          => memory_write_data_out_inst,
            memory_read_address_out_valid  => memory_read_address_out_valid_inst,
            memory_read_address_out_ready  => memory_read_address_out_ready_inst,
            memory_read_address_out        => memory_read_address_out_inst,
            memory_read_data_in_valid      => memory_read_data_in_valid_inst,
            memory_read_data_in_ready      => memory_read_data_in_ready_inst,
            memory_read_data_in            => memory_read_data_in_inst
        );
    

end Behavioral;
