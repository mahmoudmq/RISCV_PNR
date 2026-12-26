##############################################################
# Common design settings
# Created by M&M
##############################################################
### design information
set design "riscv_core"

### Design Data ###############################################

#search_path
set search_path "/home/ICer/ASIC/RISCV/pdk/dbs/hvt \
/home/ICer/ASIC/RISCV/rtl/riscv-master/include /home/ICer/ASIC/RISCV/rtl/riscv-master"

set link_library "* saed32hvt_ss0p75vn40c.db"
set target_library "saed32hvt_ss0p75vn40c.db"

### design data directory
set GL_dir "/home/ICer/ASIC/RISCV/syn/output"
set pdk_dir "/home/ICer/ASIC/RISCV/pdk"

### ndm dir
sh rm -rf ndm
sh mkdir -p ndm

### gate level netlist files
set import_netlists     ""
lappend import_netlists "${GL_dir}/${design}.v"

### SDC files (to be added)
set cons "/home/ICer/ASIC/RISCV/syn/cons/cons.tcl"

### tech files
set tf "${pdk_dir}/tf/saed32nm_1p9m.tf"

### library files
set ndm_files ""
lappend ndm_files "${pdk_dir}/ndm/saed32_hvt.ndm"
lappend ndm_files "${pdk_dir}/ndm/saed32_lvt.ndm"
lappend ndm_files "${pdk_dir}/ndm/saed32_rvt.ndm"

set icc2rc_tech_cmax       "${pdk_dir}/tech/saed32nm_1p9m_Cmax.lv.tluplus"
set icc2rc_tech_cmin       "${pdk_dir}/tech/saed32nm_1p9m_Cmin.lv.tluplus"

set itf_tluplus_map         "${pdk_dir}/tech/saed32nm_tf_itf_tluplus.map"

### scenarios of each step
set mode "func"
set slow "cmax"
set fast "cmin"
set WC_scenario  "func_cmax"
set BC_scenario  "func_cmin"

## Antenna file 
set ant "/home/ICer/ASIC/RISCV/pdk/tf/"

### FloorPlan ###############################################

#util or bound
set FP_method "util"
set core_offset "5 5" 
#####

#For Util Method 
set core_utilization "0.5"
set side_ratio "2 1"
set shape "R"

## For Bound Method 
set boundary "{0 0} {600 600}"

### cells type settings
set fillers_ref     "*/SHFILL128_HVT */SHFILL64_HVT */SHFILL3_HVT */SHFILL2_HVT */SHFILL1_HVT"
set endcap_left     "*/SHFILL3_HVT"
set endcap_right    "*/SHFILL3_HVT"
set endcap_top      "*/SHFILL3_HVT */SHFILL2_HVT */SHFILL1_HVT"
set endcap_bottom   "*/SHFILL3_HVT */SHFILL2_HVT */SHFILL1_HVT"
set tapcell_ref     "*/SHFILL3_HVT"
set holdfix_ref     "*/DELLN1X2_HVT */DELLN1X2_RVT */DELLN3X2_HVT */NBUFFX2_HVT */NBUFFX2_LVT */NBUFFX2_RVT */NBUFFX4_HVT */NBUFFX8_HVT"

# H & V layers for ports ##
set min_metal_ports "M6"
set max_metal_ports "M7"

#Power nets 
set pwr "VDD"
set gnd "VSS"


### PowerPlanning ###############################################
set std_rail_layer "M1"

set vertical_width "3"
set vertical_space "20"
set vertical_pitch [expr 2*$vertical_space + 2*$vertical_width]
set vertical_offset "0"

set horizontal_width "3"
set horizontal_space "20"
set horizontal_pitch [expr 2*$horizontal_space + 2*$horizontal_width]
set horizontal_offset "0"

set rail_width "0.06"

### Placement ###############################################
set spare_cells "*/NAND2X4_LVT  */NOR2X4_LVT"
set count_spare "15"

# H & V layers for ports ##
set min_metal_routing "M1"
set max_metal_routing "M8"

### CTS ###############################################
set clk_cells "*/INVX4_LVT */INVX8_LVT */INVX16_LVT"
set clk_max_trans "0.250"
set target_skew "0.150"

### Route ###############################################
set antenna_cells "*/saed32_lvt_std/ANTENNA_LVT */ */"


### ChipFinish ###############################################
set std_fillers "*/SHFILL128_HVT */SHFILL64_HVT   */SHFILL3_HVT */SHFILL2_HVT */SHFILL1_HVT \
 		*/SHFILL128_RVT */SHFILL64_RVT  */SHFILL3_RVT */SHFILL2_RVT */SHFILL1_RVT \
		*/SHFILL128_LVT */SHFILL64_LVT  */SHFILL3_LVT */SHFILL2_LVT */SHFILL1_LVT"

set decap_fillers "*/DCAP_HVT */DCAP_RVT */DCAP_RVT"



#################################################################
# END
#################################################################
