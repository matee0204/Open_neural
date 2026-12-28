----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/23/2026 10:21:54 PM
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
use work.dependency_rules.all;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity dependency_handler is
    generic (
        NUM_OF_REGISTERS : natural := 128;
        NUM_OF_ACCUMULATOR_REGISTERS : natural := 128;
        REGISTER_ADDRESS_LENGTH : natural := 16;
        SYSTOLIC_ARRAY_WEIGHT_ADDRESS_LENGTH : natural := 1;
        BIAS_ADDRESS_LENGTH : natural := 3;
        ACCUMULATOR_ADDRESS_LENGTH : natural := 8;
        NUM_OF_VECTOR_REGISTER_BLOCKS : natural := 3;
        NUM_OF_SYSTOLIC_ARRAY_BANKS : natural := 2;
        SYSTOLIC_ARRAY_SIZE : natural := 8;

        VECTOR_REGISTER_BASE_ADDRESS : std_logic_vector(REGISTER_ADDRESS_LENGTH - 1 downto 0) := (others => '0');
        BIAS_REGISTER_BASE_ADDRESS : std_logic_vector(REGISTER_ADDRESS_LENGTH - 1 downto 0) := (others => '0');
        SYS_ARRAY_REGISTER_BASE_ADDRESS : std_logic_vector(REGISTER_ADDRESS_LENGTH - 1 downto 0) := (others => '0');

        VECTOR_REGISTER_ADDRESS_MASK : std_logic_vector(REGISTER_ADDRESS_LENGTH - 1 downto 0) := (others => '0');
        BIAS_REGISTER_ADDRESS_MASK : std_logic_vector(REGISTER_ADDRESS_LENGTH - 1 downto 0) := (others => '0');
        SYS_ARRAY_REGISTER_ADDRESS_MASK : std_logic_vector(REGISTER_ADDRESS_LENGTH - 1 downto 0) := (others => '0');

        VECTOR_REGISTER_MOD_OFFSET : std_logic_vector(REGISTER_ADDRESS_LENGTH - 1 downto 0) := (others => '0');
        BIAS_REGISTER_MOD_OFFSET : std_logic_vector(REGISTER_ADDRESS_LENGTH - 1 downto 0) := (others => '0');
        SYS_ARRAY_REGISTER_MOD_OFFSET : std_logic_vector(REGISTER_ADDRESS_LENGTH - 1 downto 0) := (others => '0')
    );
    port (
        clk : in std_logic;
        rst : in std_logic;
        
        register_read_address_pipeline_ready : in std_logic;
        register_read_address_pipeline_en : out std_logic;
        register_read_address_in_valid : in std_logic;
        register_read_address_in_ready : out std_logic;
        register_read_address_in : in std_logic_vector(REGISTER_ADDRESS_LENGTH - 1 downto 0);

        register_write_address_pipeline_ready : in std_logic;
        register_write_address_pipeline_en : out std_logic;
        register_write_address_in_valid : in std_logic;
        register_write_address_in_ready : out std_logic;
        register_write_address_in : in std_logic_vector(REGISTER_ADDRESS_LENGTH - 1 downto 0);
        
        systolic_array_selected_weight_bank_pipeline_ready : in std_logic;
        systolic_array_selected_weight_bank_pipeline_en : out std_logic;
        systolic_array_selected_weight_bank_in_valid : in std_logic;
        systolic_array_selected_weight_bank_in_ready : out std_logic;
        systolic_array_selected_weight_bank_in : in std_logic_vector(SYSTOLIC_ARRAY_WEIGHT_ADDRESS_LENGTH - 1 downto 0);

        finished_multiply_pipeline_ready : in std_logic;
        finished_bank_address_in_valid : in std_logic;
        finished_bank_address_in_ready : out std_logic;
        finished_bank_address_in : in std_logic_vector(SYSTOLIC_ARRAY_WEIGHT_ADDRESS_LENGTH - 1 downto 0);
        
        selected_bias_bank_pipeline_ready : in std_logic;
        selected_bias_bank_pipeline_en : out std_logic;
        selected_bias_bank_in_valid : in std_logic;
        selected_bias_bank_in_ready : out std_logic;
        selected_bias_bank_in : in std_logic_vector(BIAS_ADDRESS_LENGTH - 1 downto 0);
        
        register_write_back_address_pipeline_ready : in std_logic;
        register_write_back_address_valid : in std_logic;
        register_write_back_address_ready : out std_logic;
        register_write_back_address : in std_logic_vector(REGISTER_ADDRESS_LENGTH - 1 downto 0);
        
        selected_accumulator_bank_write_pipeline_ready : in std_logic;
        selected_accumulator_bank_write_pipeline_en : out std_logic;
        selected_accumulator_bank_write_in_valid : in std_logic;
        selected_accumulator_bank_write_in_ready : out std_logic;
        selected_accumulator_bank_write_in : in std_logic_vector(ACCUMULATOR_ADDRESS_LENGTH - 1 downto 0);
        
        selected_accumulator_bank_read_pipeline_ready : in std_logic;
        selected_accumulator_bank_read_pipeline_en : out std_logic;
        selected_accumulator_bank_read_in_valid : in std_logic;
        selected_accumulator_bank_read_in_ready : out std_logic;
        selected_accumulator_bank_read_in : in std_logic_vector(ACCUMULATOR_ADDRESS_LENGTH - 1 downto 0);
        
        accumulator_write_back_pipeline_ready : in std_logic;
        accumulator_write_back_address_valid : in std_logic;
        accumulator_write_back_address_ready : out std_logic;
        accumulator_write_back_address : in std_logic_vector(ACCUMULATOR_ADDRESS_LENGTH - 1 downto 0)
    );
