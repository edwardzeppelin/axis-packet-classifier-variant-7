------------------------------------------------------------------------------
-- Self-checking TB : AXIS Packet Classifier (variant 07), netlist dut_dcp
-- VHDL-93, Vivado xsim. Весь тест-план за один запуск.
-- Строковые литералы только ASCII (кириллица допустима лишь в комментариях).
------------------------------------------------------------------------------
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;
USE ieee.math_real.ALL;

ENTITY tb_axis_packet_classifier IS
END ENTITY tb_axis_packet_classifier;

ARCHITECTURE sim OF tb_axis_packet_classifier IS

  CONSTANT C_CLK_PERIOD : TIME    := 10 ns;
  CONSTANT C_MAX_WORDS  : NATURAL := 160;   -- > 128: хвост при overflow
  CONSTANT C_NO_PORT    : NATURAL := 99;

  TYPE t_axis_word IS RECORD
    data : STD_LOGIC_VECTOR(127 DOWNTO 0);
    keep : STD_LOGIC_VECTOR(15 DOWNTO 0);
    user : STD_LOGIC_VECTOR(15 DOWNTO 0);
    last : STD_LOGIC;
  END RECORD;
  TYPE t_words IS ARRAY (NATURAL RANGE <>) OF t_axis_word;
  CONSTANT C_WORD_IDLE : t_axis_word :=
    (data => (OTHERS => '0'), keep => (OTHERS => '0'),
     user => (OTHERS => '0'), last => '0');

  TYPE t_bytes IS ARRAY (NATURAL RANGE <>) OF STD_LOGIC_VECTOR(7 DOWNTO 0);

  TYPE t_rule IS RECORD
    en    : STD_LOGIC;
    eth_v : STD_LOGIC_VECTOR(15 DOWNTO 0);
    eth_m : STD_LOGIC_VECTOR(15 DOWNTO 0);
    prt_v : STD_LOGIC_VECTOR(7 DOWNTO 0);
    prt_m : STD_LOGIC_VECTOR(7 DOWNTO 0);
    dst_v : STD_LOGIC_VECTOR(15 DOWNTO 0);
    dst_m : STD_LOGIC_VECTOR(15 DOWNTO 0);
    route : STD_LOGIC_VECTOR(1 DOWNTO 0);
    drop  : STD_LOGIC;
    cls   : STD_LOGIC_VECTOR(7 DOWNTO 0);
  END RECORD;
  TYPE t_nat4 IS ARRAY (0 TO 3) OF NATURAL;
  TYPE t_regfile IS ARRAY (NATURAL RANGE <>) OF STD_LOGIC_VECTOR(31 DOWNTO 0);

  TYPE t_hdr IS RECORD
    valid : BOOLEAN;
    et    : STD_LOGIC_VECTOR(15 DOWNTO 0);
    proto : STD_LOGIC_VECTOR(7 DOWNTO 0);
    dport : STD_LOGIC_VECTOR(15 DOWNTO 0);
  END RECORD;

  ---------------- сигналы DUT ----------------
  SIGNAL clk   : STD_LOGIC := '0';
  SIGNAL rst_n : STD_LOGIC := '0';
  SIGNAL s_axi_awaddr  : STD_LOGIC_VECTOR(11 DOWNTO 0) := (OTHERS => '0');
  SIGNAL s_axi_awprot  : STD_LOGIC_VECTOR(2 DOWNTO 0)  := (OTHERS => '0');
  SIGNAL s_axi_awvalid : STD_LOGIC := '0';
  SIGNAL s_axi_awready : STD_LOGIC;
  SIGNAL s_axi_wdata   : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
  SIGNAL s_axi_wstrb   : STD_LOGIC_VECTOR(3 DOWNTO 0)  := (OTHERS => '0');
  SIGNAL s_axi_wvalid  : STD_LOGIC := '0';
  SIGNAL s_axi_wready  : STD_LOGIC;
  SIGNAL s_axi_bresp   : STD_LOGIC_VECTOR(1 DOWNTO 0);
  SIGNAL s_axi_bvalid  : STD_LOGIC;
  SIGNAL s_axi_bready  : STD_LOGIC := '0';
  SIGNAL s_axi_araddr  : STD_LOGIC_VECTOR(11 DOWNTO 0) := (OTHERS => '0');
  SIGNAL s_axi_arprot  : STD_LOGIC_VECTOR(2 DOWNTO 0)  := (OTHERS => '0');
  SIGNAL s_axi_arvalid : STD_LOGIC := '0';
  SIGNAL s_axi_arready : STD_LOGIC;
  SIGNAL s_axi_rdata   : STD_LOGIC_VECTOR(31 DOWNTO 0);
  SIGNAL s_axi_rresp   : STD_LOGIC_VECTOR(1 DOWNTO 0);
  SIGNAL s_axi_rvalid  : STD_LOGIC;
  SIGNAL s_axi_rready  : STD_LOGIC := '0';
  SIGNAL s_axis_tdata  : STD_LOGIC_VECTOR(127 DOWNTO 0) := (OTHERS => '0');
  SIGNAL s_axis_tkeep  : STD_LOGIC_VECTOR(15 DOWNTO 0)  := (OTHERS => '0');
  SIGNAL s_axis_tuser  : STD_LOGIC_VECTOR(15 DOWNTO 0)  := (OTHERS => '0');
  SIGNAL s_axis_tlast  : STD_LOGIC := '0';
  SIGNAL s_axis_tvalid : STD_LOGIC := '0';
  SIGNAL s_axis_tready : STD_LOGIC;
  SIGNAL m_axis_0_tdata  : STD_LOGIC_VECTOR(127 DOWNTO 0);
  SIGNAL m_axis_0_tkeep  : STD_LOGIC_VECTOR(15 DOWNTO 0);
  SIGNAL m_axis_0_tuser  : STD_LOGIC_VECTOR(15 DOWNTO 0);
  SIGNAL m_axis_0_tlast  : STD_LOGIC;
  SIGNAL m_axis_0_tvalid : STD_LOGIC;
  SIGNAL m_axis_0_tready : STD_LOGIC;
  SIGNAL m_axis_1_tdata  : STD_LOGIC_VECTOR(127 DOWNTO 0);
  SIGNAL m_axis_1_tkeep  : STD_LOGIC_VECTOR(15 DOWNTO 0);
  SIGNAL m_axis_1_tuser  : STD_LOGIC_VECTOR(15 DOWNTO 0);
  SIGNAL m_axis_1_tlast  : STD_LOGIC;
  SIGNAL m_axis_1_tvalid : STD_LOGIC;
  SIGNAL m_axis_1_tready : STD_LOGIC;
  SIGNAL m_axis_2_tdata  : STD_LOGIC_VECTOR(127 DOWNTO 0);
  SIGNAL m_axis_2_tkeep  : STD_LOGIC_VECTOR(15 DOWNTO 0);
  SIGNAL m_axis_2_tuser  : STD_LOGIC_VECTOR(15 DOWNTO 0);
  SIGNAL m_axis_2_tlast  : STD_LOGIC;
  SIGNAL m_axis_2_tvalid : STD_LOGIC;
  SIGNAL m_axis_2_tready : STD_LOGIC;
  SIGNAL m_axis_3_tdata  : STD_LOGIC_VECTOR(127 DOWNTO 0);
  SIGNAL m_axis_3_tkeep  : STD_LOGIC_VECTOR(15 DOWNTO 0);
  SIGNAL m_axis_3_tuser  : STD_LOGIC_VECTOR(15 DOWNTO 0);
  SIGNAL m_axis_3_tlast  : STD_LOGIC;
  SIGNAL m_axis_3_tvalid : STD_LOGIC;
  SIGNAL m_axis_3_tready : STD_LOGIC;
  SIGNAL m_axis_event_tdata  : STD_LOGIC_VECTOR(31 DOWNTO 0);
  SIGNAL m_axis_event_tkeep  : STD_LOGIC_VECTOR(3 DOWNTO 0);
  SIGNAL m_axis_event_tlast  : STD_LOGIC;
  SIGNAL m_axis_event_tvalid : STD_LOGIC;
  SIGNAL m_axis_event_tready : STD_LOGIC;

  ---------------- служебные ----------------
  SIGNAL bp_hold : STD_LOGIC_VECTOR(0 TO 4) := (OTHERS => '0'); -- 0..3 порты, 4 event
  SIGNAL rdy_drv : STD_LOGIC_VECTOR(0 TO 4) := (OTHERS => '0');
  SIGNAL exp_port     : NATURAL := C_NO_PORT;
  SIGNAL exp_n        : NATURAL := 0;
  SIGNAL exp_words    : t_words(0 TO C_MAX_WORDS-1) := (OTHERS => C_WORD_IDLE);
  SIGNAL exp_event    : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
  SIGNAL exp_event_en : BOOLEAN := FALSE;
  SIGNAL pkt_seq      : NATURAL := 0;
  SIGNAL mon_data_cnt  : NATURAL := 0;
  SIGNAL mon_event_cnt : NATURAL := 0;
  SIGNAL err_mon   : NATURAL := 0;
  SIGNAL err_proto : NATURAL := 0;

  ---------------- пакеты-константы ----------------
  CONSTANT C_PC_A : t_bytes(0 TO 41) := (
    X"02",X"00",X"00",X"00",X"00",X"01", X"02",X"00",X"00",X"00",X"00",X"02",
    X"08",X"00",
    X"45",X"00",X"00",X"1C",X"00",X"01",X"00",X"00",
    X"40",X"11",X"00",X"00",X"C0",X"A8",X"01",X"01", X"C0",X"A8",X"01",X"02",
    X"11",X"11",X"12",X"B7",X"00",X"08",X"00",X"00");
  CONSTANT C_PC_B : t_bytes(0 TO 17) := (
    X"02",X"00",X"00",X"00",X"00",X"01", X"02",X"00",X"00",X"00",X"00",X"02",
    X"88",X"B5", X"00",X"00",X"00",X"00");
  CONSTANT C_VLAN : t_bytes(0 TO 45) := (
    X"02",X"00",X"00",X"00",X"00",X"01", X"02",X"00",X"00",X"00",X"00",X"02",
    X"81",X"00",X"00",X"00", X"08",X"00",
    X"45",X"00",X"00",X"1C",X"00",X"01",X"00",X"00",
    X"40",X"11",X"00",X"00",X"C0",X"A8",X"01",X"01", X"C0",X"A8",X"01",X"02",
    X"11",X"11",X"12",X"B7",X"00",X"08",X"00",X"00");
  CONSTANT C_V6 : t_bytes(0 TO 61) := (
    X"02",X"00",X"00",X"00",X"00",X"01", X"02",X"00",X"00",X"00",X"00",X"02",
    X"86",X"DD",
    X"60",X"00",X"00",X"00",X"00",X"08",X"11",X"40",
    X"00",X"00",X"00",X"00",X"00",X"00",X"00",X"00",
    X"00",X"00",X"00",X"00",X"00",X"00",X"00",X"00",
    X"00",X"00",X"00",X"00",X"00",X"00",X"00",X"00",
    X"00",X"00",X"00",X"00",X"00",X"00",X"00",X"00",
    X"11",X"11",X"12",X"B7",X"00",X"08",X"00",X"00");
  CONSTANT C_BAD_IHL : t_bytes(0 TO 41) := (
    X"02",X"00",X"00",X"00",X"00",X"01", X"02",X"00",X"00",X"00",X"00",X"02",
    X"08",X"00",
    X"44",X"00",X"00",X"1C",X"00",X"01",X"00",X"00",
    X"40",X"11",X"00",X"00",X"C0",X"A8",X"01",X"01", X"C0",X"A8",X"01",X"02",
    X"11",X"11",X"12",X"B7",X"00",X"08",X"00",X"00");

  ---------------- hex-печать (фикс. длина, VHDL-93) ----------------
  FUNCTION hex4(v : STD_LOGIC_VECTOR(3 DOWNTO 0)) RETURN STRING IS
    CONSTANT H : STRING(1 TO 16) := "0123456789ABCDEF";
    VARIABLE s : STRING(1 TO 1);
  BEGIN
    s(1) := H(to_integer(unsigned(v))+1);
    RETURN s;
  END;
  FUNCTION hex16(v : STD_LOGIC_VECTOR(15 DOWNTO 0)) RETURN STRING IS
  BEGIN
    RETURN hex4(v(15 DOWNTO 12)) & hex4(v(11 DOWNTO 8)) &
           hex4(v(7 DOWNTO 4))  & hex4(v(3 DOWNTO 0));
  END;
  FUNCTION hex32(v : STD_LOGIC_VECTOR(31 DOWNTO 0)) RETURN STRING IS
  BEGIN
    RETURN hex16(v(31 DOWNTO 16)) & hex16(v(15 DOWNTO 0));
  END;
  FUNCTION hex128(v : STD_LOGIC_VECTOR(127 DOWNTO 0)) RETURN STRING IS
    VARIABLE s : STRING(1 TO 32);
  BEGIN
    FOR i IN 0 TO 7 LOOP
      s(i*4+1 TO i*4+4) := hex16(v(127-16*i DOWNTO 112-16*i));
    END LOOP;
    RETURN s;
  END;

