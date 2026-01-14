library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity addr_gen is
    generic (
        WIDTH: integer := 4;
        MAX_DATA: integer := 16
    );
    port (
        en: in std_logic;
        clk: in std_logic;
        rst: in std_logic;
        addr: out std_logic_vector(WIDTH-1 downto 0));
end entity;

architecture rtl of addr_gen is
    signal addr_r: unsigned(WIDTH-1 downto 0);
begin
    addr <= std_logic_vector(addr_r);

    sync_all: process(clk, rst) begin
        if rst = '1' then
            addr_r <= to_unsigned(0, WIDTH);
        elsif clk'event and clk = '1' then
            if en = '1' then
                if to_integer(addr_r) = MAX_DATA - 1 then
                    addr_r <= to_unsigned(0, WIDTH);
                else
                    addr_r <= addr_r + 1;
                end if;
            end if;
        end if;
    end process;
end architecture;
