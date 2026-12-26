set design riscv_core
# Variables

set_app_var search_path ""

# Synopsys setup variable
set synopsys_auto_setup true
# Formality Setup File
set_svf "./output/${design}.svf"
#set_svf "default.svf"

##################### Reference Container #####################
# Read Reference Design Verilog Files

set rtl_files  ""

read_sverilog -container Ref $rtl_files

# Read Reference technology libraries
read_db -container Ref ""

# set the top Reference Design
set_reference_design $design
set_top $design

#################### Implementation Container #####################
# Read Implementation Design Files
read_verilog -container Imp -netlist ""

# Read Implementation technology libraries
read_db -container Imp ""

# set the top Implementation Design
set_implementation_design $design
set_top $design

###################### Matching Compare points ####################
match
######################### Run Verification ########################
set successful [verify]
if {!$successful} {
diagnose
analyze_points -failing
}
########################### Reporting #############################
report_passing_points > ./report/passing_points.rpt
report_failing_points > ./report/failing_points.rpt
report_aborted_points > ./report/aborted_points.rpt
report_unverified_points > ./report/unverified_points.rpt
quit