end dependency_handler;

architecture Behavioral of dependency_handler is    
    signal vector_register_write_address_ready_from_vector_register_scoreboard : std_logic;
    signal vector_register_read_address_ready_from_vector_register_scoreboard : std_logic;
    signal selected_bias_ready_from_vector_register_scoreboard : std_logic;
    signal write_back_address_ready_from_vector_register_scoreboard : std_logic;
    signal accumulator_read_address_ready_from_accumulator_scoreboard : std_logic;
    signal accumulator_write_address_ready_from_accumulator_scoreboard : std_logic;
    signal write_back_address_ready_from_accumulator_scoreboard : std_logic;

    signal address_in_ready_from_vector_register_input_address_mapper_write : std_logic;
    signal address_out_valid_from_vector_register_input_address_mapper_write : std_logic;
    signal address_out_from_vector_register_input_address_mapper_write : std_logic_vector(REGISTER_ADDRESS_LENGTH - 1 downto 0);
    signal address_ready_to_vector_register_input_address_mapper_write : std_logic;

    signal address_in_ready_from_vector_register_input_address_mapper_read : std_logic;
    signal address_out_valid_from_vector_register_input_address_mapper_read : std_logic;
    signal address_out_from_vector_register_input_address_mapper_read : std_logic_vector(REGISTER_ADDRESS_LENGTH - 1 downto 0);
    signal address_ready_to_vector_register_input_address_mapper_read : std_logic;

    signal address_ready_to_vector_register_input_address_mapper_bias_read : std_logic;
    signal address_out_valid_from_vector_register_input_address_mapper_bias_read : std_logic;
    signal address_out_from_vector_register_input_address_mapper_bias_read : std_logic_vector(REGISTER_ADDRESS_LENGTH - 1 downto 0);

    signal address_out_valid_from_vector_register_input_address_mapper_write_back : std_logic;
    signal address_out_from_vector_register_input_address_mapper_vector_write_back : std_logic_vector(REGISTER_ADDRESS_LENGTH - 1 downto 0);

    signal selected_bank_read_ready_from_systolic_array_bank_scoreboard : std_logic;
    signal set_address_ready_from_systolic_array_bank_scoreboard : std_logic;
    
    signal data_out_ready_to_selected_accumulator_bank_read_data_delay : std_logic;
    signal data_out_valid_from_selected_accumulator_bank_read_data_delay : std_logic;
    signal data_out_from_selected_accumulator_bank_read_data_delay : std_logic_vector(ACCUMULATOR_ADDRESS_LENGTH - 1 downto 0);

    signal data_out_valid_from_accumulator_write_back_address_delay : std_logic;
    signal data_out_from_accumulator_write_back_address_delay : std_logic_vector(ACCUMULATOR_ADDRESS_LENGTH - 1 downto 0);

    signal data_out_valid_from_selected_accumulator_bank_write_data_delay : std_logic;
    signal data_out_from_selected_accumulator_bank_write_data_delay : std_logic_vector(ACCUMULATOR_ADDRESS_LENGTH - 1 downto 0);

    signal address_out_valid_from_systolic_array_finished_bank_address_delay : std_logic;
    signal address_out_from_systolic_array_finished_bank_address_delay : std_logic_vector(SYSTOLIC_ARRAY_WEIGHT_ADDRESS_LENGTH - 1 downto 0);

    signal data_out_ready_to_systolic_array_selected_bank_delay : std_logic;
    signal data_out_valid_from_systolic_array_selected_bank_delay : std_logic;
    signal data_out_from_systolic_array_selected_bank_delay : std_logic_vector(clog2(NUM_OF_SYSTOLIC_ARRAY_BANKS) - 1 downto 0);
    signal reset_address_ready_from_systolic_array_bank_scoreboard : std_logic;

    signal vector_register_scoreboard : std_logic_vector(NUM_OF_REGISTERS - 1 downto 0);
    signal accumulator_register_scoreboard : std_logic_vector(NUM_OF_ACCUMULATOR_REGISTERS - 1 downto 0);
    signal systolic_array_bank_scoreboard : data_vector(0 to NUM_OF_SYSTOLIC_ARRAY_BANKS - 1)(clog2(SYSTOLIC_ARRAY_SIZE) + 1 - 1 downto 0);

    signal address_in_ready_from_vector_register_write_address_to_systolic_array_bank_mapper : std_logic;
    signal address_out_valid_from_vector_register_write_address_to_systolic_array_bank_mapper : std_logic;
    signal address_out_from_vector_register_write_address_to_systolic_array_bank_mapper : std_logic_vector(REGISTER_ADDRESS_LENGTH - 1 downto 0);
    signal address_out_ready_to_vector_register_write_address_to_systolic_array_bank_mapper : std_logic;
    signal selected_bank_from_vector_register_write_address_to_systolic_array_bank_mapper : std_logic_vector(clog2(NUM_OF_SYSTOLIC_ARRAY_BANKS) - 1 downto 0);

    signal systolic_array_bank_write_ready_from_systolic_array_bank_scoreboard : std_logic;
