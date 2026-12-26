proc extendPinShapes {args} {
	parse_proc_arguments -args $args results 
	set snapState [get_snap_setting -enabled]
	set_snap_setting -enabled false
	foreach_in_collection pin [get_pins $results(-pins)] {
		set shape [create_shape -boundary [get_attribute [get_pins $pin] bbox] \
					-layer [get_attribute [get_pins $pin] layer] \
					-net [get_attribute [get_pins $pin] net.name] \
					-shape_type rect]
		switch $results(-direction) {
			"left" {set delta [list [list -$results(-length) 0 ] [list 0 0 ]]}
			"right" {set delta [list [list 0 0 ] [list $results(-length) 0 ] ]}
			"top" {set delta [list [list 0 0 ] [list 0 $results(-length) ] ]}
			"bottom" {set delta [list [list 0 -$results(-length)] [list 0 0 ]]}
		}
		resize_objects [get_shape $shape] -delta $delta
		set_attribute [get_shapes $shape] -name physical_status -value locked
	} 
	set_snap_setting -enabled $snapState
}
define_proc_attributes extendPinShapes \
	-info "extend the pin shapes" \
	-define_args {
		{-pins "collection/list of pins to extend"} 
		{-length "extension length"} 
		{-direction "should be top, bottom, left or right"}
	}

proc place_terminals_on_edge {ports edge layer offset_start space} {

# Procedure: place_terminals_on_edge
# Arguments:
#   ports => list of terminal names
#   edge => "left" or "right"
#   layer => routing layer (e.g., M3, M4)
#   offset_start => starting Y offset point for the first terminal 
#   space => spacing between terminals


    #layer 
    set pitch [get_attribute [get_layers $layer] pitch]
    set width [get_attribute [get_layers $layer] default_width]

    # Get core boundary
    set core_bbox [get_attribute [get_core_area] bbox]
    set llx [expr [lindex [lindex $core_bbox 0] 0] - 3.15]
    set lly [lindex [lindex $core_bbox 0] 1]
    set urx [expr [lindex [lindex $core_bbox 1] 0] +3.15]
    set ury [lindex [lindex $core_bbox 1] 1]


    #initial start
    set initial_start [expr $lly+$offset_start]

    # Comput spacing

    set spacing $space

    # Initial Y position
    set y [expr $lly + $initial_start]
    set y1 0
    foreach_in_collection port $ports {

        # Select X based on edge
        if {$edge eq "left"} {
            set x $llx
        } elseif {$edge eq "right"} {
            set x [expr $urx-3.15]
        } else {
            puts "ERROR: edge must be 'left' or 'right'"
            return
        }

        # Create terminal if it doesn't exist

            set shape [create_shape -shape_type rect -boundary "{$x $y} {[expr $x+3.15] [expr $y+$width]}"  -layer $layer]
            set ter [create_terminal -port [get_ports -physical_context $port] -object $shape]
            set_attribute -quiet $ter physical_staus locked
        
        # Move up for next terminal
        set y [expr {$y + $spacing}]
    }
}


