library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_axi_lite_gpio is
end tb_axi_lite_gpio;

architecture Behavioral of tb_axi_lite_gpio is
    constant CLK_PERIOD : time := 10 ns; -- 100 MHz

    signal S_AXI_ACLK    : std_logic := '0';
    signal S_AXI_ARESETN : std_logic := '0';
    signal S_AXI_AWADDR  : std_logic_vector(3 downto 0) := (others => '0');
    signal S_AXI_AWVALID : std_logic := '0';
    signal S_AXI_AWREADY : std_logic;
    signal S_AXI_WDATA   : std_logic_vector(31 downto 0) := (others => '0');
    signal S_AXI_WVALID  : std_logic := '0';
    signal S_AXI_WREADY  : std_logic;
    signal S_AXI_BRESP   : std_logic_vector(1 downto 0);
    signal S_AXI_BVALID  : std_logic;
    signal S_AXI_BREADY  : std_logic := '0';
    signal S_AXI_ARADDR  : std_logic_vector(3 downto 0) := (others => '0');
    signal S_AXI_ARVALID : std_logic := '0';
    signal S_AXI_ARREADY : std_logic;
    signal S_AXI_RDATA   : std_logic_vector(31 downto 0);
    signal S_AXI_RRESP   : std_logic_vector(1 downto 0);
    signal S_AXI_RVALID  : std_logic;
    signal S_AXI_RREADY  : std_logic := '0';
    signal gpio_out      : std_logic_vector(15 downto 0);

begin
    -- Instansiasi Unit Under Test (UUT)
    UUT: entity work.axi_lite_gpio_v1_0
        port map (
            S_AXI_ACLK    => S_AXI_ACLK,
            S_AXI_ARESETN => S_AXI_ARESETN,
            S_AXI_AWADDR  => S_AXI_AWADDR,
            S_AXI_AWVALID => S_AXI_AWVALID,
            S_AXI_AWREADY => S_AXI_AWREADY,
            S_AXI_WDATA   => S_AXI_WDATA,
            S_AXI_WVALID  => S_AXI_WVALID,
            S_AXI_WREADY  => S_AXI_WREADY,
            S_AXI_BRESP   => S_AXI_BRESP,
            S_AXI_BVALID  => S_AXI_BVALID,
            S_AXI_BREADY  => S_AXI_BREADY,
            S_AXI_ARADDR  => S_AXI_ARADDR,
            S_AXI_ARVALID => S_AXI_ARVALID,
            S_AXI_ARREADY => S_AXI_ARREADY,
            S_AXI_RDATA   => S_AXI_RDATA,
            S_AXI_RRESP   => S_AXI_RRESP,
            S_AXI_RVALID  => S_AXI_RVALID,
            S_AXI_RREADY  => S_AXI_RREADY,
            gpio_out      => gpio_out
        );

    -- Pembangkit Clock 100 MHz
    clk_process : process
    begin
        S_AXI_ACLK <= '0';
        wait for CLK_PERIOD / 2;
        S_AXI_ACLK <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    -- Stimulus Transaksi AXI4-Lite Tulis & Baca
    stim_proc : process
        procedure axi_write(
            constant addr : in std_logic_vector(3 downto 0);
            constant data : in std_logic_vector(31 downto 0)
        ) is
        begin
            wait until rising_edge(S_AXI_ACLK);
            S_AXI_AWADDR  <= addr;
            S_AXI_AWVALID <= '1';
            S_AXI_WDATA   <= data;
            S_AXI_WVALID  <= '1';
            S_AXI_BREADY  <= '1';

            wait until (S_AXI_AWREADY = '1' and S_AXI_WREADY = '1');
            wait until rising_edge(S_AXI_ACLK);
            S_AXI_AWVALID <= '0';
            S_AXI_WVALID  <= '0';

            wait until S_AXI_BVALID = '1';
            wait until rising_edge(S_AXI_ACLK);
            S_AXI_BREADY  <= '0';
        end procedure;

        procedure axi_read(
            constant addr : in std_logic_vector(3 downto 0)
        ) is
        begin
            wait until rising_edge(S_AXI_ACLK);
            S_AXI_ARADDR  <= addr;
            S_AXI_ARVALID <= '1';
            S_AXI_RREADY  <= '1';

            wait until S_AXI_ARREADY = '1';
            wait until rising_edge(S_AXI_ACLK);
            S_AXI_ARVALID <= '0';

            wait until S_AXI_RVALID = '1';
            wait until rising_edge(S_AXI_ACLK);
            S_AXI_RREADY  <= '0';
        end procedure;

    begin
        -- Reset Sistem
        S_AXI_ARESETN <= '0';
        wait for 50 ns;
        wait until rising_edge(S_AXI_ACLK);
        S_AXI_ARESETN <= '1';
        wait for 20 ns;

        -- 1. Tulis pola berjalan ke reg0 (0x0) -> periksa sinyal gpio_out
        axi_write(x"0", x"00000001");
        wait for 30 ns;
        axi_write(x"0", x"00000002");
        wait for 30 ns;
        axi_write(x"0", x"0000A55A");
        wait for 30 ns;

        -- 2. Tulis data uji ke reg2 (0x8)
        axi_write(x"8", x"12345678");
        wait for 30 ns;

        -- 3. Baca kembali isi reg0 (0x0) dan reg2 (0x8)
        axi_read(x"0");
        wait for 30 ns;
        axi_read(x"8");
        wait for 50 ns;

        assert false report "Simulasi AXI4-Lite Selesai dengan Sukses!" severity failure;
    end process;

end Behavioral;