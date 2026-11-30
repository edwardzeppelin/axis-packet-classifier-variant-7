LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY tb_axis_packet_classifier IS
END ENTITY tb_axis_packet_classifier;

ARCHITECTURE sim OF tb_axis_packet_classifier IS
  CONSTANT C_CLK_PERIOD : TIME := 10 ns;

  SIGNAL clk   : STD_LOGIC := '0';
  SIGNAL rst_n : STD_LOGIC := '0';

  SIGNAL s_axi_awaddr  : STD_LOGIC_VECTOR(11 DOWNTO 0) := (OTHERS => '0');
  SIGNAL s_axi_awprot  : STD_LOGIC_VECTOR(2 DOWNTO 0)  := (OTHERS => '0');
  SIGNAL s_axi_awvalid : STD_LOGIC                     := '0';
  SIGNAL s_axi_awready : STD_LOGIC;
  SIGNAL s_axi_wdata   : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
  SIGNAL s_axi_wstrb   : STD_LOGIC_VECTOR(3 DOWNTO 0)  := (OTHERS => '0');
  SIGNAL s_axi_wvalid  : STD_LOGIC                     := '0';
  SIGNAL s_axi_wready  : STD_LOGIC;
  SIGNAL s_axi_bresp   : STD_LOGIC_VECTOR(1 DOWNTO 0);
  SIGNAL s_axi_bvalid  : STD_LOGIC;
  SIGNAL s_axi_bready  : STD_LOGIC                     := '0';
  SIGNAL s_axi_araddr  : STD_LOGIC_VECTOR(11 DOWNTO 0) := (OTHERS => '0');
  SIGNAL s_axi_arprot  : STD_LOGIC_VECTOR(2 DOWNTO 0)  := (OTHERS => '0');
  SIGNAL s_axi_arvalid : STD_LOGIC                     := '0';
  SIGNAL s_axi_arready : STD_LOGIC;
  SIGNAL s_axi_rdata   : STD_LOGIC_VECTOR(31 DOWNTO 0);
  SIGNAL s_axi_rresp   : STD_LOGIC_VECTOR(1 DOWNTO 0);
  SIGNAL s_axi_rvalid  : STD_LOGIC;
  SIGNAL s_axi_rready  : STD_LOGIC := '0';

  SIGNAL s_axis_tdata  : STD_LOGIC_VECTOR(127 DOWNTO 0) := (OTHERS => '0');
  SIGNAL s_axis_tkeep  : STD_LOGIC_VECTOR(15 DOWNTO 0)  := (OTHERS => '0');
  SIGNAL s_axis_tuser  : STD_LOGIC_VECTOR(15 DOWNTO 0)  := (OTHERS => '0');
  SIGNAL s_axis_tlast  : STD_LOGIC                      := '0';
  SIGNAL s_axis_tvalid : STD_LOGIC                      := '0';
  SIGNAL s_axis_tready : STD_LOGIC;

  SIGNAL m_axis_0_tdata  : STD_LOGIC_VECTOR(127 DOWNTO 0);
  SIGNAL m_axis_0_tkeep  : STD_LOGIC_VECTOR(15 DOWNTO 0);
  SIGNAL m_axis_0_tuser  : STD_LOGIC_VECTOR(15 DOWNTO 0);
  SIGNAL m_axis_0_tlast  : STD_LOGIC;
  SIGNAL m_axis_0_tvalid : STD_LOGIC;
  SIGNAL m_axis_0_tready : STD_LOGIC := '0';

  SIGNAL m_axis_1_tdata  : STD_LOGIC_VECTOR(127 DOWNTO 0);
  SIGNAL m_axis_1_tkeep  : STD_LOGIC_VECTOR(15 DOWNTO 0);
  SIGNAL m_axis_1_tuser  : STD_LOGIC_VECTOR(15 DOWNTO 0);
  SIGNAL m_axis_1_tlast  : STD_LOGIC;
  SIGNAL m_axis_1_tvalid : STD_LOGIC;
  SIGNAL m_axis_1_tready : STD_LOGIC := '0';

  SIGNAL m_axis_2_tdata  : STD_LOGIC_VECTOR(127 DOWNTO 0);
  SIGNAL m_axis_2_tkeep  : STD_LOGIC_VECTOR(15 DOWNTO 0);
  SIGNAL m_axis_2_tuser  : STD_LOGIC_VECTOR(15 DOWNTO 0);
  SIGNAL m_axis_2_tlast  : STD_LOGIC;
  SIGNAL m_axis_2_tvalid : STD_LOGIC;
  SIGNAL m_axis_2_tready : STD_LOGIC := '0';

  SIGNAL m_axis_3_tdata  : STD_LOGIC_VECTOR(127 DOWNTO 0);
  SIGNAL m_axis_3_tkeep  : STD_LOGIC_VECTOR(15 DOWNTO 0);
  SIGNAL m_axis_3_tuser  : STD_LOGIC_VECTOR(15 DOWNTO 0);
  SIGNAL m_axis_3_tlast  : STD_LOGIC;
  SIGNAL m_axis_3_tvalid : STD_LOGIC;
  SIGNAL m_axis_3_tready : STD_LOGIC := '0';

  SIGNAL m_axis_event_tdata  : STD_LOGIC_VECTOR(31 DOWNTO 0);
  SIGNAL m_axis_event_tkeep  : STD_LOGIC_VECTOR(3 DOWNTO 0);
  SIGNAL m_axis_event_tlast  : STD_LOGIC;
  SIGNAL m_axis_event_tvalid : STD_LOGIC;
  SIGNAL m_axis_event_tready : STD_LOGIC := '0';

