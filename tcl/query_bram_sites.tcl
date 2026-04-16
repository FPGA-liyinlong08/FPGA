# This script is used to query and identify valid RAMB36/RAMB18 and DSP48 site ranges 
# that overlap with the user-defined SLICE pblock (SLICE_X50Y50:SLICE_X90Y150).
# The results are used to manually update the 'resize_pblock' commands in build_dfx.tcl.

open_checkpoint checkpoints/static_routed_bb.dcp
set slices [get_sites -range {SLICE_X50Y50:SLICE_X90Y150}]

# Method 2: Get all RAMB36 sites in the clock regions intersecting the slices
set crs [get_clock_regions -of_objects $slices]
set ramb36_cr [get_sites -of_objects $crs -filter {SITE_TYPE =~ "RAMB36*"}]
puts "RAMB36 sites in clock regions: [llength $ramb36_cr]"
puts "Sample: [lindex $ramb36_cr 0]"

# Print out a safe range string
set x_min 999
set x_max 0
set y_min 999
set y_max 0

foreach site $ramb36_cr {
    set name [get_property NAME $site]
    # RAMB36_X0Y0
    if {[regexp {RAMB36_X(\d+)Y(\d+)} $name match x_val y_val]} {
        if {$x_val < $x_min} { set x_min $x_val }
        if {$x_val > $x_max} { set x_max $x_val }
        if {$y_val < $y_min} { set y_min $y_val }
        if {$y_val > $y_max} { set y_max $y_val }
    }
}
puts "Suggested RAMB36 Range: RAMB36_X${x_min}Y${y_min}:RAMB36_X${x_max}Y${y_max}"

set x_min 999
set x_max 0
set y_min 999
set y_max 0
set ramb18_cr [get_sites -of_objects $crs -filter {SITE_TYPE =~ "RAMB18*"}]
foreach site $ramb18_cr {
    set name [get_property NAME $site]
    # RAMB18_X0Y0
    if {[regexp {RAMB18_X(\d+)Y(\d+)} $name match x_val y_val]} {
        if {$x_val < $x_min} { set x_min $x_val }
        if {$x_val > $x_max} { set x_max $x_val }
        if {$y_val < $y_min} { set y_min $y_val }
        if {$y_val > $y_max} { set y_max $y_val }
    }
}
puts "Suggested RAMB18 Range: RAMB18_X${x_min}Y${y_min}:RAMB18_X${x_max}Y${y_max}"
exit