BEGIN

  dut : ENTITY work.dut_dcp
    PORT MAP (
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
    clk <= '0'; WAIT FOR C_CLK_PERIOD/2;
    clk <= '1'; WAIT FOR C_CLK_PERIOD/2;
  END PROCESS;

  m_axis_0_tready     <= rdy_drv(0);
  m_axis_1_tready     <= rdy_drv(1);
  m_axis_2_tready     <= rdy_drv(2);
  m_axis_3_tready     <= rdy_drv(3);
  m_axis_event_tready <= rdy_drv(4);

  -- случайные паузы приёмников (IF-01); bp_hold - принудительная блокировка
  p_backpressure : PROCESS
    VARIABLE s1 : POSITIVE := 11111;
    VARIABLE s2 : POSITIVE := 22222;
    VARIABLE r  : REAL;
  BEGIN
    WAIT UNTIL falling_edge(clk);
    FOR i IN 0 TO 4 LOOP
      uniform(s1, s2, r);
      IF bp_hold(i) = '1' THEN rdy_drv(i) <= '0';
      ELSIF r < 0.65          THEN rdy_drv(i) <= '1';
      ELSE                         rdy_drv(i) <= '0';
      END IF;
    END LOOP;
  END PROCESS;

  -- сторож зависания
  p_watchdog : PROCESS
  BEGIN
    WAIT FOR 100 ms;
    REPORT "FAIL watchdog: simulation exceeded 100 ms" SEVERITY FAILURE;
  END PROCESS;

  ----------------------------------------------------------------------------
  -- МОНИТОР: сравнение выходов и событий с эталоном
  ----------------------------------------------------------------------------
  p_monitor : PROCESS
    VARIABLE di, ei, last_seq : NATURAL := 0;
    VARIABLE v_err : NATURAL := 0;

    PROCEDURE fail(msg : STRING) IS
    BEGIN
      v_err := v_err + 1;
      REPORT "FAIL @" & TIME'IMAGE(NOW) & " [mon] " & msg SEVERITY ERROR;
    END;

    PROCEDURE chk_word(k : NATURAL;
                       d  : STD_LOGIC_VECTOR(127 DOWNTO 0);
                       kp : STD_LOGIC_VECTOR(15 DOWNTO 0);
                       us : STD_LOGIC_VECTOR(15 DOWNTO 0);
                       l  : STD_LOGIC) IS
    BEGIN
      IF exp_port /= k THEN
        fail("unexpected data on m_axis_" & INTEGER'IMAGE(k));
      ELSIF di >= exp_n THEN
        fail("extra word #" & INTEGER'IMAGE(di) & " on m_axis_" & INTEGER'IMAGE(k));
      ELSE
        IF d /= exp_words(di).data THEN
          fail("m_axis_" & INTEGER'IMAGE(k) & " word " & INTEGER'IMAGE(di) &
               " TDATA exp " & hex128(exp_words(di).data) & " got " & hex128(d));
        END IF;
        IF kp /= exp_words(di).keep THEN
          fail("m_axis_" & INTEGER'IMAGE(k) & " word " & INTEGER'IMAGE(di) &
               " TKEEP exp " & hex16(exp_words(di).keep) & " got " & hex16(kp));
        END IF;
        IF us /= exp_words(di).user THEN
          fail("m_axis_" & INTEGER'IMAGE(k) & " word " & INTEGER'IMAGE(di) &
               " TUSER exp " & hex16(exp_words(di).user) & " got " & hex16(us));
        END IF;
        IF l /= exp_words(di).last THEN
          fail("m_axis_" & INTEGER'IMAGE(k) & " word " & INTEGER'IMAGE(di) & " TLAST");
        END IF;
        di := di + 1;
      END IF;
    END;

  BEGIN
    WAIT UNTIL rising_edge(clk);
    IF pkt_seq /= last_seq THEN
      di := 0; ei := 0; last_seq := pkt_seq;
      mon_data_cnt <= 0; mon_event_cnt <= 0;
    END IF;

    IF m_axis_0_tvalid = '1' AND m_axis_0_tready = '1' THEN
      chk_word(0, m_axis_0_tdata, m_axis_0_tkeep, m_axis_0_tuser, m_axis_0_tlast);
    END IF;
    IF m_axis_1_tvalid = '1' AND m_axis_1_tready = '1' THEN
      chk_word(1, m_axis_1_tdata, m_axis_1_tkeep, m_axis_1_tuser, m_axis_1_tlast);
    END IF;
    IF m_axis_2_tvalid = '1' AND m_axis_2_tready = '1' THEN
      chk_word(2, m_axis_2_tdata, m_axis_2_tkeep, m_axis_2_tuser, m_axis_2_tlast);
    END IF;
    IF m_axis_3_tvalid = '1' AND m_axis_3_tready = '1' THEN
      chk_word(3, m_axis_3_tdata, m_axis_3_tkeep, m_axis_3_tuser, m_axis_3_tlast);
    END IF;

    IF m_axis_event_tvalid = '1' AND m_axis_event_tready = '1' THEN
      IF NOT exp_event_en THEN
        fail("unexpected event, tdata=" & hex32(m_axis_event_tdata));
      ELSIF ei >= 1 THEN
        fail("second event per packet");
      ELSE
        IF m_axis_event_tdata /= exp_event THEN
          fail("EVENT_TDATA exp " & hex32(exp_event) & " got " & hex32(m_axis_event_tdata));
        END IF;
        IF m_axis_event_tkeep /= "1111" THEN fail("EVENT_TKEEP != 0xF"); END IF;
        IF m_axis_event_tlast /= '1'    THEN fail("EVENT_TLAST != 1");   END IF;
        ei := 1;
      END IF;
      mon_event_cnt <= ei;
    END IF;

    mon_data_cnt <= di;
    err_mon <= v_err;
  END PROCESS;

  ----------------------------------------------------------------------------
  -- ПРОТОКОЛЬНЫЕ ПРОВЕРКИ: стабильность VALID/полей до handshake, нет X
  ----------------------------------------------------------------------------
  p_proto : PROCESS
    TYPE t_snap IS RECORD
      v, r, l : STD_LOGIC;
      d : STD_LOGIC_VECTOR(127 DOWNTO 0);
      k : STD_LOGIC_VECTOR(15 DOWNTO 0);
      u : STD_LOGIC_VECTOR(15 DOWNTO 0);
    END RECORD;
    TYPE t_snap_arr IS ARRAY (0 TO 3) OF t_snap;
    VARIABLE ps : t_snap_arr;
    VARIABLE cur : t_snap;
    VARIABLE ev_v, ev_l : STD_LOGIC := '0';
    VARIABLE ev_d : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
    VARIABLE ev_k : STD_LOGIC_VECTOR(3 DOWNTO 0) := (OTHERS => '0');
    VARIABLE b_v  : STD_LOGIC := '0';
    VARIABLE b_r  : STD_LOGIC := '0';
    VARIABLE b_rs : STD_LOGIC_VECTOR(1 DOWNTO 0) := "00";
    VARIABLE r_v  : STD_LOGIC := '0';
    VARIABLE r_r  : STD_LOGIC := '0';
    VARIABLE r_rs : STD_LOGIC_VECTOR(1 DOWNTO 0) := "00";
    VARIABLE r_dt : STD_LOGIC_VECTOR(31 DOWNTO 0) := (OTHERS => '0');
    VARIABLE v_err : NATURAL := 0;

    PROCEDURE fail(msg : STRING) IS
    BEGIN
      v_err := v_err + 1;
      REPORT "FAIL @" & TIME'IMAGE(NOW) & " [proto] " & msg SEVERITY ERROR;
    END;

    PROCEDURE chk_stream(name : STRING; c, p : t_snap) IS
    BEGIN
      IF p.v = '1' AND p.r = '0' THEN
        IF c.v /= '1' THEN
          fail(name & ": VALID dropped before handshake");
        ELSIF c.d /= p.d OR c.k /= p.k OR c.u /= p.u OR c.l /= p.l THEN
          fail(name & ": payload changed before handshake");
        END IF;
      END IF;
      IF c.v = '1' AND (Is_X(c.d) OR Is_X(c.k) OR Is_X(c.u) OR Is_X(c.l)) THEN
        fail(name & ": X/Z on payload while VALID");
      END IF;
    END;

  BEGIN
    WAIT UNTIL rising_edge(clk);
    IF rst_n = '1' THEN
      cur := (v => m_axis_0_tvalid, r => m_axis_0_tready, l => m_axis_0_tlast,
              d => m_axis_0_tdata, k => m_axis_0_tkeep, u => m_axis_0_tuser);
      chk_stream("m_axis_0", cur, ps(0)); ps(0) := cur;
      cur := (v => m_axis_1_tvalid, r => m_axis_1_tready, l => m_axis_1_tlast,
              d => m_axis_1_tdata, k => m_axis_1_tkeep, u => m_axis_1_tuser);
      chk_stream("m_axis_1", cur, ps(1)); ps(1) := cur;
      cur := (v => m_axis_2_tvalid, r => m_axis_2_tready, l => m_axis_2_tlast,
              d => m_axis_2_tdata, k => m_axis_2_tkeep, u => m_axis_2_tuser);
      chk_stream("m_axis_2", cur, ps(2)); ps(2) := cur;
      cur := (v => m_axis_3_tvalid, r => m_axis_3_tready, l => m_axis_3_tlast,
              d => m_axis_3_tdata, k => m_axis_3_tkeep, u => m_axis_3_tuser);
      chk_stream("m_axis_3", cur, ps(3)); ps(3) := cur;

      IF ev_v = '1' AND m_axis_event_tready = '0' THEN
        IF m_axis_event_tvalid /= '1' THEN
          fail("event: VALID dropped before handshake");
        ELSIF m_axis_event_tdata /= ev_d OR m_axis_event_tkeep /= ev_k
           OR m_axis_event_tlast /= ev_l THEN
          fail("event: payload changed before handshake");
        END IF;
      END IF;
      IF m_axis_event_tvalid = '1' AND Is_X(m_axis_event_tdata) THEN
        fail("event: X on TDATA while VALID");
      END IF;
      ev_v := m_axis_event_tvalid; ev_d := m_axis_event_tdata;
      ev_k := m_axis_event_tkeep;  ev_l := m_axis_event_tlast;

      -- B-канал: предыдущие valid/ready из снимка (b_v/b_r)
      IF b_v = '1' AND b_r = '0' THEN
        IF s_axi_bvalid /= '1' THEN
          fail("AXI: BVALID dropped before handshake");
        ELSIF s_axi_bresp /= b_rs THEN
          fail("AXI: BRESP changed before handshake");
        END IF;
      END IF;
      IF s_axi_bvalid = '1' AND Is_X(s_axi_bresp) THEN fail("AXI: X on BRESP"); END IF;
      b_v := s_axi_bvalid; b_r := s_axi_bready; b_rs := s_axi_bresp;

      -- R-канал: предыдущие valid/ready из снимка (r_v/r_r)
      IF r_v = '1' AND r_r = '0' THEN
        IF s_axi_rvalid /= '1' THEN
          fail("AXI: RVALID dropped before handshake");
        ELSIF s_axi_rresp /= r_rs OR s_axi_rdata /= r_dt THEN
          fail("AXI: RDATA/RRESP changed before handshake");
        END IF;
      END IF;
      IF s_axi_rvalid = '1' AND (Is_X(s_axi_rresp) OR Is_X(s_axi_rdata)) THEN
        fail("AXI: X on RDATA/RRESP while VALID");
      END IF;
      r_v := s_axi_rvalid; r_r := s_axi_rready; r_rs := s_axi_rresp; r_dt := s_axi_rdata;
    END IF;
    err_proto <= v_err;
  END PROCESS;

  ----------------------------------------------------------------------------
  -- СЕКВЕНСОР: драйверы, теневая модель регистров, эталон, тест-план
  ----------------------------------------------------------------------------
  p_stim : PROCESS
    VARIABLE seed1 : POSITIVE := 777777;
    VARIABLE seed2 : POSITIVE := 888888;
    VARIABLE r     : REAL;
    VARIABLE v_err : NATURAL := 0;
    VARIABLE axi_ok : BOOLEAN := TRUE;
    VARIABLE d     : STD_LOGIC_VECTOR(31 DOWNTO 0);
    VARIABLE sh_regs : t_regfile(0 TO 35) := (OTHERS => (OTHERS => '0'));
    VARIABLE ac_regs : t_regfile(0 TO 35) := (OTHERS => (OTHERS => '0'));
    VARIABLE hit_exp : t_nat4 := (0, 0, 0, 0);
    VARIABLE pkt : t_words(0 TO C_MAX_WORDS-1);
    VARIABLE pn  : NATURAL := 0;
    VARIABLE big : t_bytes(0 TO 2079);
    VARIABLE off : NATURAL;

    PROCEDURE fail(msg : STRING) IS
    BEGIN
      v_err := v_err + 1;
      REPORT "FAIL @" & TIME'IMAGE(NOW) & " [seq] " & msg SEVERITY ERROR;
    END;

    PROCEDURE check(cond : BOOLEAN; msg : STRING) IS
    BEGIN
      IF NOT cond THEN fail(msg); END IF;
    END;

    ---------------- восстановление после зависания (IF-06) -------------------
    PROCEDURE recover IS
    BEGIN
      s_axi_awvalid <= '0'; s_axi_wvalid <= '0'; s_axi_bready <= '0';
      s_axi_arvalid <= '0'; s_axi_rready <= '0'; s_axis_tvalid <= '0';
      WAIT UNTIL falling_edge(clk);
      rst_n <= '0';
      FOR i IN 1 TO 5 LOOP WAIT UNTIL rising_edge(clk); END LOOP;
      WAIT UNTIL falling_edge(clk);
      rst_n <= '1';
      WAIT UNTIL rising_edge(clk);
      sh_regs := (OTHERS => (OTHERS => '0'));
      ac_regs := (OTHERS => (OTHERS => '0'));
      hit_exp := (0, 0, 0, 0);
    END;

    ---------------- AXI4-Lite: запись (порядок AW/W случайный, IF-03) --------
    -- VALID никогда не снимается до handshake; второй канал довыставляется,
    -- при зависании - FAIL и recover.
    PROCEDURE axi_wr(addr : STD_LOGIC_VECTOR(11 DOWNTO 0);
                     data : STD_LOGIC_VECTOR(31 DOWNTO 0);
                     strb : STD_LOGIC_VECTOR(3 DOWNTO 0)) IS
      VARIABLE aw_done, w_done : BOOLEAN := FALSE;
      VARIABLE cyc : NATURAL := 0;
    BEGIN
      axi_ok := TRUE;
      uniform(seed1, seed2, r);
      IF r < 0.34 THEN
        s_axi_awaddr <= addr; s_axi_awvalid <= '1';
        s_axi_wdata <= data; s_axi_wstrb <= strb; s_axi_wvalid <= '1';
      ELSIF r < 0.67 THEN                 -- сначала W, затем AW
        s_axi_wdata <= data; s_axi_wstrb <= strb; s_axi_wvalid <= '1';
        FOR i IN 1 TO 8 LOOP
          WAIT UNTIL rising_edge(clk);
          IF s_axi_wvalid = '1' AND s_axi_wready = '1' THEN
            w_done := TRUE; s_axi_wvalid <= '0'; EXIT;
          END IF;
        END LOOP;
        s_axi_awaddr <= addr; s_axi_awvalid <= '1';
      ELSE                                -- сначала AW, затем W
        s_axi_awaddr <= addr; s_axi_awvalid <= '1';
        FOR i IN 1 TO 8 LOOP
          WAIT UNTIL rising_edge(clk);
          IF s_axi_awvalid = '1' AND s_axi_awready = '1' THEN
            aw_done := TRUE; s_axi_awvalid <= '0'; EXIT;
          END IF;
        END LOOP;
        s_axi_wdata <= data; s_axi_wstrb <= strb; s_axi_wvalid <= '1';
      END IF;
      WHILE NOT (aw_done AND w_done) LOOP
        WAIT UNTIL rising_edge(clk);
        IF s_axi_awvalid = '1' AND s_axi_awready = '1' THEN
          aw_done := TRUE; s_axi_awvalid <= '0';
        END IF;
        IF s_axi_wvalid = '1' AND s_axi_wready = '1' THEN
          w_done := TRUE; s_axi_wvalid <= '0';
        END IF;
        cyc := cyc + 1;
        IF cyc > 2000 THEN
          axi_ok := FALSE;
          check(FALSE, "AXI WR: stall, AW/W not accepted, addr=" &
                INTEGER'IMAGE(to_integer(unsigned(addr))));
          EXIT;
        END IF;
      END LOOP;
      s_axi_bready <= '1';
      cyc := 0;
      LOOP
        WAIT UNTIL rising_edge(clk);
        EXIT WHEN s_axi_bvalid = '1';
        cyc := cyc + 1;
        IF cyc > 2000 THEN
          axi_ok := FALSE;
          check(FALSE, "AXI WR: no B response, addr=" &
                INTEGER'IMAGE(to_integer(unsigned(addr))));
          EXIT;
        END IF;
      END LOOP;
      IF s_axi_bvalid = '1' THEN
        check(s_axi_bresp = "00", "AXI WR: BRESP != OKAY");
      END IF;
      s_axi_bready <= '0';
      IF NOT axi_ok THEN recover; END IF;
    END;

    ---------------- AXI4-Lite: чтение ----------------------------------------
    PROCEDURE axi_rd(addr : STD_LOGIC_VECTOR(11 DOWNTO 0);
                     VARIABLE data : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)) IS
      VARIABLE cyc : NATURAL := 0;
    BEGIN
      axi_ok := TRUE;
      s_axi_araddr <= addr; s_axi_arvalid <= '1';
      s_axi_rready <= '1';
      cyc := 0;
      LOOP
        WAIT UNTIL rising_edge(clk);
        EXIT WHEN s_axi_arready = '1';
        cyc := cyc + 1;
        IF cyc > 2000 THEN
          axi_ok := FALSE;
          check(FALSE, "AXI RD: no AR-ready, addr=" &
                INTEGER'IMAGE(to_integer(unsigned(addr))));
          EXIT;
        END IF;
      END LOOP;
      IF s_axi_arready = '1' THEN s_axi_arvalid <= '0'; END IF;
      cyc := 0;
      LOOP
        WAIT UNTIL rising_edge(clk);
        EXIT WHEN s_axi_rvalid = '1';
        cyc := cyc + 1;
        IF cyc > 2000 THEN
          axi_ok := FALSE;
          check(FALSE, "AXI RD: no R response, addr=" &
                INTEGER'IMAGE(to_integer(unsigned(addr))));
          EXIT;
        END IF;
      END LOOP;
      IF s_axi_rvalid = '1' THEN
        check(s_axi_rresp = "00", "AXI RD: RRESP != OKAY");
        data := s_axi_rdata;
      ELSE
        data := (OTHERS => '0');
      END IF;
      s_axi_rready <= '0';
      IF NOT axi_ok THEN recover; END IF;
    END;

    ---------------- теневая модель регистров (PC-04, PC-05) ------------------
    FUNCTION merge(kept, wr : STD_LOGIC_VECTOR(31 DOWNTO 0);
                   strb : STD_LOGIC_VECTOR(3 DOWNTO 0))
      RETURN STD_LOGIC_VECTOR IS
      VARIABLE res : STD_LOGIC_VECTOR(31 DOWNTO 0) := kept;
    BEGIN
      FOR b IN 0 TO 3 LOOP
        IF strb(b) = '1' THEN res(8*b+7 DOWNTO 8*b) := wr(8*b+7 DOWNTO 8*b); END IF;
      END LOOP;
      RETURN res;
    END;

    FUNCTION reg_idx(a : NATURAL) RETURN NATURAL IS
    BEGIN
      IF a < 16#100# THEN RETURN a/4; END IF;
      RETURN 4 + (a - 16#100#)/4;
    END;

    PROCEDURE reg_write(addr : STD_LOGIC_VECTOR(11 DOWNTO 0);
                        data : STD_LOGIC_VECTOR(31 DOWNTO 0);
                        strb : STD_LOGIC_VECTOR(3 DOWNTO 0)) IS
      VARIABLE a : NATURAL;
    BEGIN
      axi_wr(addr, data, strb);
      IF NOT axi_ok THEN RETURN; END IF;   -- запись не прошла: тень не обновляем
      a := to_integer(unsigned(addr));
      IF a = 16#000# THEN
        IF strb(0) = '1' THEN
          IF data(1) = '1' THEN ac_regs := sh_regs; END IF;      -- COMMIT
          IF data(2) = '1' THEN hit_exp := (0, 0, 0, 0); END IF; -- CLEAR_COUNTERS
        END IF;
      ELSIF a = 16#008# THEN
        sh_regs(2) := merge(sh_regs(2), data, strb);             -- DEFAULT_ACTION
      ELSIF a >= 16#100# AND a < 16#180# THEN
        off := (a - 16#100#) MOD 16#20#;
        IF off /= 16#14# AND off /= 16#18# AND off /= 16#1C# THEN -- RO/reserved
          sh_regs(reg_idx(a)) := merge(sh_regs(reg_idx(a)), data, strb);
        END IF;
      END IF;
    END;

    PROCEDURE set_rule(N : NATURAL;
                       eth_v, eth_m : STD_LOGIC_VECTOR(15 DOWNTO 0);
                       prt_v, prt_m : STD_LOGIC_VECTOR(7 DOWNTO 0);
                       dst_v, dst_m : STD_LOGIC_VECTOR(15 DOWNTO 0);
                       act : STD_LOGIC_VECTOR(31 DOWNTO 0)) IS
      VARIABLE b : STD_LOGIC_VECTOR(11 DOWNTO 0);
    BEGIN
      b := STD_LOGIC_VECTOR(to_unsigned(16#100# + N*16#20#, 12));
      reg_write(b, X"0000" & eth_v, "1111");
      reg_write(STD_LOGIC_VECTOR(unsigned(b)+4), X"0000" & eth_m, "1111");
      reg_write(STD_LOGIC_VECTOR(unsigned(b)+8), X"0000" & prt_m & prt_v, "1111");
      reg_write(STD_LOGIC_VECTOR(unsigned(b)+12), dst_m & dst_v, "1111");
      reg_write(STD_LOGIC_VECTOR(unsigned(b)+16), act, "1111");
    END;

    PROCEDURE commit_enable IS
    BEGIN
      reg_write(X"000", X"00000003", "1111");
    END;

    ---------------- эталонный парсер заголовка (PC-01, PC-02) ----------------
    PROCEDURE get_byte(p : NATURAL; ws : t_words; n : NATURAL;
                       VARIABLE d : OUT STD_LOGIC_VECTOR(7 DOWNTO 0);
                       VARIABLE ok : OUT BOOLEAN) IS
      VARIABLE w, b : NATURAL;
    BEGIN
      w := p/16; b := p MOD 16;
      IF w >= n OR ws(w).keep(15-b) /= '1' THEN ok := FALSE; d := X"00";
      ELSE ok := TRUE; d := ws(w).data(127-8*b DOWNTO 120-8*b);
      END IF;
    END;

    FUNCTION parse_hdr(ws : t_words; n : NATURAL) RETURN t_hdr IS
      VARIABLE h : t_hdr := (valid => TRUE, et => X"0000",
                             proto => X"00", dport => X"0000");
      VARIABLE pos, tags, O, ihl, hlen, l4 : NATURAL := 0;
      VARIABLE b1, b2 : STD_LOGIC_VECTOR(7 DOWNTO 0);
      VARIABLE ok1, ok2 : BOOLEAN;
    BEGIN
      pos := 12;
      LOOP
        get_byte(pos, ws, n, b1, ok1);
        get_byte(pos+1, ws, n, b2, ok2);
        IF NOT (ok1 AND ok2) THEN h.valid := FALSE; RETURN h; END IF;
        h.et := b1 & b2;
        IF tags < 2 AND (h.et = X"8100" OR h.et = X"88A8") THEN
          pos := pos + 4; tags := tags + 1;
        ELSE
          EXIT;
        END IF;
      END LOOP;
      O := pos + 2;
      IF h.et = X"0800" THEN
        get_byte(O, ws, n, b1, ok1);
        IF NOT ok1 OR b1(7 DOWNTO 4) /= "0100" THEN h.valid := FALSE; RETURN h; END IF;
        ihl := to_integer(unsigned(b1(3 DOWNTO 0)));
        IF ihl < 5 THEN h.valid := FALSE; RETURN h; END IF;
        hlen := 4*ihl;
        FOR i IN 0 TO hlen-1 LOOP
          get_byte(O+i, ws, n, b1, ok1);
          IF NOT ok1 THEN h.valid := FALSE; RETURN h; END IF;
        END LOOP;
        get_byte(O+9, ws, n, h.proto, ok1);
        l4 := O + hlen;
      ELSIF h.et = X"86DD" THEN
        FOR i IN 0 TO 39 LOOP
          get_byte(O+i, ws, n, b1, ok1);
          IF NOT ok1 THEN h.valid := FALSE; RETURN h; END IF;
        END LOOP;
        get_byte(O, ws, n, b1, ok1);
        IF b1(7 DOWNTO 4) /= "0110" THEN h.valid := FALSE; RETURN h; END IF;
        get_byte(O+6, ws, n, h.proto, ok1);
        l4 := O + 40;
      ELSE
        RETURN h;                                   -- не IP: protocol=0, port=0
      END IF;
      IF h.proto = X"06" OR h.proto = X"11" THEN
        get_byte(l4+2, ws, n, b1, ok1);
        get_byte(l4+3, ws, n, b2, ok2);
        IF NOT (ok1 AND ok2) THEN h.valid := FALSE; RETURN h; END IF;
        h.dport := b1 & b2;
      END IF;
      RETURN h;
    END;

    FUNCTION rule_from(N : NATURAL) RETURN t_rule IS
      VARIABLE b : NATURAL := 4 + N*8;
      VARIABLE rr : t_rule;
    BEGIN
      rr.eth_v := ac_regs(b+0)(15 DOWNTO 0);
      rr.eth_m := ac_regs(b+1)(15 DOWNTO 0);
      rr.prt_v := ac_regs(b+2)(7 DOWNTO 0);
      rr.prt_m := ac_regs(b+2)(15 DOWNTO 8);
      rr.dst_v := ac_regs(b+3)(15 DOWNTO 0);
      rr.dst_m := ac_regs(b+3)(31 DOWNTO 16);
      rr.route := ac_regs(b+4)(1 DOWNTO 0);
      rr.drop  := ac_regs(b+4)(2);
      rr.cls   := ac_regs(b+4)(15 DOWNTO 8);
      rr.en    := ac_regs(b+4)(31);
      RETURN rr;
    END;

    FUNCTION rule_ok(rr : t_rule; h : t_hdr) RETURN BOOLEAN IS
    BEGIN
      IF rr.en /= '1' THEN RETURN FALSE; END IF;
      IF (h.et    AND rr.eth_m) /= (rr.eth_v AND rr.eth_m) THEN RETURN FALSE; END IF;
      IF (h.proto AND rr.prt_m) /= (rr.prt_v AND rr.prt_m) THEN RETURN FALSE; END IF;
      IF (h.dport AND rr.dst_m) /= (rr.dst_v AND rr.dst_m) THEN RETURN FALSE; END IF;
      RETURN TRUE;
    END;

    ---------------- сборка пакета из байтов (раскладка IF-02) ----------------
    PROCEDURE mk_words(bytes : t_bytes; usr : STD_LOGIC_VECTOR(15 DOWNTO 0);
                       VARIABLE res : OUT t_words(0 TO C_MAX_WORDS-1);
                       VARIABLE n   : OUT NATURAL) IS
      VARIABLE nw, bi : NATURAL;
    BEGIN
      nw := (bytes'LENGTH + 15)/16;
      FOR w IN 0 TO C_MAX_WORDS-1 LOOP
        res(w) := C_WORD_IDLE;
      END LOOP;
      FOR w IN 0 TO nw-1 LOOP
        res(w).user := usr;
        FOR b IN 0 TO 15 LOOP
          bi := w*16 + b;
          IF bi < bytes'LENGTH THEN
            res(w).data(127-8*b DOWNTO 120-8*b) := bytes(bi);
            res(w).keep(15-b) := '1';
          END IF;
        END LOOP;
        IF w = nw-1 THEN res(w).last := '1'; END IF;
      END LOOP;
      n := nw;
    END;

    ---------------- драйвер s_axis со случайными паузами ---------------------
    PROCEDURE axis_send(ws : t_words; n : NATURAL) IS
      VARIABLE gap : NATURAL;
      VARIABLE cyc : NATURAL;
    BEGIN
      FOR i IN 0 TO n-1 LOOP
        uniform(seed1, seed2, r);
        IF i > 0 AND r < 0.25 THEN
          s_axis_tvalid <= '0';
          uniform(seed1, seed2, r);
          gap := INTEGER(r*3.0) + 1;
          FOR g IN 1 TO gap LOOP WAIT UNTIL rising_edge(clk); END LOOP;
        END IF;
        s_axis_tdata <= ws(i).data; s_axis_tkeep <= ws(i).keep;
        s_axis_tuser <= ws(i).user; s_axis_tlast <= ws(i).last;
        s_axis_tvalid <= '1';
        cyc := 0;
        LOOP
          WAIT UNTIL rising_edge(clk);
          EXIT WHEN s_axis_tready = '1';
          cyc := cyc + 1;
          IF cyc > 10000 THEN
            check(FALSE, "AXIS: word #" & INTEGER'IMAGE(i) & " not accepted (timeout)");
            recover;
            RETURN;
          END IF;
        END LOOP;
      END LOOP;
      s_axis_tvalid <= '0';
    END;

    ---------------- эталон + отправка пакета ---------------------------------
    PROCEDURE run_packet(VARIABLE ws : IN t_words(0 TO C_MAX_WORDS-1);
                         n : NATURAL) IS
      VARIABLE h   : t_hdr;
      VARIABLE rr  : t_rule;
      VARIABLE idx : NATURAL := 4;
      VARIABLE ovf, inv : BOOLEAN := FALSE;
      VARIABLE ev  : STD_LOGIC_VECTOR(31 DOWNTO 0);
      VARIABLE cls : STD_LOGIC_VECTOR(7 DOWNTO 0);
      VARIABLE rte : STD_LOGIC_VECTOR(1 DOWNTO 0);
      VARIABLE drp : STD_LOGIC;
    BEGIN
      h := parse_hdr(ws, n);
      inv := NOT h.valid;
      IF n >= 128 THEN ovf := ws(127).last = '0'; END IF;   -- PC-08

      pkt_seq <= pkt_seq + 1;
      exp_event_en <= FALSE;
      exp_port <= C_NO_PORT;
      exp_n <= 0;

      IF inv OR ovf THEN
        cls := ac_regs(2)(15 DOWNTO 8);
        rte := ac_regs(2)(1 DOWNTO 0);
        ev := (OTHERS => '0');
        ev(7 DOWNTO 0) := cls; ev(9 DOWNTO 8) := rte;
        ev(15 DOWNTO 12) := "0100";
        IF ovf THEN ev(30) := '1'; END IF;
        IF inv THEN ev(31) := '1'; END IF;
        exp_event <= ev; exp_event_en <= TRUE;
      ELSE
        FOR i IN 0 TO 3 LOOP
          rr := rule_from(i);
          IF idx = 4 AND rule_ok(rr, h) THEN idx := i; END IF;
        END LOOP;
        IF idx < 4 THEN
          rr  := rule_from(idx);
          cls := rr.cls; rte := rr.route; drp := rr.drop;
          hit_exp(idx) := hit_exp(idx) + 1;
        ELSE
          cls := ac_regs(2)(15 DOWNTO 8);
          rte := ac_regs(2)(1 DOWNTO 0);
          drp := ac_regs(2)(2);
        END IF;
        IF drp = '1' THEN
          ev := (OTHERS => '0');
          ev(7 DOWNTO 0) := cls; ev(9 DOWNTO 8) := rte;
          IF idx < 4 THEN ev(15 DOWNTO 12) := STD_LOGIC_VECTOR(to_unsigned(idx, 4));
          ELSE             ev(15 DOWNTO 12) := "0100";
          END IF;
          exp_event <= ev; exp_event_en <= TRUE;
        ELSE
          exp_port <= to_integer(unsigned(rte));
          exp_n <= n;
          FOR i IN 0 TO n-1 LOOP
            exp_words(i) <= (data => ws(i).data, keep => ws(i).keep,
                             user => ws(i).user(15 DOWNTO 8) & cls,
                             last => ws(i).last);
          END LOOP;
        END IF;
      END IF;
      axis_send(ws, n);
    END;

    PROCEDURE wait_service IS
      VARIABLE ok : BOOLEAN;
    BEGIN
      WAIT UNTIL ((exp_port = C_NO_PORT) OR (mon_data_cnt = exp_n)) AND
                 ((NOT exp_event_en) OR (mon_event_cnt = 1)) FOR 200 us;
      ok := ((exp_port = C_NO_PORT) OR (mon_data_cnt = exp_n)) AND
            ((NOT exp_event_en) OR (mon_event_cnt = 1));
      check(ok, "packet not serviced (timeout)");
      IF NOT ok THEN recover; END IF;
      WAIT UNTIL rising_edge(clk);
      WAIT UNTIL rising_edge(clk);
    END;

    PROCEDURE check_status(eb, eo : STD_LOGIC; tag : STRING) IS
      VARIABLE dd : STD_LOGIC_VECTOR(31 DOWNTO 0);
    BEGIN
      axi_rd(X"004", dd);
      check(dd(0) = eb, tag & ": BUSY exp " & STD_LOGIC'IMAGE(eb) &
                          " got " & STD_LOGIC'IMAGE(dd(0)));
      check(dd(1) = eo, tag & ": OVERFLOW exp " & STD_LOGIC'IMAGE(eo) &
                          " got " & STD_LOGIC'IMAGE(dd(1)));
      check(dd(31 DOWNTO 2) = (31 DOWNTO 2 => '0'), tag & ": STATUS reserved != 0");
    END;

    PROCEDURE check_counters(tag : STRING) IS
      VARIABLE dd : STD_LOGIC_VECTOR(31 DOWNTO 0);
    BEGIN
      FOR i IN 0 TO 3 LOOP
        axi_rd(STD_LOGIC_VECTOR(to_unsigned(16#114# + i*16#20#, 12)), dd);
        check(dd = STD_LOGIC_VECTOR(to_unsigned(hit_exp(i), 32)),
              tag & ": HIT_COUNTER(" & INTEGER'IMAGE(i) & ") exp " &
              INTEGER'IMAGE(hit_exp(i)) & " got " &
              INTEGER'IMAGE(to_integer(unsigned(dd))));
      END LOOP;
    END;

  BEGIN
    ------------------------------------------------------------------ сброс
    rst_n <= '0';
    WAIT FOR 205 ns;
    WAIT UNTIL falling_edge(clk);
    rst_n <= '1';
    WAIT UNTIL rising_edge(clk);
    sh_regs := (OTHERS => (OTHERS => '0'));
    ac_regs := (OTHERS => (OTHERS => '0'));
    hit_exp := (0, 0, 0, 0);

    ------------------------------------------- T01-T03: регистры после сброса
    axi_rd(X"00C", d); check(d = X"00010000", "T01 VERSION");
    axi_rd(X"004", d); check(d = X"00000000", "T02 STATUS after reset");
    axi_rd(X"000", d); check(d = X"00000000", "T03 CONTROL after reset");
    axi_rd(X"114", d); check(d = X"00000000", "T03b HIT_COUNTER(0) after reset");

    ------------------------------------------- T04-T05: WSTRB (IF-04)
    reg_write(X"10C", X"11223344", "1111");
    reg_write(X"10C", X"AABBCCDD", "0101");
    axi_rd(X"10C", d); check(d = X"11BB33DD", "T04 WSTRB merge");
    reg_write(X"10C", X"FFFFFFFF", "0000");
    axi_rd(X"10C", d); check(d = X"11BB33DD", "T05 WSTRB=0 keeps value, B received");

    ------------------------------------------- T06-T07: RO и неизвестные адреса
    axi_wr(X"00C", X"DEADBEEF", "1111");
    axi_rd(X"00C", d); check(d = X"00010000", "T06 VERSION RO");
    axi_wr(X"114", X"11111111", "1111");
    axi_rd(X"114", d); check(d = X"00000000", "T06b HIT_COUNTER RO");
    axi_rd(X"3FC", d); check(d = X"00000000", "T07a unknown addr = 0");
    axi_rd(X"103", d); check(d = X"00000000", "T07b unaligned addr = 0");
    axi_wr(X"118", X"12345678", "1111");
    axi_rd(X"118", d); check(d = X"00000000", "T07c reserved = 0");

    ------------------------------------------- T08: командные биты читаются 0
    reg_write(X"000", X"00000001", "1111");
    axi_rd(X"000", d); check(d = X"00000001", "T08 CONTROL bits 2:1 read 0");
    reg_write(X"000", X"00000000", "1111");   -- выключить обратно

    ------------------------------------------- T09: ENABLE=0 пакет не принимается
    mk_words(C_PC_A, X"ABCD", pkt, pn);
    s_axis_tdata <= pkt(0).data; s_axis_tkeep <= pkt(0).keep;
    s_axis_tuser <= pkt(0).user; s_axis_tlast <= pkt(0).last;
    s_axis_tvalid <= '1';
    FOR c IN 1 TO 50 LOOP
      WAIT UNTIL rising_edge(clk);
      IF s_axis_tready = '1' THEN
        check(FALSE, "T09: packet accepted while ENABLE=0");
        EXIT;
      END IF;
    END LOOP;
    s_axis_tvalid <= '0';

    ------------------------------------------- T10: пример PC-A
    set_rule(0, X"0800", X"FFFF", X"11", X"FF", X"12B7", X"FFFF", X"80005A02");
    commit_enable;
    mk_words(C_PC_A, X"ABCD", pkt, pn);
    run_packet(pkt, pn);              -- эталон: m_axis_2, TUSER=0xAB5A
    wait_service;
    check_counters("T10");
    check_status('0', '0', "T10");

    ------------------------------------------- T11: пример PC-B, default drop
    set_rule(0, X"0800", X"FFFF", X"11", X"FF", X"12B7", X"FFFF", X"00005A02");
    reg_write(X"008", X"0000A107", "1111");
    commit_enable;
    mk_words(C_PC_B, X"0000", pkt, pn);
    run_packet(pkt, pn);              -- эталон: EVENT=0x000043A1
    wait_service;
    check_counters("T11");

    ------------------------------------------- T12: приоритет меньшего индекса
    set_rule(1, X"0000", X"0000", X"00", X"00", X"0000", X"0000", X"80007701");
    set_rule(0, X"0800", X"FFFF", X"11", X"FF", X"12B7", X"FFFF", X"80005A02");
    commit_enable;
    mk_words(C_PC_A, X"ABCD", pkt, pn);
    run_packet(pkt, pn);              -- оба подходят -> правило 0, порт 2
    wait_service;
    check_counters("T12");

    ------------------------------------------- T13: нулевая маска = wildcard
    set_rule(0, X"0800", X"FFFF", X"11", X"FF", X"12B7", X"FFFF", X"00005A02");
    commit_enable;                    -- правило 1 (wildcard) остаётся вкл
    mk_words(C_PC_A, X"ABCD", pkt, pn);
    run_packet(pkt, pn);              -- только правило 1 -> порт 1, class 0x77
    wait_service;
    check_counters("T13");

    ------------------------------------------- T14: drop-правило -> событие
    set_rule(1, X"0000", X"0000", X"00", X"00", X"0000", X"0000", X"80009907");
    commit_enable;                    -- route=3, drop=1, class=0x99
    mk_words(C_PC_A, X"ABCD", pkt, pn);
    run_packet(pkt, pn);              -- EVENT: idx=1, class 99, route 3
    wait_service;
    check_counters("T14");            -- счётчик правила 1 растёт и при drop

    ------------------------------------------- T15: один тег VLAN
    set_rule(1, X"0000", X"0000", X"00", X"00", X"0000", X"0000", X"00009907");
    set_rule(0, X"0800", X"FFFF", X"11", X"FF", X"12B7", X"FFFF", X"80005A02");
    commit_enable;
    mk_words(C_VLAN, X"1234", pkt, pn);
    run_packet(pkt, pn);              -- конечный EtherType 0x0800 -> порт 2, user 0x125A
    wait_service;
    check_counters("T15");

    ------------------------------------------- T16: IPv6/UDP
    set_rule(1, X"86DD", X"FFFF", X"11", X"FF", X"12B7", X"FFFF", X"80006601");
    commit_enable;
    mk_words(C_V6, X"00FF", pkt, pn);
    run_packet(pkt, pn);              -- правило 1 -> порт 1, user 0x0066
    wait_service;
    check_counters("T16");

    ------------------------------------------- T17: невалидный IHL -> EVENT bit31
    set_rule(1, X"86DD", X"FFFF", X"11", X"FF", X"12B7", X"FFFF", X"00006601");
    reg_write(X"008", X"00001D05", "1111");   -- default: route=1, drop=1, class=0x1D
    commit_enable;
    mk_words(C_BAD_IHL, X"0000", pkt, pn);
    run_packet(pkt, pn);              -- EVENT: bit31, idx=4, поля default
    wait_service;
    check_counters("T17");

    ------------------------------------------- T18: дыра в KEEP на байте порта
    reg_write(X"008", X"00000000", "1111");   -- default: route=0, drop=0, class=0
    commit_enable;
    mk_words(C_PC_A, X"0000", pkt, pn);
    pkt(2).keep := X"F000";           -- байты 36-37 (порт) отсутствуют
    pkt(2).last := '1';
    run_packet(pkt, pn);              -- невалидный заголовок -> EVENT bit31, idx4
    wait_service;
    check_counters("T18");

    ------------------------------------------- T19: overflow, 130 слов без TLAST
    FOR i IN big'RANGE LOOP
      big(i) := STD_LOGIC_VECTOR(to_unsigned(i MOD 256, 8));
    END LOOP;
    mk_words(big, X"0000", pkt, pn);  -- pn = 130, TLAST на слове 129
    run_packet(pkt, pn);              -- EVENT bit30, idx4, данных нет
    wait_service;
    check_counters("T19");

    ------------------------------------------- T20: OVERFLOW в STATUS и сброс флага
    check_status('0', '1', "T20a");
    set_rule(0, X"0800", X"FFFF", X"11", X"FF", X"12B7", X"FFFF", X"80005A02");
    set_rule(1, X"86DD", X"FFFF", X"11", X"FF", X"12B7", X"FFFF", X"00006601");
    commit_enable;
    mk_words(C_PC_A, X"ABCD", pkt, pn);
    run_packet(pkt, pn);
    wait_service;
    check_status('0', '0', "T20b");
    check_counters("T20");

    ------------------------------------------- T21+T22: BUSY и фиксация правил (PC-04)
    bp_hold(2) <= '1';
    mk_words(C_PC_A, X"ABCD", pkt, pn);
    run_packet(pkt, pn);              -- пакет принят, выдача стоит
    WAIT UNTIL rising_edge(clk); WAIT UNTIL rising_edge(clk);
    check_status('1', '0', "T21");    -- BUSY=1 во время выдачи
    set_rule(0, X"0800", X"FFFF", X"11", X"FF", X"12B7", X"FFFF", X"80001100");
    commit_enable;                    -- COMMIT посреди обслуживания
    WAIT UNTIL rising_edge(clk);
    bp_hold(2) <= '0';
    wait_service;                     -- текущий пакет: порт 2, class 0x5A (старые)
    check_counters("T22a");
    mk_words(C_PC_A, X"ABCD", pkt, pn);
    run_packet(pkt, pn);              -- следующий пакет: порт 0, class 0x11
    wait_service;
    check_counters("T22b");

    ------------------------------------------- T23: CLEAR_COUNTERS
    reg_write(X"000", X"00000005", "1111");
    check_counters("T23");

    ------------------------------------------- T24: сброс посреди пакета
    mk_words(C_PC_A, X"ABCD", pkt, pn);
    s_axis_tdata <= pkt(0).data; s_axis_tkeep <= pkt(0).keep;
    s_axis_tuser <= pkt(0).user; s_axis_tlast <= pkt(0).last;
    s_axis_tvalid <= '1';
    WAIT UNTIL rising_edge(clk) AND s_axis_tready = '1' FOR 100 us;
    s_axis_tvalid <= '0';
    rst_n <= '0';
    FOR c IN 1 TO 5 LOOP WAIT UNTIL rising_edge(clk); END LOOP;
    WAIT UNTIL falling_edge(clk);
    rst_n <= '1';
    FOR c IN 1 TO 50 LOOP
      WAIT UNTIL rising_edge(clk);
      IF m_axis_0_tvalid = '1' OR m_axis_1_tvalid = '1' OR
         m_axis_2_tvalid = '1' OR m_axis_3_tvalid = '1' OR
         m_axis_event_tvalid = '1' THEN
        check(FALSE, "T24: output after reset");
        EXIT;
      END IF;
    END LOOP;
    axi_rd(X"00C", d); check(d = X"00010000", "T24b registers accessible after reset");
    axi_rd(X"000", d); check(d = X"00000000", "T24c ENABLE=0 after reset");
    sh_regs := (OTHERS => (OTHERS => '0'));
    ac_regs := (OTHERS => (OTHERS => '0'));
    hit_exp := (0, 0, 0, 0);

    ------------------------------------------- T25: не-IP EtherType, default route
    reg_write(X"008", X"00007E02", "1111");   -- route=2, drop=0, class=0x7E
    commit_enable;
    mk_words(C_PC_B, X"BE01", pkt, pn);
    run_packet(pkt, pn);              -- protocol=0,port=0, правил нет -> порт 2, user 0xBE7E
    wait_service;
    check_counters("T25");
    check_status('0', '0', "T25");

    ------------------------------------------------------------------ итог
    WAIT FOR 1 us;
    REPORT "==================================================";
    REPORT "seq errors:     " & INTEGER'IMAGE(v_err);
    REPORT "monitor errors: " & INTEGER'IMAGE(err_mon);
    REPORT "protocol errors:" & INTEGER'IMAGE(err_proto);
    IF v_err + err_mon + err_proto = 0 THEN
      REPORT "ALL TESTS PASSED" SEVERITY NOTE;
    ELSE
      REPORT "TESTS FAILED (see FAIL above)" SEVERITY ERROR;
    END IF;
    WAIT;
  END PROCESS;

END ARCHITECTURE sim;