library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.all;

entity calculadora is 
generic ( 
    W : positive := 4
);
port (
    clk : in std_logic;
    x : in std_logic_vector(7 downto 0);
    display : out std_logic_vector(6 downto 0);
    z : out std_logic
);
end entity calculadora;

architecture arch of calculadora is

    signal sel_fn_alu : std_logic_vector(3 downto 0);
    signal A : std_logic_vector(3 downto 0);
    signal B : std_logic_vector(3 downto 0);
    signal A_sig : std_logic_vector(3 downto 0);
    signal B_sig : std_logic_vector(3 downto 0);
    signal Y_alu : std_logic_vector(3 downto 0);
    signal Z_alu : std_logic;
    signal display_in : std_logic_vector(3 downto 0);
    signal X_4, X_5, X_6 : std_logic;
    signal dato_in : std_logic_vector(3 downto 0);
    signal pulso_4, pulso_5, pulso_6 : std_logic;
    signal aux : std_logic;
    signal dato : std_logic_vector(3 downto 0);
    begin
        X_4 <= x(4);
        X_5 <= x(5);
        X_6 <= x(6);
        sel_fn_alu <= x(3 downto 0);
        dato <= x(3 downto 0);
    
        detector_X4 : entity detector_flanco 
        port map (
            clk => clk,
            entrada => X_4,
            pulso => pulso_4
        );

        detector_X5 : entity detector_flanco 
        port map (
            clk => clk,
            entrada => X_5,
            pulso => pulso_5
        );

        detector_X6 : entity detector_flanco 
        port map (
            clk => clk,
            entrada => X_6,
            pulso => pulso_6
        );

        unidad_alu : entity alu 
        generic map(W => W
        )
        port map (
            A => A,
            B => B,
            sel_fn => sel_fn_alu,
            Y => Y_alu,
            Z =>Z_alu
        );

        decodificador : entity deco_hexa 
        port map (
            D => display_in,
            S => display
        );
        dato_in <= dato when pulso_6 ='0' else Y_alu;
        aux <= pulso_6 or pulso_4;
        A_sig <= dato_in when aux else A;
        memoria_A : process(clk)
        begin
            if rising_edge(clk) then
                A <= A_sig;
            end if;
        end process;
        B_sig <= dato when pulso_5 else B;
        memoria_B : process(clk)
        begin
            if rising_edge(clk) then 
                B <= B_sig;
            end if;
        end process;
        display_in <= A when x(7) = '0' else B;
        Z <= Z_alu;
end arch; 