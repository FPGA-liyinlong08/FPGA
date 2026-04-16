set project_name "xdma_dfx_final"
set project_dir "./work/xdma_dfx_final"
set part_name "xcku060-ffva1156-2-e"

######################################################################
# 1. SETUP STATIC DESIGN (BD + TOP)
######################################################################
create_project $project_name $project_dir -part $part_name -force

create_bd_design "design_1"
create_bd_cell -type ip -vlnv xilinx.com:ip:xdma xdma_0
set_property -dict [list \
    CONFIG.functional_mode {DMA} \
    CONFIG.xdma_axi_intf_mm {AXI_Memory_Mapped} \
    CONFIG.axilite_master_en {true} \
    CONFIG.axilite_master_size {4} \
    CONFIG.pl_link_cap_max_link_width {X8} \
    CONFIG.mode_selection {Advanced} \
    CONFIG.mcap_enablement {DFX_over_PCIe} \
] [get_bd_cells xdma_0]

create_bd_cell -type ip -vlnv xilinx.com:ip:util_ds_buf util_ds_buf_0
set_property -dict [list CONFIG.C_BUF_TYPE {IBUFDSGTE}] [get_bd_cells util_ds_buf_0]
create_bd_intf_port -mode Slave -vlnv xilinx.com:interface:diff_clock_rtl:1.0 pcie_clk
connect_bd_intf_net [get_bd_intf_ports pcie_clk] [get_bd_intf_pins util_ds_buf_0/CLK_IN_D]
connect_bd_net [get_bd_pins util_ds_buf_0/IBUF_DS_ODIV2] [get_bd_pins xdma_0/sys_clk]
connect_bd_net [get_bd_pins util_ds_buf_0/IBUF_OUT] [get_bd_pins xdma_0/sys_clk_gt]

create_bd_port -dir I -type rst sys_rst_n
connect_bd_net [get_bd_ports sys_rst_n] [get_bd_pins xdma_0/sys_rst_n]
make_bd_intf_pins_external [get_bd_intf_pins xdma_0/pcie_mgt]
set_property name pcie_mgt [get_bd_intf_ports pcie_mgt_0]

# Static BRAMs
create_bd_cell -type ip -vlnv xilinx.com:ip:axi_bram_ctrl axi_bram_ctrl_mm
set_property -dict [list CONFIG.SINGLE_PORT_BRAM {1}] [get_bd_cells axi_bram_ctrl_mm]
create_bd_cell -type ip -vlnv xilinx.com:ip:blk_mem_gen blk_mem_gen_mm
connect_bd_intf_net [get_bd_intf_pins axi_bram_ctrl_mm/BRAM_PORTA] [get_bd_intf_pins blk_mem_gen_mm/BRAM_PORTA]
apply_bd_automation -rule xilinx.com:bd_rule:axi4 -config { Clk_master {Auto} Clk_slave {Auto} Master {/xdma_0/M_AXI} Slave {/axi_bram_ctrl_mm/S_AXI} ddr_cas_latency {8} intc_ip {New AXI Interconnect} master_apm {0}} [get_bd_intf_pins axi_bram_ctrl_mm/S_AXI]

create_bd_cell -type ip -vlnv xilinx.com:ip:axi_bram_ctrl axi_bram_ctrl_lite
set_property -dict [list CONFIG.PROTOCOL {AXI4LITE} CONFIG.SINGLE_PORT_BRAM {1}] [get_bd_cells axi_bram_ctrl_lite]
create_bd_cell -type ip -vlnv xilinx.com:ip:blk_mem_gen blk_mem_gen_lite
connect_bd_intf_net [get_bd_intf_pins axi_bram_ctrl_lite/BRAM_PORTA] [get_bd_intf_pins blk_mem_gen_lite/BRAM_PORTA]

create_bd_cell -type ip -vlnv xilinx.com:ip:axi_interconnect axi_ic_lite
set_property CONFIG.NUM_SI {1} [get_bd_cells axi_ic_lite]
set_property CONFIG.NUM_MI {2} [get_bd_cells axi_ic_lite]
connect_bd_intf_net [get_bd_intf_pins xdma_0/M_AXI_LITE] [get_bd_intf_pins axi_ic_lite/S00_AXI]
connect_bd_intf_net [get_bd_intf_pins axi_ic_lite/M00_AXI] [get_bd_intf_pins axi_bram_ctrl_lite/S_AXI]
create_bd_intf_port -mode Master -vlnv xilinx.com:interface:aximm_rtl:1.0 m_axi_rp
connect_bd_intf_net [get_bd_intf_pins axi_ic_lite/M01_AXI] [get_bd_intf_ports m_axi_rp]

