

set link_path " * /home/ICer/ASIC/RISCV/pdk/dbs/hvt/saed32hvt_ff0p95v125c.db /home/ICer/ASIC/RISCV/pdk/dbs/lvt/saed32lvt_ff0p95v125c.db /home/ICer/ASIC/RISCV/pdk/dbs/rvt/saed32rvt_ff0p95v125c.db "

read_verilog /home/ICer/ASIC/RISCV/pnr/output/riscv_core.v

current_design riscv_core
link
current_design

source /home/ICer/ASIC/RISCV/syn/cons/cons.tcl

read_parasitics ../../rcxt/cmin/cmin_t125.spef 

set_propagated_clock [all_clocks]

update_timing

save_session min.session

report_constraint -all_violators -significant_digits 4 > ./max_constr.rpt
report_timing -delay_type max -nworst 40 -significant_digits 4 > ./max_timing.rpt




exit
