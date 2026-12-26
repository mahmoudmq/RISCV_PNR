
remove_corners -all
remove_modes -all
remove_scenarios -all


create_mode $mode
current_mode $mode

foreach corner "$slow $fast" {

create_corner $corner
current_corner $corner


	if {$corner == $slow} {
         create_scenario -name ${WC_scenario} -mode $mode -corner $corner
	set_temperature -40.0 -corner $corner
	set_voltage 0.75 -corner $corner
	} elseif {$corner == $fast} {
         create_scenario -name ${BC_scenario} -mode $mode -corner $corner
	set_temperature 125 -corner $corner
	set_voltage 0.95 -corner $corner
	}
		
}


