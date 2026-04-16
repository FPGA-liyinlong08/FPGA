# Consolidated Synthesis Script for RMs (RM1: RTL, RM2: BD)
set part_name "xcku060-ffva1156-2-e"

# --- RM 2: BD Mode ---
puts "### Preparing RM 2 (BD Mode) ###"
set project_name "rm2_bd_project"
set project_dir "./work/rm2_bd_project"

# 1. Create a fresh project
create_project $project_name $project_dir -part $part_name -force
add_files -quiet hdl/rm_led_v2.v

# 2. Create Block Design
create_bd_design "rm_bd_v2"
create_bd_cell -type module -reference rm_led_v2 rm_led_v2_0

# 3. Add Interconnect and BRAM
create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect axi_interconnect_0
set_property -dict [list CONFIG.NUM_SI {1} CONFIG.NUM_MI {2}] [get_bd_cells axi_interconnect_0]

create_bd_cell -type ip -vlnv xilinx.com:ip:axi_bram_ctrl axi_bram_ctrl_0
set_property -dict [list CONFIG.PROTOCOL {AXI4LITE} CONFIG.SINGLE_PORT_BRAM {1}] [get_bd_cells axi_bram_ctrl_0]

create_bd_cell -type ip -vlnv xilinx.com:ip:blk_mem_gen blk_mem_gen_0
set_property -dict [list CONFIG.Memory_Type {Single_Port_RAM}] [get_bd_cells blk_mem_gen_0]

# 4. Connect AXI and BRAM Memory
connect_bd_intf_net [get_bd_intf_pins axi_bram_ctrl_0/BRAM_PORTA] [get_bd_intf_pins blk_mem_gen_0/BRAM_PORTA]
connect_bd_intf_net [get_bd_intf_pins axi_interconnect_0/M00_AXI] [get_bd_intf_pins rm_led_v2_0/s_axi]
connect_bd_intf_net [get_bd_intf_pins axi_interconnect_0/M01_AXI] [get_bd_intf_pins axi_bram_ctrl_0/S_AXI]

# 5. Create common clocks and resets to route cleanly to all IPs
create_bd_port -dir I -type clk s_axi_aclk
create_bd_port -dir I -type rst s_axi_aresetn
set_property CONFIG.ASSOCIATED_RESET {s_axi_aresetn} [get_bd_ports s_axi_aclk]

connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins rm_led_v2_0/s_axi_aclk] [get_bd_pins axi_bram_ctrl_0/s_axi_aclk] [get_bd_pins axi_interconnect_0/ACLK] [get_bd_pins axi_interconnect_0/S00_ACLK] [get_bd_pins axi_interconnect_0/M00_ACLK] [get_bd_pins axi_interconnect_0/M01_ACLK]
connect_bd_net [get_bd_ports s_axi_aresetn] [get_bd_pins rm_led_v2_0/s_axi_aresetn] [get_bd_pins axi_bram_ctrl_0/s_axi_aresetn] [get_bd_pins axi_interconnect_0/ARESETN] [get_bd_pins axi_interconnect_0/S00_ARESETN] [get_bd_pins axi_interconnect_0/M00_ARESETN] [get_bd_pins axi_interconnect_0/M01_ARESETN]

# 6. Export S_AXI bus and LED safely
make_bd_intf_pins_external  [get_bd_intf_pins axi_interconnect_0/S00_AXI]
set ext_intf [get_bd_intf_ports *AXI*]
set_property name s_axi $ext_intf
set_property CONFIG.ASSOCIATED_BUSIF {s_axi} [get_bd_ports s_axi_aclk]

make_bd_pins_external  [get_bd_pins rm_led_v2_0/led]
set_property name led [get_bd_ports -filter {NAME =~ *led*}]

# 7. Allocate Addresses (RM_LED at 0x0000, BRAM at 0x2000)
assign_bd_address
set_property offset 0x00000000 [get_bd_addr_segs {s_axi/SEG_rm_led_v2_0_reg0}]
set_property range 4K [get_bd_addr_segs {s_axi/SEG_rm_led_v2_0_reg0}]
set_property range 4K [get_bd_addr_segs {s_axi/SEG_axi_bram_ctrl_0_Mem0}]
set_property offset 0x00002000 [get_bd_addr_segs {s_axi/SEG_axi_bram_ctrl_0_Mem0}]

validate_bd_design
save_bd_design

# 4. Generate Output Products and Set to Global Synthesis
set_property synth_checkpoint_mode None [get_files $project_dir/$project_name.srcs/sources_1/bd/rm_bd_v2/rm_bd_v2.bd]
generate_target all [get_files $project_dir/$project_name.srcs/sources_1/bd/rm_bd_v2/rm_bd_v2.bd]

# Auto-generate the wrapper
set wrapper_path [make_wrapper -files [get_files $project_dir/$project_name.srcs/sources_1/bd/rm_bd_v2/rm_bd_v2.bd] -top]
add_files -norecurse -quiet $wrapper_path
update_compile_order -fileset sources_1

# 5. Synthesize
synth_design -mode out_of_context -top rm_bd_v2_wrapper -part $part_name
write_checkpoint -force checkpoints/rm2_synth.dcp
close_design

puts "### All RMs Synthesized Successfully ###"
exit
