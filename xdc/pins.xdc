# PCIe Reference Clock (100MHz)
set_property PACKAGE_PIN AB6 [get_ports pcie_clk_clk_p]
set_property PACKAGE_PIN AB5 [get_ports pcie_clk_clk_n]
create_clock -period 10.000 -name sys_clk -waveform {0.000 5.000} [get_ports pcie_clk_clk_p]

# System Reset
set_property PACKAGE_PIN K22 [get_ports sys_rst_n]
set_property IOSTANDARD LVCMOS18 [get_ports sys_rst_n]

# LED 引脚分配 (根据需求2.txt Bank 64)
set_property PACKAGE_PIN AE11 [get_ports {led[0]}]
set_property PACKAGE_PIN AE12 [get_ports {led[1]}]
set_property PACKAGE_PIN AD11 [get_ports {led[2]}]
set_property PACKAGE_PIN AE13 [get_ports {led[3]}]

# LED 电平标准 (注意：如果Bank 64是HP Bank，可能不支持3.3V，此处遵循需求文档)
set_property IOSTANDARD LVCMOS33 [get_ports {led[*]}]
