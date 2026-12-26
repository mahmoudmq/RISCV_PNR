##############################################
########### 1. DESIGN SETUP ##################
##############################################
set_host_options -max_cores 4

sh date


set_host_options -max_cores 20



##################### INT Design #####################
source ./script/int_design.tcl

#create lib
create_lib ./ndm/${design} \
-technology $tf \
-ref_libs  ${ndm_files}

#For checking
report_ref_libs


#Read Netlist
read_verilog ${import_netlists}

#MCMM
source ./script/scenario.tcl

#nxtgrd
current_corner $slow
read_parasitic_tech \
-tlup  $icc2rc_tech_cmax \
-layermap $itf_tluplus_map \
-name nxt_slow


set_parasitic_parameters -corner [current_corner] \
-late_spec nxt_slow \
-early_spec nxt_slow

current_corner $fast
read_parasitic_tech \
-tlup  $icc2rc_tech_cmin \
-layermap $itf_tluplus_map \
-name nxt_fast

set_parasitic_parameters -corner [current_corner] \
-late_spec nxt_fast \
-early_spec nxt_fast


##For Checking 
report_parasitic_parameters 

report_scenarios

#Open if needed 
#set_scenario_status -leakage_power true -dynamic_power true [get_scenarios]
#report_scenarios



current_scenario $WC_scenario
source -e -v $cons


save_block -as ${design}_imported

##############################################
########### 2. Floorplan #####################
##############################################

## Create Starting Floorplan
############################

source ./script/tracks.tcl

if {$FP_method == "util"} {
# First method 
initialize_floorplan -core_utilization $core_utilization -shape $shape -side_ratio $side_ratio -core_offset $core_offset
} elseif {$FP_method == "bound"} {
# Second method 
initialize_floorplan -boundary $boundary -flip_first_row true -core_offset $core_offset -control_type die -use_site_row
} else { echo "Error: FP is not initialized"}

#Open if needed
#snap_objects [get_terminals *]

#create_placement_blockage -name MacroPB -boundary [get_attribute [get_cells $macro_m ] boundary]

#Place pins using specified layers
set_ignored_layers -min_routing_layer $min_metal_ports -max_routing_layer $max_metal_ports

#Place ports
place_pins -ports [get_ports *]
set_fixed_objects [get_terminals]

#######################################

#Place boundary cells Top/Bottom/Left/Right
create_boundary_cells \
	-left_boundary_cell $endcap_left \
	-right_boundary_cell $endcap_right \
	-top_boundary_cell $endcap_top \
	-bottom_boundary_cell $endcap_bottom


#To start Power Mesh
create_net $pwr -power
create_net $gnd -ground

connect_pg_net -net $pwr [get_pins -hierarchical "*/VDD*"]
connect_pg_net -net $gnd [get_pins -hierarchical "*/VSS*"]


save_block -as ${design}_fp

##################################################
########### 3. POWER NETWORK #####################
##################################################
remove_pg_via_master_rules -all
remove_pg_patterns -all
remove_pg_strategies -all
remove_pg_strategy_via_rules -all


set_app_options -name plan.pgroute.disable_via_creation -value true

create_pg_mesh_pattern P_M \
-parameters {l1 w1 s1 p1 o1 l2 w2 s2 p2 o2} \
-layers { \
{ {horizontal_layer: @l1} {width: @w1} {spacing: @s1} {pitch: @p1} {offset: @o1}} \
{ {vertical_layer: @l2}   {width: @w2} {spacing: @s2} {pitch: @p2} {offset: @o2}} \
}

#Create Region 
create_pg_region PG1 -core
#create_pg_region PG1 -design_boundary
#resize_objects [get_pg_regions PG1] -delta {{0 0} {0 5}}

set_pg_strategy mesh_M7M6 -pattern {{name: P_M} {nets: {$pwr $gnd}} \
{parameters: {M7 $horizontal_width $horizontal_space $horizontal_pitch $horizontal_offset M6 $vertical_width $vertical_space $vertical_pitch $vertical_offset}}} -pg_regions PG1 

set_pg_strategy mesh_M9M8 -pattern {{name: P_M} {nets: {$pwr $gnd}} \
{parameters: {M9 $horizontal_width $horizontal_space $horizontal_pitch $horizontal_offset M8 $vertical_width $vertical_space $vertical_pitch $vertical_offset}}} -pg_regions PG1 -extension { {{stop:design_boundary_and_generate_pin}} } 



