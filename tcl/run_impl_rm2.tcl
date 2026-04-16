# Implementation script for RM2 (BD Mode) using pre-routed static design
set part_name "xcku060-ffva1156-2-e"

puts "### LOADING STATIC DESIGN (BLACKBOX) ###"
open_checkpoint static_routed_bb.dcp

# Lock the static design to preserve routing
puts "### LOCKING STATIC DESIGN ###"
lock_design -level routing

# Link the new RM2 BD-mode DCP
puts "### LINKING RM2 SYNTHESIZED DCP ###"
read_checkpoint -cell rp_inst rm2_synth.dcp

# Perform Implementation on the RP
puts "### IMPLEMENTING RM2 (OPT/PLACE/ROUTE) ###"
opt_design
place_design
route_design

# Performance/Verification
report_utilization -pblock pblock_rp_inst -file rm2_utilization.txt
report_timing_summary -file rm2_timing.txt

# Generate Outputs
puts "### GENERATING BITSTREAMS ###"
write_checkpoint -force config2_routed.dcp
write_bitstream -force ./config2_full.bit
write_bitstream -force -cell rp_inst ./config2_partial.bit

puts "### RM2 IMPLEMENTATION AND BITSTREAM GENERATION COMPLETED ###"
exit
