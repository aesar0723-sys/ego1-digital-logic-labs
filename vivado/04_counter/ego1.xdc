# EGO1 Artix-7 XC7A35T-1CSG324C, 100 MHz crystal
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property IOSTANDARD LVCMOS33 [get_ports *]
set_property PACKAGE_PIN P17 [get_ports clk]
create_clock -name clk100 -period 10.000 [get_ports clk]

# SW0 and S4, synchronized inside counter_top
set_property PACKAGE_PIN P5 [get_ports run]
set_property PACKAGE_PIN U4 [get_ports reset_btn]
set_false_path -from [get_ports {run reset_btn}]

# D3..D0 show the same count in binary
set_property PACKAGE_PIN F6 [get_ports {leds[0]}]
set_property PACKAGE_PIN G4 [get_ports {leds[1]}]
set_property PACKAGE_PIN G3 [get_ports {leds[2]}]
set_property PACKAGE_PIN J4 [get_ports {leds[3]}]

# Group 0, segments a..g and decimal point
set_property PACKAGE_PIN B4 [get_ports {seg0[0]}]
set_property PACKAGE_PIN A4 [get_ports {seg0[1]}]
set_property PACKAGE_PIN A3 [get_ports {seg0[2]}]
set_property PACKAGE_PIN B1 [get_ports {seg0[3]}]
set_property PACKAGE_PIN A1 [get_ports {seg0[4]}]
set_property PACKAGE_PIN B3 [get_ports {seg0[5]}]
set_property PACKAGE_PIN B2 [get_ports {seg0[6]}]
set_property PACKAGE_PIN D5 [get_ports dp0]

# Disable the unused seven cathode drivers explicitly
set_property PACKAGE_PIN G2 [get_ports {digit0[0]}]
set_property PACKAGE_PIN C2 [get_ports {digit0[1]}]
set_property PACKAGE_PIN C1 [get_ports {digit0[2]}]
set_property PACKAGE_PIN H1 [get_ports {digit0[3]}]
set_property PACKAGE_PIN G1 [get_ports {digit1[0]}]
set_property PACKAGE_PIN F1 [get_ports {digit1[1]}]
set_property PACKAGE_PIN E1 [get_ports {digit1[2]}]
set_property PACKAGE_PIN G6 [get_ports {digit1[3]}]
