-------------------------------------------------------------------------------
-- Top-level processor component
--
-- Ports:
--   - clk [in]  : clock signal
--   - rst [in]  : reset signal
--
--   - ram_addr [out] : memory address
--   - ram_din  [out] : data input to memory
--   - ram_dout [in]  : data output from memory
--   - ram_we   [out] : write enable signal for memory
-------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.numeric_std.all; 

entity proc is
  port ( clk : in  std_logic;
         rst : in  std_logic;
         
         ram_addr : out std_logic_vector(15 downto 0);
         ram_din  : out std_logic_vector(15 downto 0);
         ram_dout : in  std_logic_vector(15 downto 0);
         ram_we   : out std_logic );
end entity;

architecture arch of proc is
  component instr_reg is
   port ( clk : in  std_logic;
          ce  : in  std_logic;
          rst : in  std_logic;

          instr : in  std_logic_vector(15 downto 0);
          cond  : out std_logic_vector(3 downto 0);
          op    : out std_logic_vector(3 downto 0);
          updt  : out std_logic;
          imm   : out std_logic;
          val   : out std_logic_vector(5 downto 0) );
  end component;

  component status_reg is
   port ( clk : in  std_logic;
          ce  : in  std_logic;
          rst : in  std_logic;

          i : in  std_logic_vector(3 downto 0);
          o : out std_logic_vector(3 downto 0) );
  end component;

  component reg_file is
    port ( clk : in  std_logic;
           rst : in  std_logic;

           acc_out : out std_logic_vector(15 downto 0);
           acc_ce  : in  std_logic;

           pc_out : out std_logic_vector(15 downto 0);
           pc_ce  : in  std_logic;
           rpc_ce : in  std_logic;

           rx_num : in  std_logic_vector(5 downto 0);
           rx_out : out std_logic_vector(15 downto 0);
           rx_ce  : in  std_logic;

           din : in  std_logic_vector(15 downto 0) );
  end component;

  component alu is
    port ( op : in  std_logic_vector(3 downto 0);
           i1 : in  std_logic_vector(15 downto 0);
           i2 : in  std_logic_vector(15 downto 0);
           o  : out std_logic_vector(15 downto 0);
           st : out std_logic_vector(3 downto 0) );
  end component;

  component control is
    port ( clk : in  std_logic;
           rst : in  std_logic;

           status     : in  std_logic_vector(3 downto 0);
           instr_cond : in  std_logic_vector(3 downto 0);
           instr_op   : in  std_logic_vector(3 downto 0);
           instr_updt : in  std_logic;

           instr_ce  : out std_logic;
           status_ce : out std_logic;
           acc_ce    : out std_logic;
           pc_ce     : out std_logic;
           rpc_ce    : out std_logic;
           rx_ce     : out std_logic;

           ram_we : out std_logic;

           sel_ram_addr : out std_logic;
           sel_op1      : out std_logic;
           sel_rf_din   : out std_logic_vector(1 downto 0) );
  end component;
  
  component mux2 is
    Port ( a : in STD_LOGIC_VECTOR(15 downto 0);
           b : in  STD_LOGIC_VECTOR(15 downto 0);
           e : in  STD_LOGIC;
           s : out  STD_LOGIC_VECTOR(15 downto 0));
  end component;
  
  component mux4 is
    Port ( a : in  STD_LOGIC_VECTOR(15 downto 0);
           b : in  STD_LOGIC_VECTOR(15 downto 0);
           c : in  STD_LOGIC_VECTOR(15 downto 0);
           e : in  STD_LOGIC_VECTOR (1 downto 0);
           s : out  STD_LOGIC_VECTOR(15 downto 0));
  end component;
  
  component bascule is
    Port ( a : in  STD_LOGIC_VECTOR (15 downto 0);
           rst : in  STD_LOGIC;
           clk : in  STD_LOGIC;
           s : out  STD_LOGIC_VECTOR (15 downto 0));
  end component;
  
  signal s_instr_ce,s_status_ce,s_acc_ce,s_updt,s_pc_ce,s_rpc_ce,s_imm,s_sel_op1,s_rx_ce,s_sel_ram_addr : STD_LOGIC;
  signal  s_sel_rf_din: STD_LOGIC_VECTOR(1 downto 0);
  signal s_op,s_cond,s_st,s_status: STD_LOGIC_VECTOR(3 downto 0);
  signal s_val: STD_LOGIC_VECTOR(5 downto 0);
  signal s_acc_out,s_op1,s_op2,se_op1,se_op2,s_pc_out,s_rx_out,s_res,pc,s_o,s_din,sval : STD_LOGIC_VECTOR(15 downto 0);
  signal tpc: unsigned(15 downto 0);
begin
tpc <= unsigned(s_pc_out)+1;
pc <= std_logic_vector(tpc);
sval <= "0000000000" & s_val;
uinstr_reg : instr_reg port map(clk,s_instr_ce,rst,ram_dout,s_cond,s_op,s_updt,s_imm,s_val);
umux4 : mux4 port map(s_res,ram_dout,pc,s_sel_rf_din,s_din);
ustatus_reg: status_reg port map(clk,s_status_ce,rst,s_st,s_status);
ureg_file : reg_file port map(clk, rst,s_acc_out,s_acc_ce,s_pc_out,s_pc_ce,s_rpc_ce,s_val,s_rx_out,s_rx_ce,s_din);

umux2_1 : mux2 port map(s_rx_out,sval,s_imm,se_op2);
umux2_2 : mux2 port map(s_acc_out,s_pc_out,s_sel_op1,se_op1);
umux2_3 : mux2 port map(s_pc_out,s_op2,s_sel_ram_addr,ram_addr);


bascule_1 : bascule  port map(se_op2,rst,clk,s_op2); 
bascule_2 : bascule  port map(se_op1,rst,clk,s_op1); 


ualu : alu port map(s_op,s_op1,s_op2,s_o,s_st);

bascule_3 : bascule  port map(s_o,rst,clk,s_res); 


ucontrol : control port map(clk, rst,s_status,s_cond,s_op,s_updt,s_instr_ce,s_status_ce,s_acc_ce,s_pc_ce,s_rpc_ce,s_rx_ce,ram_we,s_sel_ram_addr,s_sel_op1,s_sel_rf_din);
ram_din <= s_op1;



end architecture;
