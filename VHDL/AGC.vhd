----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 02/20/2026 09:58:39 PM
-- Design Name: 
-- Module Name: AGC - Behavioral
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

entity AGC is
    Port 
        ( 
            i_clk        : in STD_LOGIC;
            i_reset      : in STD_LOGIC;
            i_tdata      : in STD_LOGIC_VECTOR (31 downto 0); -- Q & I
            i_tvalid     : in STD_LOGIC;
            i_ref        : in STD_LOGIC_VECTOR (15 downto 0);
            i_mu         : in STD_LOGIC_VECTOR (15 downto 0);
            o_tdata      : out STD_LOGIC_VECTOR (31 downto 0);
            o_tvalid     : out STD_LOGIC
        );
    attribute direct_reset : string;
    attribute direct_reset of i_reset: signal is "yes";
end AGC;


architecture Behavioral of AGC is
--=============================================
--      information
--=============================================
--  i_tdata  is (1,15) between (-1,1)
--  i_ref    is (6,10) between (-32,31.999) 
--  i_mu     is (1,15) between (0,1) 
--  o_tdata  is (7,9) between (-32,31.999) 


--  s_e      is (15,18) checked in matlab less than 1024 it is truncated to (10,7) from matlab code it is not going to be more than 1024.
--  s_temp   is (7,25) checked in matlab less than 10 temp= mu * error   mu is (1,15) and error is truncated to (10,7)
--=============================================
--      Type decleration
--=============================================
Type STD_Array_16 is array (natural range <>) of STD_LOGIC_VECTOR(15 DOWNTO 0) ;

--=============================================
--      Signal decleration
--=============================================


 Signal           s_reg_tdata       		:   STD_LOGIC_VECTOR (31 downto 0);
 Signal           s_reg_tvalid      		:   STD_LOGIC_VECTOR(31 DOWNTO 0);
 Signal           s_reg_ref         		:   STD_LOGIC_VECTOR (15 downto 0);
 Signal           s_reg_mu          		:   STD_LOGIC_VECTOR (15 downto 0);
                                        
                                        
                                        
Signal            s_y_i                     :	Signed(31 DOWNTO 0)                := (Others=>'0');
Signal            s_y_q                     :	Signed(31 DOWNTO 0)                := (Others=>'0');
Signal            s_gain                    :	Signed(15 DOWNTO 0)                := to_signed(1024,16);
Signal            s_A2                    	:	Signed(31 DOWNTO 0)                := (Others=>'0');
Signal            s_B2                    	:	Signed(31 DOWNTO 0)                := (Others=>'0');
Signal            s_mag			            :	SIGNED(32 DOWNTO 0)      		   := (Others=>'0');
Signal            s_e                       :	Signed(32 DOWNTO 0)                := (Others=>'0');
Signal            s_temp                    :	Signed(32 DOWNTO 0)                := (Others=>'0');
    
  
begin



input_register_process: process(i_clk)
begin
    if rising_edge(i_clk)   then
        s_reg_tdata     <= i_tdata ;
        s_reg_tvalid    <= s_reg_tvalid(30 DOWNTO 0) & i_tvalid;
        s_reg_ref       <= i_ref   ;
        s_reg_mu        <= i_mu    ;    
    end if;
end process input_register_process;


Matlab_for_process: process(i_clk)
begin
    if rising_edge(i_clk)   then
        if i_reset='1'  then
            s_y_i	<=(Others=>'0');
            s_y_q	<=(Others=>'0');
            s_A2	<=(Others=>'0');	
            s_B2	<=(Others=>'0');	
            s_mag	<=(Others=>'0');
            s_e		<=(Others=>'0');	
            s_temp  <=(Others=>'0');
            s_gain  <=to_signed(1024,16);
        else  
            if    s_reg_tvalid(0)= '1'     then
                s_y_i		<=		s_gain 					                      * 		signed (s_reg_tdata(15 DOWNTO 0));
                s_y_q		<=		s_gain 					                      * 		signed (s_reg_tdata(31 DOWNTO 16));
                s_A2		<=		s_y_i(31 DOWNTO 16) 	                      * 		s_y_i(31 DOWNTO 16);
                s_B2		<=		s_y_q(31 DOWNTO 16) 	                      * 		s_y_q(31 DOWNTO 16);
                s_mag		<= 		resize(s_A2,33) 		                      + 		resize(s_B2,33);
                --====================================================
                --  the fraction bits have to be in line to add or minus so shift is necessary
                --  s_reg_ref is 6,10 and s_mag is (15,18)  ====> 6,10 mean => 6 bit integer and 10 bit fractions
                --====================================================                
                s_e			<= 		shift_left(resize(signed(s_reg_ref), 33), 8)  - 		s_mag; 
                s_temp		<= 		signed(s_reg_mu)		                      * 		s_e(27 DOWNTO 11) ;
                s_gain		<= 		s_gain 					                      + 		s_temp(27 DOWNTO 12);
            end if;
        end if;
    end if;
end process Matlab_for_process;

output_register_process: process(i_clk)
begin
    if rising_edge(i_clk)   then
         --====================================================
        --  y is 7,25 we want to truncate it into 16 bit ===> 7,9
        --  s_reg_ref is 6,10 and s_mag is (15,18)  ====> 6,10 mean => 6 bit integer and 10 bit fractions
        --====================================================    
        o_tdata     <= STD_LOGIC_VECTOR(s_y_q( 31 DOWNTO 16) & s_y_i(31 DOWNTO 16));
        o_tvalid    <= s_reg_tvalid(6);
    end if;

end process output_register_process;






end Behavioral;









