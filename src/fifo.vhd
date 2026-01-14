library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity fifo is
    generic (
        MAX_DATA: integer := 16
    );
    port (
        wen, ren, clk, rst: in std_logic;
        wdata: in std_logic_vector(7 downto 0);
        rdata: out std_logic_vector(7 downto 0);
        count: out std_logic_vector(4 downto 0);
        full, empty: out std_logic
    );
end entity;

architecture rtl of fifo is
    component addr_gen
        generic (
            WIDTH: integer := 4;
            MAX_DATA: integer := 16
        );
        port (
            en: in std_logic;
            clk: in std_logic;
            rst: in std_logic;
            addr: out std_logic_vector(WIDTH-1 downto 0));
    end component;

    constant ADDR_WIDTH: integer := 4;
    type data_t is array (MAX_DATA-1 downto 0) of std_logic_vector(7 downto 0);

    signal wskip, rskip: std_logic;
    signal data_count_r: unsigned(4 downto 0);

    signal waddr_en, raddr_en: std_logic;
    signal waddr, raddr: std_logic_vector(ADDR_WIDTH-1 downto 0);
    signal data_r: data_t;
begin

    -- fifo storage
    -- async read, sync write
    storage_proc: process(clk) begin
        if clk'event and clk = '1' then
            if wen = '1' then
                data_r(to_integer(unsigned(waddr))) <= wdata;
            end if;
        end if;
    end process;
    rdata <= data_r(to_integer(unsigned(raddr)));
    -- end storage

    -- addr_gen for both write and read addresses
    waddr_en <= wen or wskip;
    raddr_en <= ren or rskip;

    waddr_gen: addr_gen
     generic map(
        WIDTH       => ADDR_WIDTH,
        MAX_DATA    => MAX_DATA
    )
     port map(
        en      => waddr_en,
        clk     => clk,
        rst     => rst,
        addr    => waddr
    );

    raddr_gen: addr_gen
     generic map(
        WIDTH       => ADDR_WIDTH,
        MAX_DATA    => MAX_DATA
    )
     port map(
        en      => raddr_en,
        clk     => clk,
        rst     => rst,
        addr    => raddr
    );

    -- status signals
    data_count_proc: process(clk, rst) begin
        if rst = '1' then
            data_count_r <= to_unsigned(0, 5);
        elsif clk'event and clk = '1' then
            if (wen = '1') and (ren = '0') and (to_integer(data_count_r) < MAX_DATA) then
                data_count_r <= data_count_r + 1;
            elsif (ren = '1') and (wen = '0') and (to_integer(data_count_r) > 0) then
                data_count_r <= data_count_r - 1;
            end if;
        end if;
    end process;

    full    <= '1' when (to_integer(data_count_r) = MAX_DATA) else '0';
    empty   <= not rst when (to_integer(data_count_r) = 0) else '0';
    count   <= std_logic_vector(data_count_r);

    -- overflow protection
    rskip   <= wen and (not ren) when (to_integer(data_count_r) >= MAX_DATA) else '0';
    wskip   <= ren and (not wen) when (to_integer(data_count_r) = 0) else '0';

end architecture;