begin    

    register_read_address_pipeline_en <= vector_register_read_address_ready_from_vector_register_scoreboard;
    register_write_address_pipeline_en <= systolic_array_bank_write_ready_from_systolic_array_bank_scoreboard and vector_register_write_address_ready_from_vector_register_scoreboard;
    systolic_array_selected_weight_bank_pipeline_en <= selected_bank_read_ready_from_systolic_array_bank_scoreboard;
    selected_bias_bank_pipeline_en <= selected_bias_ready_from_vector_register_scoreboard;
    selected_accumulator_bank_write_pipeline_en <= '1';
    selected_accumulator_bank_read_pipeline_en <= accumulator_read_address_ready_from_accumulator_scoreboard;

    process begin
        vector_register_read_address_ready_from_vector_register_scoreboard <= not register_read_rule(address_out_valid_from_vector_register_input_address_mapper_read,
                                                                                                     address_out_from_vector_register_input_address_mapper_read,
                                                                                                     vector_register_scoreboard)
                                                                              and not rst;

        selected_bias_ready_from_vector_register_scoreboard <= not register_read_rule(address_out_valid_from_vector_register_input_address_mapper_bias_read,
                                                                                      address_out_from_vector_register_input_address_mapper_bias_read,
                                                                                      vector_register_scoreboard)
                                                               and not rst;

        selected_bank_read_ready_from_systolic_array_bank_scoreboard <= not systolic_array_bank_read_rule(data_out_valid_from_systolic_array_selected_bank_delay,
                                                                                                          data_out_from_systolic_array_selected_bank_delay,
                                                                                                          vector_register_scoreboard(NUM_OF_SYSTOLIC_ARRAY_BANKS * SYSTOLIC_ARRAY_SIZE + to_integer(unsigned(SYS_ARRAY_REGISTER_MOD_OFFSET)) - 1
                                                                                                                                     downto to_integer(unsigned(SYS_ARRAY_REGISTER_MOD_OFFSET))),
                                                                                                          SYSTOLIC_ARRAY_SIZE)
                                                                        and not rst;

        systolic_array_bank_write_ready_from_systolic_array_bank_scoreboard <= not systolic_array_bank_write_rule(address_out_valid_from_vector_register_write_address_to_systolic_array_bank_mapper,
                                                                                                                  selected_bank_from_vector_register_write_address_to_systolic_array_bank_mapper,
                                                                                                                  systolic_array_bank_scoreboard)
                                                                               and not rst;

        accumulator_read_address_ready_from_accumulator_scoreboard <= not register_read_rule(data_out_valid_from_selected_accumulator_bank_read_data_delay,
                                                                                             data_out_from_selected_accumulator_bank_read_data_delay,
                                                                                             accumulator_register_scoreboard)
                                                                      and not rst;

    end process;

    register_write_address_in_ready <= address_in_ready_from_vector_register_input_address_mapper_write and address_in_ready_from_vector_register_write_address_to_systolic_array_bank_mapper;
    address_ready_to_vector_register_input_address_mapper_write <= vector_register_write_address_ready_from_vector_register_scoreboard and register_write_address_pipeline_ready;

    vector_register_input_address_mapper_write_inst : entity work.address_mapper
        generic map(
            ADDRESS_WIDTH             => REGISTER_ADDRESS_LENGTH,
            NUMBER_OF_REGISTER_BLOCKS => NUM_OF_VECTOR_REGISTER_BLOCKS,
            ORIG_BASE_ADDR            => SYS_ARRAY_REGISTER_BASE_ADDRESS & BIAS_REGISTER_BASE_ADDRESS & VECTOR_REGISTER_BASE_ADDRESS,
            ORIG_ADDR_MASK            => SYS_ARRAY_REGISTER_ADDRESS_MASK & BIAS_REGISTER_ADDRESS_MASK & VECTOR_REGISTER_ADDRESS_MASK,
            MOD_ADDR_OFFSET           => SYS_ARRAY_REGISTER_MOD_OFFSET & BIAS_REGISTER_MOD_OFFSET & VECTOR_REGISTER_MOD_OFFSET
        )
        port map(
            clk               => clk,
            rst               => rst,

            en                => systolic_array_bank_write_ready_from_systolic_array_bank_scoreboard,
            
            address_in_valid  => register_write_address_in_valid,
            address_in_ready  => address_in_ready_from_vector_register_input_address_mapper_write,
            address_in        => register_write_address_in,

            address_out_valid => address_out_valid_from_vector_register_input_address_mapper_write,
            address_out_ready => address_ready_to_vector_register_input_address_mapper_write,
            address_out       => address_out_from_vector_register_input_address_mapper_write
        );

    register_read_address_in_ready <= address_in_ready_from_vector_register_input_address_mapper_read;
    address_ready_to_vector_register_input_address_mapper_read <= vector_register_read_address_ready_from_vector_register_scoreboard and register_read_address_pipeline_ready;

    vector_register_input_address_mapper_read_inst : entity work.address_mapper
        generic map(
            ADDRESS_WIDTH             => REGISTER_ADDRESS_LENGTH,
            NUMBER_OF_REGISTER_BLOCKS => NUM_OF_VECTOR_REGISTER_BLOCKS,
            ORIG_BASE_ADDR            => SYS_ARRAY_REGISTER_BASE_ADDRESS & BIAS_REGISTER_BASE_ADDRESS & VECTOR_REGISTER_BASE_ADDRESS,
            ORIG_ADDR_MASK            => SYS_ARRAY_REGISTER_ADDRESS_MASK & BIAS_REGISTER_ADDRESS_MASK & VECTOR_REGISTER_ADDRESS_MASK,
            MOD_ADDR_OFFSET           => SYS_ARRAY_REGISTER_MOD_OFFSET & BIAS_REGISTER_MOD_OFFSET & VECTOR_REGISTER_MOD_OFFSET
        )
        port map(
            clk               => clk,
            rst               => rst,

            en                => '1',
            
            address_in_valid  => register_read_address_in_valid,
            address_in_ready  => address_in_ready_from_vector_register_input_address_mapper_read,
            address_in        => register_read_address_in,

            address_out_valid => address_out_valid_from_vector_register_input_address_mapper_read,
            address_out_ready => address_ready_to_vector_register_input_address_mapper_read,
            address_out       => address_out_from_vector_register_input_address_mapper_read
        );

    address_ready_to_vector_register_input_address_mapper_bias_read <= selected_bias_ready_from_vector_register_scoreboard and selected_bias_bank_pipeline_ready;

    vector_register_input_address_mapper_bias_read_inst : entity work.address_mapper
        generic map(
            ADDRESS_WIDTH             => REGISTER_ADDRESS_LENGTH,
            NUMBER_OF_REGISTER_BLOCKS => 1, -- There is only one register block, because this module handles only one address range
            ORIG_BASE_ADDR            => (others => '0'),
            ORIG_ADDR_MASK            => BIAS_REGISTER_ADDRESS_MASK,
            MOD_ADDR_OFFSET           => BIAS_REGISTER_MOD_OFFSET
        )
        port map(
            clk               => clk,
            rst               => rst,

            en                => '1',
            
            address_in_valid  => selected_bias_bank_in_valid,
            address_in_ready  => selected_bias_bank_in_ready,
            address_in        => std_logic_vector(resize(unsigned(selected_bias_bank_in), REGISTER_ADDRESS_LENGTH)),

            address_out_valid => address_out_valid_from_vector_register_input_address_mapper_bias_read,
            address_out_ready => address_ready_to_vector_register_input_address_mapper_bias_read,
            address_out       => address_out_from_vector_register_input_address_mapper_bias_read
        );

    vector_register_input_address_mapper_writeback_inst : entity work.address_mapper
        generic map(
            ADDRESS_WIDTH             => REGISTER_ADDRESS_LENGTH,
            NUMBER_OF_REGISTER_BLOCKS => NUM_OF_VECTOR_REGISTER_BLOCKS,
            ORIG_BASE_ADDR            => SYS_ARRAY_REGISTER_BASE_ADDRESS & BIAS_REGISTER_BASE_ADDRESS & VECTOR_REGISTER_BASE_ADDRESS,
            ORIG_ADDR_MASK            => SYS_ARRAY_REGISTER_ADDRESS_MASK & BIAS_REGISTER_ADDRESS_MASK & VECTOR_REGISTER_ADDRESS_MASK,
            MOD_ADDR_OFFSET           => SYS_ARRAY_REGISTER_MOD_OFFSET & BIAS_REGISTER_MOD_OFFSET & VECTOR_REGISTER_MOD_OFFSET
        )
        port map(
            clk               => clk,
            rst               => rst,

            en                => register_write_back_address_pipeline_ready,
            
            address_in_valid  => register_write_back_address_valid,
            address_in_ready  => register_write_back_address_ready,
            address_in        => register_write_back_address,

            address_out_valid => address_out_valid_from_vector_register_input_address_mapper_write_back,
            address_out_ready => write_back_address_ready_from_vector_register_scoreboard,
            address_out       => address_out_from_vector_register_input_address_mapper_vector_write_back
        );

    vector_register_scoreboard_inst : entity work.scoreboard_module
        generic map (
            NUM_OF_REGISTERS => NUM_OF_REGISTERS,
            ADDRESS_LENGTH => REGISTER_ADDRESS_LENGTH
        )
        port map (
            clk => clk,
            rst => rst,
            
            set_address_valid => address_out_valid_from_vector_register_input_address_mapper_write,
            set_address_ready => vector_register_write_address_ready_from_vector_register_scoreboard,
            set_address => address_out_from_vector_register_input_address_mapper_write,
            
            reset_address_valid => address_out_valid_from_vector_register_input_address_mapper_write_back,
            reset_address_ready => write_back_address_ready_from_vector_register_scoreboard,
            reset_address => address_out_from_vector_register_input_address_mapper_vector_write_back,

            scoreboard_out => vector_register_scoreboard
        );

    selected_accumulator_bank_write_data_delay : entity work.data_delay
        generic map(
            DATA_LENGTH  => ACCUMULATOR_ADDRESS_LENGTH,
            DELAY_LENGTH => 1
        )
        port map(
            clk            => clk,
            rst            => rst,

            input_en       => '1',

            data_in_valid  => selected_accumulator_bank_write_in_valid,
            data_in_ready  => selected_accumulator_bank_write_in_ready,
            data_in        => selected_accumulator_bank_write_in,

            data_out_valid => data_out_valid_from_selected_accumulator_bank_write_data_delay,
            data_out_ready => selected_accumulator_bank_write_pipeline_ready, -- Disabling accumulator write because of scoreboard is not needed, because there is only one pipeline that writes it
            data_out       => data_out_from_selected_accumulator_bank_write_data_delay
        );

    data_out_ready_to_selected_accumulator_bank_read_data_delay <= accumulator_read_address_ready_from_accumulator_scoreboard and selected_accumulator_bank_read_pipeline_ready;

    selected_accumulator_bank_read_data_delay : entity work.data_delay
        generic map(
            DATA_LENGTH  => ACCUMULATOR_ADDRESS_LENGTH,
            DELAY_LENGTH => 1
        )
        port map(
            clk            => clk,
            rst            => rst,

            input_en       => '1',

            data_in_valid  => selected_accumulator_bank_read_in_valid,
            data_in_ready  => selected_accumulator_bank_read_in_ready,
            data_in        => selected_accumulator_bank_read_in,
            
            data_out_valid => data_out_valid_from_selected_accumulator_bank_read_data_delay,
            data_out_ready => data_out_ready_to_selected_accumulator_bank_read_data_delay,
            data_out       => data_out_from_selected_accumulator_bank_read_data_delay
        );

    accumulator_write_back_address_delay : entity work.data_delay
        generic map(
            DATA_LENGTH  => ACCUMULATOR_ADDRESS_LENGTH,
            DELAY_LENGTH => 1
        )
        port map(
            clk            => clk,
            rst            => rst,

            input_en       => accumulator_write_back_pipeline_ready,

            data_in_valid  => accumulator_write_back_address_valid,
            data_in_ready  => accumulator_write_back_address_ready,
            data_in        => accumulator_write_back_address,

            data_out_valid => data_out_valid_from_accumulator_write_back_address_delay,
            data_out_ready => write_back_address_ready_from_accumulator_scoreboard,
            data_out       => data_out_from_accumulator_write_back_address_delay
        );

    accumulator_scoreboard_inst : entity work.scoreboard_module
        generic map (
            NUM_OF_REGISTERS => NUM_OF_ACCUMULATOR_REGISTERS,
            ADDRESS_LENGTH => ACCUMULATOR_ADDRESS_LENGTH
        )
        port map (
            clk => clk,
            rst => rst,
            
            set_address_valid => data_out_valid_from_selected_accumulator_bank_write_data_delay,
            set_address_ready => accumulator_write_address_ready_from_accumulator_scoreboard,
            set_address => data_out_from_selected_accumulator_bank_write_data_delay,
            
            reset_address_valid => data_out_valid_from_accumulator_write_back_address_delay,
            reset_address_ready => write_back_address_ready_from_accumulator_scoreboard,
            reset_address => data_out_from_accumulator_write_back_address_delay,

            scoreboard_out => accumulator_register_scoreboard
        );
    
    -- There is no need to use set_address_ready_from_systolic_array_bank_scoreboard because we don't want to disable systolic array during multiply operation
    data_out_ready_to_systolic_array_selected_bank_delay <= systolic_array_selected_weight_bank_pipeline_ready;

    systolic_array_selected_bank_delay_inst : entity work.data_delay
        generic map(
            DATA_LENGTH  => SYSTOLIC_ARRAY_WEIGHT_ADDRESS_LENGTH,
            DELAY_LENGTH => 1
        )
        port map(
            clk            => clk,
            rst            => rst,

            input_en       => selected_bank_read_ready_from_systolic_array_bank_scoreboard,

            data_in_valid  => systolic_array_selected_weight_bank_in_valid,
            data_in_ready  => systolic_array_selected_weight_bank_in_ready,
            data_in        => systolic_array_selected_weight_bank_in,

            data_out_valid => data_out_valid_from_systolic_array_selected_bank_delay,
            data_out_ready => data_out_ready_to_systolic_array_selected_bank_delay,
            data_out       => data_out_from_systolic_array_selected_bank_delay
        );

    systolic_array_finished_bank_address_delay_inst : entity work.data_delay
        generic map(
            DATA_LENGTH  => SYSTOLIC_ARRAY_WEIGHT_ADDRESS_LENGTH,
            DELAY_LENGTH => 1
        )
        port map(
            clk               => clk,
            rst               => rst,

            input_en          => finished_multiply_pipeline_ready,

            data_in_valid     => finished_bank_address_in_valid,
            data_in_ready     => finished_bank_address_in_ready,
            data_in           => finished_bank_address_in,

            data_out_valid    => address_out_valid_from_systolic_array_finished_bank_address_delay,
            data_out_ready    => reset_address_ready_from_systolic_array_bank_scoreboard,
            data_out          => address_out_from_systolic_array_finished_bank_address_delay
        );

    systolic_array_bank_scoreboard_inst : entity work.scoreboard_counter_module
        generic map(
            NUM_OF_REGISTERS => NUM_OF_SYSTOLIC_ARRAY_BANKS,
            ADDRESS_LENGTH   => SYSTOLIC_ARRAY_WEIGHT_ADDRESS_LENGTH,
            COUNTER_SIZE => clog2(SYSTOLIC_ARRAY_SIZE) + 1
        )
        port map(
            clk                     => clk,
            rst                     => rst,

            set_address_valid       => data_out_valid_from_systolic_array_selected_bank_delay,
            set_address_ready       => set_address_ready_from_systolic_array_bank_scoreboard,
            set_address             => data_out_from_systolic_array_selected_bank_delay,

            reset_address_valid     => address_out_valid_from_systolic_array_finished_bank_address_delay,
            reset_address_ready     => reset_address_ready_from_systolic_array_bank_scoreboard,
            reset_address           => address_out_from_systolic_array_finished_bank_address_delay,

            scoreboard_out          => systolic_array_bank_scoreboard
        );

    address_out_ready_to_vector_register_write_address_to_systolic_array_bank_mapper <= systolic_array_bank_write_ready_from_systolic_array_bank_scoreboard and register_write_address_pipeline_ready;
    selected_bank_from_vector_register_write_address_to_systolic_array_bank_mapper <= address_out_from_vector_register_write_address_to_systolic_array_bank_mapper(clog2(NUM_OF_SYSTOLIC_ARRAY_BANKS * SYSTOLIC_ARRAY_SIZE) downto clog2(SYSTOLIC_ARRAY_SIZE));

    vector_register_write_address_to_systolic_array_bank_mapper_inst : entity work.address_mapper
        generic map(
            ADDRESS_WIDTH             => REGISTER_ADDRESS_LENGTH,
            NUMBER_OF_REGISTER_BLOCKS => 1,
            ORIG_BASE_ADDR            => SYS_ARRAY_REGISTER_BASE_ADDRESS,
            ORIG_ADDR_MASK            => SYS_ARRAY_REGISTER_ADDRESS_MASK,
            MOD_ADDR_OFFSET           => (others => '0')
        )
        port map(
            clk               => clk,
            rst               => rst,

            en                => '1',

            address_in_valid  => register_write_address_in_valid,
            address_in_ready  => address_in_ready_from_vector_register_write_address_to_systolic_array_bank_mapper,
            address_in        => register_write_address_in,

            address_out_valid => address_out_valid_from_vector_register_write_address_to_systolic_array_bank_mapper,
            address_out_ready => address_out_ready_to_vector_register_write_address_to_systolic_array_bank_mapper,
            address_out       => address_out_from_vector_register_write_address_to_systolic_array_bank_mapper
        );
    

end Behavioral;
