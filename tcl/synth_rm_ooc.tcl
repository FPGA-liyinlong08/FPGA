# Synthesis script for Reconfigurable Modules
puts "Synthesizing RM 1..."
read_verilog hdl/rm_led_v1.v
synth_design -mode out_of_context -top rm_led_v1 -part xcku060-ffva1156-2-e
write_checkpoint -force checkpoints/rm1_synth.dcp

exit
