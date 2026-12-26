#pt_shell -multi_scenario



file delete -force ./work
set eco_enable_more_scenarios_than_hosts true
set report_default_significant_digits 3
set timing_report_unconstrained_paths true
set timing_remove_clock_reconvergence_pessimism true
set multi_scenario_working_directory ./work
set multi_scenario_merged_error_log ./work/error_log.txt



############################################################

set_host_options -name my_hosts -num_processes 2 -max_cores 1

############################################################



set eco_fix_buffers  " NBUFFX2_LVT NBUFFX2_RVT  NBUFFX2_HVT NBUFFX8_LVT NBUFFX8_RVT NBUFFX8_HVT NBUFFX4_LVT NBUFFX4_RVT NBUFFX4_HVT "

############################################################

create_scenario -name WC  -image  ../sta/max/max.session/
create_scenario -name BC  -image  ../sta/min/min.session/


############################################################

start_hosts -timeout 360
report_host_usage -nosplit
current_session -all
remote_execute { current_design }
remote_execute { set_propagated_clock [all_clocks ] }
set_app_var eco_report_unfixed_reason_max_endpoints 50

############################################################

fix_eco_timing -type setup 
fix_eco_timing -type hold -methods {size_cell insert_buffer}  -buffer_list $eco_fix_buffers



############################################################



report_constraint -all_violators -nosplit -min_delay -pba_mode path
report_constraint -all_violators -nosplit -max_delay -pba_mode path


remote_execute { write_changes -format icctcl -output /mnt/hgfs/R4/RISCV/qor/dmsa/eco.tcl }