BEGIN
  dut : ENTITY work.dut_dcp
    PORT MAP(
      clk                 => clk,
      rst_n               => rst_n,
      s_axi_awaddr        => s_axi_awaddr,
      s_axi_awprot        => s_axi_awprot,
      s_axi_awvalid       => s_axi_awvalid,
      s_axi_awready       => s_axi_awready,
      s_axi_wdata         => s_axi_wdata,
      s_axi_wstrb         => s_axi_wstrb,
      s_axi_wvalid        => s_axi_wvalid,
      s_axi_wready        => s_axi_wready,
      s_axi_bresp         => s_axi_bresp,
      s_axi_bvalid        => s_axi_bvalid,
      s_axi_bready        => s_axi_bready,
      s_axi_araddr        => s_axi_araddr,
      s_axi_arprot        => s_axi_arprot,
      s_axi_arvalid       => s_axi_arvalid,
      s_axi_arready       => s_axi_arready,
      s_axi_rdata         => s_axi_rdata,
      s_axi_rresp         => s_axi_rresp,
      s_axi_rvalid        => s_axi_rvalid,
      s_axi_rready        => s_axi_rready,
      s_axis_tdata        => s_axis_tdata,
      s_axis_tkeep        => s_axis_tkeep,
      s_axis_tuser        => s_axis_tuser,
      s_axis_tlast        => s_axis_tlast,
      s_axis_tvalid       => s_axis_tvalid,
      s_axis_tready       => s_axis_tready,
      m_axis_0_tdata      => m_axis_0_tdata,
      m_axis_0_tkeep      => m_axis_0_tkeep,
      m_axis_0_tuser      => m_axis_0_tuser,
      m_axis_0_tlast      => m_axis_0_tlast,
      m_axis_0_tvalid     => m_axis_0_tvalid,
      m_axis_0_tready     => m_axis_0_tready,
      m_axis_1_tdata      => m_axis_1_tdata,
      m_axis_1_tkeep      => m_axis_1_tkeep,
      m_axis_1_tuser      => m_axis_1_tuser,
      m_axis_1_tlast      => m_axis_1_tlast,
      m_axis_1_tvalid     => m_axis_1_tvalid,
      m_axis_1_tready     => m_axis_1_tready,
      m_axis_2_tdata      => m_axis_2_tdata,
      m_axis_2_tkeep      => m_axis_2_tkeep,
      m_axis_2_tuser      => m_axis_2_tuser,
      m_axis_2_tlast      => m_axis_2_tlast,
      m_axis_2_tvalid     => m_axis_2_tvalid,
      m_axis_2_tready     => m_axis_2_tready,
      m_axis_3_tdata      => m_axis_3_tdata,
      m_axis_3_tkeep      => m_axis_3_tkeep,
      m_axis_3_tuser      => m_axis_3_tuser,
      m_axis_3_tlast      => m_axis_3_tlast,
      m_axis_3_tvalid     => m_axis_3_tvalid,
      m_axis_3_tready     => m_axis_3_tready,
      m_axis_event_tdata  => m_axis_event_tdata,
      m_axis_event_tkeep  => m_axis_event_tkeep,
      m_axis_event_tlast  => m_axis_event_tlast,
      m_axis_event_tvalid => m_axis_event_tvalid,
      m_axis_event_tready => m_axis_event_tready
    );

  p_clock : PROCESS
  BEGIN
    clk <= '0';
    WAIT FOR C_CLK_PERIOD / 2;
    clk <= '1';
    WAIT FOR C_CLK_PERIOD / 2;
  END PROCESS p_clock;

  p_reset : PROCESS
  BEGIN
    rst_n <= '0';
    WAIT FOR 205 ns;
    WAIT UNTIL falling_edge(clk);
    rst_n <= '1';
    WAIT;
  END PROCESS p_reset;
END ARCHITECTURE sim;