compile_pg -strategies {mesh_M9M8 mesh_M7M6 }


#############################################################################################
## Create std rail
#VDD VSS
create_pg_std_cell_conn_pattern std_rail_conn1 -rail_width $rail_width -layers $std_rail_layer

set_pg_strategy  std_rail -pattern {{name : std_rail_conn1} {nets: "VDD VSS"}} -core

compile_pg -strategies std_rail

##With drc will not run, check later with pg_drc ####
create_pg_vias -from_layers M6 -to_layers M1 -nets "$pwr $gnd" -drc no_check
create_pg_vias -from_layers M9 -to_layers M6 -nets "$pwr $gnd" -drc no_check

set_app_options -name plan.pgroute.disable_via_creation -value false
 
#############################################################################################

#Checking 
check_pg_drc
check_pg_connectivity
check_pg_missing_vias


#Fixed Terminals
set_fixed_objects [get_terminals]

save_block -as ${design}_power
 

set_switching_activity -toggle_rate 1 -static_probability 0.5 [all_registers]
set_switching_activity -toggle_rate 1 -static_probability 0.5 [all_inputs]

report_power -hierarchy

analyze_power_plan -voltage 0.95 -power_budget 57.9 -use_terminals_as_pads -nets {VDD VSS}

#################################################################
### General APP Options #########################################
#################################################################

set_app_var sh_continue_on_error true

#Placement
set_app_options -name opt.tie_cell.max_fanout -value 15

set_app_options -name plan.place.congestion_driven_mode -value both
set_app_options -name place.coarse.increased_cell_expansion -value true
set_app_options -name place.coarse.congestion_layer_aware -value true 
set_app_options -name place.coarse.continue_on_missing_scandef -value true

set_app_option -name place.coarse.congestion_driven_max_util -value 0.2
set_app_options -name place.coarse.max_density -value 0.2

set_app_options -name place.coarse.target_routing_density -value 0.4

set_app_options -name opt.common.user_instance_name_prefix -value "PLACE_"


##############################################
########### 4. Placement #####################
##############################################
puts "start_place"

source $ant

add_spare_cells -cell_name spareCells -lib_cell $spare_cells  \
 -num_instances $count_spare

#set_attribute [get_lib_cells */*TIE*] dont_touch false
set_lib_cell_purpose -include optimization [get_lib_cells */TIEH_HVT]
set_lib_cell_purpose -include optimization [get_lib_cells */TIEL_HVT]


set spare_cells_to_bePlaced [get_cells *spareCells*]
spread_spare_cells -cells $spare_cells_to_bePlaced
place_eco_cells -cells $spare_cells_to_bePlaced -legalize_only


add_tie_cells -objects $spare_cells_to_bePlaced -tie_low_lib_cells [get_lib_cells */TIEL_HVT]  -tie_high_lib_cells [get_lib_cells  */TIEH_HVT ] 
set_dont_touch $spare_cells_to_bePlaced
set_fixed_objects $spare_cells_to_bePlaced


### Min/Max routing layers
set_ignored_layers -min_routing_layer $min_metal_routing -max_routing_layer $max_metal_routing
report_ignored_layers  


## INITIAL PLACEMENT
####################
set_host_options -max_cores 16
set_scenario_status $BC_scenario -active false
current_scenario $WC_scenario

#For Checking
report_scenarios

create_placement -congestion -congestion_effort high -timing_driven

#MEGA COMMAND: PLACE Optimization
place_opt

#IF needed
legalize_placement -incremental

connect_pg_net -net $pwr [get_pins -hierarchical "*/VDD*"]
connect_pg_net -net $gnd [get_pins -hierarchical "*/VSS*"]

check_legality

## If no legalized cells => legalize_placement -effort high -incremental
#Check Congestion & Pin/Cell desinsty 

#if {[sizeof_collection $tie_pins] > 0 } {
# connect_tie_cells -objects $tie_pins \
#                  -obj_type port_inst \
#  -tie_low_lib_cell  */LOGIC0_X1 \
#  -tie_high_lib_cell */LOGIC1_X1
#}

puts "finish_place"

save_block -as ${design}_placed
start_gui

#Checking
report_constraints -all_violators -max_delay  -nosplit -verbose > rpt/place_total_worst.rpt
report_utilization > rpt/place_util.rpt
report_qor -summary > rpt/place_qor_sum.rpt


##############################################
########### 5. CTS       #####################
##############################################

#CTS
set_app_options -name cts.common.max_fanout -value 10

