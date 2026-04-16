# JTAG Programming Script 
if { $argc < 1 } {
    puts "Usage: vivado -mode batch -source program_jtag.tcl -tclargs <bitfile>"
    exit 1
}
set bitfile [lindex $argv 0]

open_hw_manager
connect_hw_server -url localhost:3121
open_hw_target

# 自动获取第一个设备 (KU060)
set device [lindex [get_hw_devices] 0]
puts "Programming device: $device with $bitfile"

current_hw_device $device
set_property PROGRAM.FILE $bitfile $device
program_hw_devices $device

# 刷新状态
refresh_hw_device [lindex [get_hw_devices] 0]
puts "Programming successful."
exit
