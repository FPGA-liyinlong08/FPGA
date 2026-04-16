# Fixed script using the -bin_file switch directly
puts "Generating BIN for Configuration 1..."
open_checkpoint checkpoints/static_routed.dcp
# 直接使用 -bin_file 开关
write_bitstream -force -bin_file -cell rp_inst bitstreams/config1_partial.bit
close_design

puts "Generating BIN for Configuration 2..."
open_checkpoint checkpoints/config2_routed.dcp
# 直接使用 -bin_file 开关
write_bitstream -force -bin_file -cell rp_inst bitstreams/config2_partial.bit
close_design

puts "BIN file generation completed."
exit