#AntennaGeneral-CTS
set_app_options -name route.detail.antenna -value true
set_app_options -name route.detail.hop_layers_to_fix_antenna -value true
set_app_options -name route.detail.antenna_fixing_preference -value hop_layers

set_app_options -name cts.common.user_instance_name_prefix -value "CTS_"
set_app_options -name opt.common.user_instance_name_prefix -value "CTS_"


puts "start_cts"

set_host_options -max_cores 16
set_scenario_status $BC_scenario -active true
current_scenario $WC_scenario

#For Checking
report_scenarios

#reset all options
remove_clock_tree_options -all -target_latency -target_skew -max_levels


#Specify clock cells
set_lib_cell_purpose -exclude cts [get_lib_cells]


set_lib_cell_purpose -include cts $clk_cells
set_lib_cell_purpose -include hold [get_lib_cells */*DEL*]

report_lib_cells -columns {name valid_purposes} -objects [get_lib_cells] > rpt/clk_cell_purposes.rpt

#set_lib_cell_purpose -include hold [get_lib_cells */*DEL*]

#create_routing_rule clknet_NDR -multiplier_spacing 2 -multiplier_width 2
#set_clock_routing_rules -net_type root -rules clknet_NDR -max_routing_layer M9 -min_routing_layer M3
#set_clock_routing_rules -net_type internal -rules clknet_NDR -max_routing_layer M9 -min_routing_layer M3
#set_clock_routing_rules -default_rule -max_routing_layer M9 -min_routing_layer M3


set_max_transition -clock_path $clk_max_trans [get_clocks]

set_clock_tree_options -corners [all_corners ] -target_skew $target_skew


## Set Clock Physical Constraints
## Clock Non-Default Ruls (NDR) - Set it to be double width and double spacing
### define_routing_rule my_route_rule  \
###   -widths   {metal3 0.14 metal4 0.28 metal5 0.28} \
###   -spacings {metal3 0.14 metal4 0.28 metal5 0.28}

### set_clock_tree_options -clock_trees clk \
###                        -routing_rule my_route_rule  \
###       -layer_list "metal3 metal4 metal5"

## To avoid NDR at clock sinks
#set_clock_tree_options -use_default_routing_for_sinks 1

#report_clock_tree -settings
report_clock_settings

## Clock Tree : Synhtesis, Optimization, and Routing
####################################################
set cts_enable_drc_fixing_on_data true


#MEGA COMMAND: CLK Optimization
clock_opt 


## 3- Clock Tree Routing
#route_group -all_clock_nets
#analyze
connect_pg_net -net $pwr [get_pins -hierarchical "*/VDD*"]
connect_pg_net -net $gnd [get_pins -hierarchical "*/VSS*"]


puts "finish_cts"

save_block -as ${design}_cts

report_timing -nosplit -max_paths 20 -input_pins -capacitance -transition_time -nets -delay_type max -path_type full_clock_expanded > rpt/cts_total_S_worst.rpt
report_timing -nosplit -max_paths 20 -input_pins -capacitance -transition_time -nets -delay_type min -path_type full_clock_expanded > rpt/cts_total_H_worst.rpt

#Check only CTS cells are used 
report_clock_qor -type area > rpt/cts_clk_repeaters.rpt

report_utilization > rpt/cts_util.rpt
report_qor -summary > rpt/cts_qor_sum.rpt

##############################################
########### 6. Routing   #####################
##############################################

#Route
set_app_options -name route.common.global_min_layer_mode -value allow_pin_connection
set_app_options -name route.common.connect_within_pins_by_layer_name -value {{M1 via_wire_standard_cell_pins}}

#AntennaGeneral-Route
set_app_options -name route.detail.insert_diodes_during_routing -value true
set_app_options -name route.detail.antenna_fixing_preference -value use_diodes
set_app_options -name route.detail.diode_libcell_names -value $antenna_cells

puts "start_route"

set_host_options -max_cores 16
set_scenario_status $BC_scenario -active true
current_scenario $WC_scenario


#Global Route - Track Assignment - Route Detail (will create some shorts)
route_auto

#MEGA COMMAND: Route Optimization
route_opt

#Open if needed
#route_opt -xtalk_reduction 

#Open if needed
#route_detail -incremental 
#route_eco -open_net_driven true
#route_detail -incremental true -initial_drc_from_input true


connect_pg_net -net $pwr [get_pins -hierarchical "*/VDD*"]
connect_pg_net -net $gnd [get_pins -hierarchical "*/VSS*"]

