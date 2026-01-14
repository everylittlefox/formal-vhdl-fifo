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
begin

end architecture;
