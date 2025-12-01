library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity video_gen_tb is
end entity video_gen_tb;

architecture tb of video_gen_tb is
    constant CLK_PERIOD : time := 39.683 ns;  -- ~25.2 MHz pixel clock for 640x480@60Hz
    
    signal clk      : std_logic := '0';
    signal reset_n  : std_logic := '0';
    signal hsync    : std_logic;
    signal vsync    : std_logic;
    signal de       : std_logic;
    signal pixel_x  : natural range 0 to 639;
    signal pixel_y  : natural range 0 to 479;
 
 begin
    dut : entity work.vga_video_gen
        port map (
            clk     => clk,
            reset_n => reset_n,
            hsync   => hsync,
            vsync   => vsync,
            de      => de,
            pixel_x => pixel_x,
            pixel_y => pixel_y
        );
    
    -- Clock generation
    clk <= not clk after CLK_PERIOD / 2;
    
    -- Test process
    process
    begin
        -- Release reset
        reset_n <= '0';
        wait for 100 ns;
        reset_n <= '1';
        -- wait for CLK_PERIOD/2;
        
        -- Check that counters increment
        assert pixel_x = 0 and pixel_y = 0
            report "Initial pixel position should be (0,0), is actually " &
                   "(" & integer'image(pixel_x) & "," & integer'image(pixel_y) & ")"
            severity error;
        
        -- Wait for visible area to end
        wait until pixel_x = 639 and pixel_y = 0;
        assert de = '1' report "Display enable should be high in visible area" severity error;
        
        -- Wait for hsync pulse
        wait until hsync = '0';
        assert pixel_x = 655 
            report "Hsync should start at H_VISIBLE + H_FRONT, actually " & integer'image(pixel_x) & "," & integer'image(pixel_y)
            severity error;
        
        -- Wait for end of frame
        wait until vsync = '0';
        assert pixel_y >= 490 report "Vsync should occur near end of frame" severity error;
        
        report "All tests passed!" severity note;
        wait;
    end process;
    
end architecture tb;