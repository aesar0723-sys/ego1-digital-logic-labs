# EGO1 Artix-7 XC7A35T-1CSG324C, 100 MHz crystal
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property IOSTANDARD LVCMOS33 [get_ports *]
set_property PACKAGE_PIN P17 [get_ports clk]
create_clock -name clk100 -period 10.000 [get_ports clk]

# S0 enters 0, S1 enters 1, S4 clears history
set_property PACKAGE_PIN R11 [get_ports zero_btn]
set_property PACKAGE_PIN R17 [get_ports one_btn]
set_property PACKAGE_PIN U4 [get_ports reset_btn]
set_false_path -from [get_ports {zero_btn one_btn reset_btn}]

# D0 is the hit indicator; D2..D1 show prefix state
set_property PACKAGE_PIN F6 [get_ports hit]
set_property PACKAGE_PIN G4 [get_ports {state[0]}]
set_property PACKAGE_PIN G3 [get_ports {state[1]}]
