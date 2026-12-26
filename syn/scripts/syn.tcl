set design riscv_core
set_svf "./output/${design}.svf"

set_app_var search_path "/home/ICer/ASIC/RISCV/pdk/dbs/hvt \
                         /home/ICer/ASIC/RISCV/pdk/dbs/rvt \
                         /home/ICer/ASIC/RISCV/pdk/dbs/lvt \
                         /home/ICer/ASIC/RISCV/rtl/riscv-master/include \
                         /home/ICer/ASIC/RISCV/rtl/riscv-master"

########################### target/link library #############################
set_app_var link_library "* saed32hvt_ss0p75vn40c.db \
                            saed32rvt_ss0p75vn40c.db \
                            saed32lvt_ss0p75vn40c.db"

set_app_var target_library "saed32hvt_ss0p75vn40c.db \
                            saed32rvt_ss0p75vn40c.db \
                            saed32lvt_ss0p75vn40c.db"

sh rm -rf work
sh mkdir -p work
define_design_lib work -path ./work

########################### RTL files  #############################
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
compile_ultra

########################### Reporting #############################
report_area > ./report/synth_area.rpt
report_cell > ./report/synth_cells.rpt
report_qor  > ./report/synth_qor.rpt
report_resources > ./report/synth_resources.rpt
report_timing -max_paths 10 > ./report/synth_timing.rpt 
report_power     > ./report/synth_power.rpt
report_threshold_voltage_group > ./report/synth_vt.rpt
 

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