create_bd_port -dir O -type clk axi_aclk
create_bd_port -dir O -type rst axi_aresetn
connect_bd_net [get_bd_pins xdma_0/axi_aclk] [get_bd_ports axi_aclk]
connect_bd_net [get_bd_pins xdma_0/axi_aresetn] [get_bd_ports axi_aresetn]
set_property CONFIG.ASSOCIATED_BUSIF {m_axi_rp} [get_bd_ports axi_aclk]
set_property CONFIG.ASSOCIATED_RESET {axi_aresetn} [get_bd_ports axi_aclk]
connect_bd_net [get_bd_pins xdma_0/axi_aclk] [get_bd_pins axi_ic_lite/ACLK] [get_bd_pins axi_ic_lite/S00_ACLK] [get_bd_pins axi_ic_lite/M00_ACLK] [get_bd_pins axi_ic_lite/M01_ACLK] [get_bd_pins axi_bram_ctrl_lite/s_axi_aclk]
connect_bd_net [get_bd_pins xdma_0/axi_aresetn] [get_bd_pins axi_ic_lite/ARESETN] [get_bd_pins axi_ic_lite/S00_ARESETN] [get_bd_pins axi_ic_lite/M00_ARESETN] [get_bd_pins axi_ic_lite/M01_ARESETN] [get_bd_pins axi_bram_ctrl_lite/s_axi_aresetn]

assign_bd_address
set_property offset 0x00000000 [get_bd_addr_segs {xdma_0/M_AXI/SEG_axi_bram_ctrl_mm_Mem0}]
set_property range 128K [get_bd_addr_segs {xdma_0/M_AXI/SEG_axi_bram_ctrl_mm_Mem0}]
set_property offset 0x00010000 [get_bd_addr_segs {xdma_0/M_AXI_LITE/SEG_axi_bram_ctrl_lite_Mem0}]
set_property range 8K [get_bd_addr_segs {xdma_0/M_AXI_LITE/SEG_axi_bram_ctrl_lite_Mem0}]
set_property offset 0x00000000 [get_bd_addr_segs {xdma_0/M_AXI_LITE/SEG_m_axi_rp_Reg}]
set_property range 64K [get_bd_addr_segs {xdma_0/M_AXI_LITE/SEG_m_axi_rp_Reg}]
save_bd_design
validate_bd_design
generate_target all [get_files $project_dir/$project_name.srcs/sources_1/bd/design_1/design_1.bd]

make_wrapper -files [get_files $project_dir/$project_name.srcs/sources_1/bd/design_1/design_1.bd] -top
add_files -norecurse $project_dir/$project_name.gen/sources_1/bd/design_1/hdl/design_1_wrapper.v
add_files hdl/top.v
add_files -fileset constrs_1 xdc/pins.xdc

######################################################################
# 2. SYNTHESIZE STATIC COMPONENT (With RP as Blackbox)
######################################################################
# Note: rm_led_v1.v IS NOT ADDED to project here. 
# Vivado will treat rm_led_v1 as a black box based on instance in top.v
set_property top top [current_fileset]
launch_runs synth_1 -jobs 8
wait_on_run synth_1

######################################################################
# 3. IMPLEMENT CONFIGURATION 1 (Static + RM 1)
######################################################################
puts "### IMPLEMENTING CONFIGURATION 1 (Static + RM 1) ###"
open_run synth_1

# Link the first variant into the black box
read_checkpoint -cell rp_inst checkpoints/rm1_synth.dcp

# Mark as Reconfigurable AND Define Pblock
set_property HD.RECONFIGURABLE 1 [get_cells rp_inst]
create_pblock pblock_rp_inst
add_cells_to_pblock [get_pblocks pblock_rp_inst] [get_cells rp_inst]
# Add SLICE bounding box
resize_pblock [get_pblocks pblock_rp_inst] -add {SLICE_X50Y50:SLICE_X90Y150}

# Add matching BRAM and DSP ranges encompassed by the same clock regions
resize_pblock [get_pblocks pblock_rp_inst] -add {RAMB36_X8Y0:RAMB36_X11Y21}
resize_pblock [get_pblocks pblock_rp_inst] -add {RAMB18_X6Y1:RAMB18_X11Y71}
resize_pblock [get_pblocks pblock_rp_inst] -add {DSP48E2_X6Y50:DSP48E2_X11Y150}

set_property RESET_AFTER_RECONFIG true [get_pblocks pblock_rp_inst]
set_property SNAPPING_MODE ON [get_pblocks pblock_rp_inst]

opt_design
place_design
route_design

write_checkpoint -force checkpoints/static_routed.dcp
write_bitstream -force bitstreams/config1_full.bit
write_bitstream -force -cell rp_inst bitstreams/config1_partial.bit

# Prepare Static design (Black box the RM)
update_design -cell rp_inst -black_box
write_checkpoint -force checkpoints/static_routed_bb.dcp
# Keep project open

######################################################################
# 4. IMPLEMENT CONFIGURATION 2 (Static + RM 2)
######################################################################
puts "### IMPLEMENTING CONFIGURATION 2 (Static + RM 2) ###"
# Already have static_routed_bb in memory
lock_design -level routing
read_checkpoint -cell rp_inst checkpoints/rm2_synth.dcp

opt_design
place_design
route_design

write_checkpoint -force checkpoints/config2_routed.dcp
write_bitstream -force bitstreams/config2_full.bit
write_bitstream -force -cell rp_inst bitstreams/config2_partial.bit

puts "### DFX BUILD COMPLETED SUCCESSFULLY ###"
exit
