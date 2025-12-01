library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vga_video_gen is
    generic (
        -- Visible area and timing parameters (example: 640x480 @60Hz)
        H_VISIBLE  : natural := 640;
        H_FRONT    : natural := 16;
        H_SYNC     : natural := 96;
        H_BACK     : natural := 48;
        V_VISIBLE  : natural := 480;
        V_FRONT    : natural := 10;
        V_SYNC     : natural := 2;
        V_BACK     : natural := 33
    );
    port (
        clk      : in  std_logic;           -- pixel clock
        reset_n  : in  std_logic;           -- active-low reset

        hsync    : out std_logic;
        vsync    : out std_logic;
        de       : out std_logic;           -- display enable (high during visible area)

        pixel_x  : out natural range 0 to H_VISIBLE-1;
        pixel_y  : out natural range 0 to V_VISIBLE-1
    );
end entity vga_video_gen;

architecture rtl of vga_video_gen is
    constant H_TOTAL : natural := H_VISIBLE + H_FRONT + H_SYNC + H_BACK;
    constant V_TOTAL : natural := V_VISIBLE + V_FRONT + V_SYNC + V_BACK;

    signal h_cnt : natural range 0 to H_TOTAL-1 := 0;
    signal v_cnt : natural range 0 to V_TOTAL-1 := 0;
begin
    -- Horizontal / Vertical counters
    process(clk, reset_n)
    begin
        if reset_n = '0' then
            h_cnt <= 0;
            v_cnt <= 0;
        elsif rising_edge(clk) then
            if h_cnt = H_TOTAL-1 then
                h_cnt <= 0;
                if v_cnt = V_TOTAL-1 then
                    v_cnt <= 0;
                else
                    v_cnt <= v_cnt + 1;
                end if;
            else
                h_cnt <= h_cnt + 1;
            end if;
        end if;
    end process;

    -- Sync, display enable and pixel coordinates
    hsync <= '0' when (h_cnt >= (H_VISIBLE + H_FRONT) and h_cnt < (H_VISIBLE + H_FRONT + H_SYNC)) else '1';
    vsync <= '0' when (v_cnt >= (V_VISIBLE + V_FRONT) and v_cnt < (V_VISIBLE + V_FRONT + V_SYNC)) else '1';

    de <= '1' when (h_cnt < H_VISIBLE and v_cnt < V_VISIBLE) else '0';

    pixel_x <= h_cnt when h_cnt < H_VISIBLE else 0;
    pixel_y <= v_cnt when v_cnt < V_VISIBLE else 0;
end architecture rtl;