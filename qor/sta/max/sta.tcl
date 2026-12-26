

set link_path " * ../../../pdk/dbs/hvt/saed32hvt_ss0p75vn40c.db ../../../pdk/dbs/lvt/saed32lvt_ss0p75vn40c.db ../../../pdk/dbs/rvt/saed32rvt_ss0p75vn40c.db "

read_verilog ../../../pnr/output/riscv_core.v

current_design riscv_core
link
current_design

source ../../../syn/cons/cons.tcl

read_parasitics ../../rcxt/cmax/cmax_tm40.spef 

set_propagated_clock [all_clocks]

update_timing

save_session max.session

report_constraint -all_violators -significant_digits 4 > ./max_constr.rpt
report_timing -delay_type max -nworst 40 -significant_digits 4 > ./max_timing.rpt



exit 