report_timing -nosplit -max_paths 20 -input_pins -capacitance -transition_time -nets -delay_type max -path_type full_clock_expanded > rpt/route_total_S_worst.rpt
report_timing -nosplit -max_paths 20 -input_pins -capacitance -transition_time -nets -delay_type min -path_type full_clock_expanded > rpt/route_total_H_worst.rpt

check_routes -antenna true > rpt/route_drcs.rpt
check_routes -antenna 0 > rpt/route_drcs_wo_antenna.rpt

check_legality > rpt/route_legality.rpt 
report_utilization > rpt/route_util.rpt
report_qor -summary > rpt/route_qor_sum.rpt

check_lvs -max_errors 0 -report_floating_pins true > rpt/route_check_lvs.rpt

puts "finish_route"
save_block -as ${design}_route

##############################################
########### 7. Finishing #####################
##############################################

#DECAPS first
#create_stdcell_filler -lib_cell  $decap_fillers

#remove_stdcell_fillers_with_violation
#######
create_stdcell_filler -lib_cell $std_fillers -ignore_hard_blockages

connect_pg_net -net "VDD" [get_pins -hierarchical "*/VDD*"]
connect_pg_net -net "VSS" [get_pins -hierarchical "*/VSS "]


#Hidden
check_empty_space -1x_rule



#Final Reporting ##################################################

report_qor -summary > rpt/final_qor_sum.rpt
report_global_timing > rpt/final_global_timing.rpt
report_clock_qor -type area > final_clk_repeaters.rpt

report_timing -nosplit -max_paths 500 -input_pins -capacitance -transition_time -nets -delay_type max -path_type full_clock_expanded > rpt/final_total_S_worst.rpt
report_timing -nosplit -max_paths 500 -input_pins -capacitance -transition_time -nets -delay_type min -path_type full_clock_expanded > rpt/final_total_H_worst.rpt


check_routes -antenna 0 > rpt/final_drcs_wo_antenna.rpt
check_lvs -max_errors 0 -report_floating_pins true > rpt/final_check_lvs.rpt

report_utilization > rpt/final_util.rpt
check_legality > rpt/final_legality.rpt 

check_duplicates > rpt/duplicates.rpt
check_pg_drc > rpt/final_check_pg_drc.rpt
check_pg_connectivity -nets "$pwr $gnd" > rpt/final_check_pg_connectivity.rpt

save_block -as ${design}

#Final Output ##################################################
define_name_rules  no_case -case_insensitive
change_names -rule no_case -hierarchy
change_names -rule verilog -hierarchy
set verilogout_no_tri true
set verilogout_equation  false

#Netlist
write_verilog -force_no_reference $std_fillers  ./output/${design}_noFillers.v
write_verilog  ./output/${design}.v
#GDS 
write_gds ./output/${design}.gds 

#SPEF Files
foreach corner [get_object_name [get_corners ]] {
	write_parasitics -output ./output/${design}_${corner} -compress -corner $corner
}

save_block -as ${design}

close_blocks
save_lib
close_lib

start_gui
return #quit


### NOT CHECKED YET ##############
#VDD terminals ::: Done by hand ##
set die_area_bbox [get_die_Area]
set Power_Shapes [get_terminals VDD*]

  foreach_in_collection MET4_PW_Shape $Power_Shapes {
   
	set origin [lindex [get_attribute [get_terminals $MET4_PW_Shape] bbox] 0]
	set origin_x [lindex $origin 0]
	set origin_y [lindex $origin 1]
        set_virtual_pad -net VDD -coordinate "$origin_x $origin_y"  
	}


#VSS terminals ::: Done by hand ##
set die_area_bbox [get_attribute [current_block ] boundary]
set MET4_PW_Shapes [get_shapes -intersect $die_area_bbox -filter "net_type == ground && layer_name == MET4"]

  foreach_in_collection MET4_PW_Shape $MET4_PW_Shapes {
   
	set origin [lindex [get_attribute [get_shapes $MET4_PW_Shape] bbox] 1]
	set origin_x [lindex $origin 0]
	set origin_y [lindex $origin 1]
        set shape [create_shape -shape_type rect -boundary "{[expr $origin_x -5] [expr $origin_y -4]} {$origin_x $origin_y}"  -layer MET4 ]
        set ter [create_terminal -port [get_ports -physical_context VSS] -object $shape]
        set_attribute -quiet $ter physical_staus locked
	}


