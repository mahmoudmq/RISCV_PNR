set design riscv_core
# Variables

set_app_var search_path "/home/ICer/ASIC/RISCV/pdk/dbs/hvt \
/home/ICer/ASIC/RISCV/rtl/riscv-master/include /home/ICer/ASIC/RISCV/rtl/riscv-master"

# Synopsys setup variable
set synopsys_auto_setup true
# Formality Setup File
set_svf "./output/${design}.svf"
#set_svf "default.svf"

##################### Reference Container #####################
# Read Reference Design Verilog Files

set rtl_files  "riscv_config.sv  riscv_defines.sv riscv_tracer_defines.sv \
	alu_div.sv decoder.sv \
 	if_stage.sv \
 	register_file_ff.sv \
 	alu.sv \
  	exc_controller.sv \
	riscv_core.sv \
	compressed_decoder.sv  \
	ex_stage.sv  \
	load_store_unit.sv \
	controller.sv \
	hwloop_controller.sv  \
	mult.sv \
	cs_registers.sv \
     	hwloop_regs.sv \
    	prefetch_buffer.sv \
	debug_unit.sv  \
	id_stage.sv \
	prefetch_L0_buffer.sv \
	cluster_clock_gating.sv"

read_sverilog -container Ref $rtl_files

# Read Reference technology libraries
read_db -container Ref "saed32hvt_ss0p75vn40c.db"

# set the top Reference Design
set_reference_design $design
set_top $design

#################### Implementation Container #####################
# Read Implementation Design Files
read_verilog -container Imp -netlist "./output/${design}.v "

# Read Implementation technology libraries
read_db -container Imp "saed32hvt_ss0p75vn40c.db"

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
