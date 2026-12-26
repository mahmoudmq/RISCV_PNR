set design riscv_core
set_svf "./output/${design}.svf"

set_app_var search_path ""

########################### target/link library #############################
set_app_var link_library ""
set_app_var target_library ""

sh rm -rf work
sh mkdir -p work
define_design_lib work -path ./work

########################### RTL files  #############################
set rtl_files  ""


########################### Reading RTL  #############################
analyze -library work -format sverilog $rtl_files
elaborate $design -lib work
current_design 

check_design
source ./cons/cons.tcl

########################### Check linking #############################
link

#ungroup -all -flatten -force
########################### Mapping & OPT #############################
#compile -map_effort medium
compile_ultra

########################### Reporting #############################
report_area > ./report/synth_area.rpt
report_cell > ./report/synth_cells.rpt
report_qor  > ./report/synth_qor.rpt
report_resources > ./report/synth_resources.rpt
report_timing -max_paths 10 > ./report/synth_timing.rpt 
 

define_name_rules  no_case -case_insensitive
change_names -rule no_case -hierarchy
change_names -rule verilog -hierarchy
set verilogout_no_tri	 true
set verilogout_equation  false

########################### Output #############################
write_sdc  output/${design}.sdc 
write -f ddc -hierarchy -output output/${design}.ddc  
write -hierarchy -format verilog -output output/${design}.v  


return
exit
