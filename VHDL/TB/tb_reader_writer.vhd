library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_reader_writer is
end entity;

architecture test of tb_reader_writer is

    constant CLK_PERIOD : time := 10 ns;
    constant DATA_WIDTH : integer := 16;

    signal clk     : std_logic := '0';
    signal rst     : std_logic := '1';

    -- Signals to connect reader and writer
    signal tdata   : std_logic_vector(2*DATA_WIDTH-1 downto 0);
    signal tvalid  : std_logic;

begin

    -- Clock generation
    clk_process : process
    begin
        while now < 2 ms loop
            clk <= '0';
            wait for CLK_PERIOD / 2;
            clk <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
        wait;
    end process;

    -- Reset generation
    rst_process : process
    begin
        rst <= '1';
        wait for 30 ns;
        rst <= '0';
        wait;
    end process;

    -- Instantiate the file_reader
    reader_inst : entity work.file_reader
        generic map (
            FILENAME    => "D:/Git12_AGC/VIVADO_AGC/AGC/SRC/TB/input.txt",
            DATA_WIDTH  => DATA_WIDTH,
            INTERVAL    => 100
        )
        port map (
            clk     => clk,
            rst     => rst,
            tdata   => tdata,
            tvalid  => tvalid
        );

AGC_INS: entity work.AGC  
   Port map( 
          i_clk        =>  clk,-- in STD_LOGIC;
          i_reset      =>  rst,-- in STD_LOGIC;
          i_tdata      =>  tdata,-- in STD_LOGIC_VECTOR (31 downto 0); -- Q & I
          i_tvalid     =>  tvalid,-- in STD_LOGIC;
          i_ref        =>  STD_LOGIC_VECTOR(to_signed(10,16)),--  i_ref is (6,10) --> (0.1^2)*2^10= 4096
          i_mu         =>  STD_LOGIC_VECTOR(to_signed(51,16)),-- mu is (1,15) (0.05)*2^10= 51
          o_tdata      =>  open,-- out STD_LOGIC_VECTOR (15 downto 0);
          o_tvalid     =>  open-- out STD_LOGIC);
           );
--=============================================
--      information
--=============================================
--  i_tdata  is (1,15) between (-1,1)
--  i_ref    is (6,10) between (-32,31.999) 
--  i_mu     is (1,15) between (0,1) 
--  o_tdata  is (7,9) between (-32,31.999) 

    -- -- Instantiate the file_writer
   -- writer_inst : entity work.file_writer
       -- generic map (
           -- FILENAME    => "D:/Git5/output_data.txt",
           -- DATA_WIDTH  => DATA_WIDTH
       -- )
       -- port map (
           -- clk     => clk,
           -- rst     => rst,
           -- tdata   => tdata,
           -- tvalid  => tvalid
       -- );

end architecture;
