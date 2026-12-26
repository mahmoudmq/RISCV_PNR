ungroup_cells -flatten -all
define_name_rules  no_case -case_insensitive
change_names -rule no_case -hierarchy
change_names -rule verilog -hierarchy
set verilogout_no_tri true
set verilogout_equation  false


write_verilog -force_no_reference { std:HVTDECAP4.timing std:HVTDECAP8.timing std:HVTDECAP16.timing std:HVTDECAP32.timing std:HVTDECAP64.timing std:HVTFILL1.frame std:HVTFILL2.frame std:HVTFILL4.frame std:HVTFILL8.frame std:HVTFILL16.frame std:HVTFILL32.frame std:HVTFILL64.frame} ./output/sensor_digital_NoPhysicalOnly_NoPGPins.v

write_verilog -include { pg_netlist } -force_no_reference { std:HVTDECAP4.timing std:HVTDECAP8.timing std:HVTDECAP16.timing std:HVTDECAP32.timing std:HVTDECAP64.timing std:HVTFILL1.frame std:HVTFILL2.frame std:HVTFILL4.frame std:HVTFILL8.frame std:HVTFILL16.frame std:HVTFILL32.frame std:HVTFILL64.frame} ./output/sensor_digital_NoPhysicalOnly_WithPGPins.v

write_verilog -include { physical_only_cells } ./output/sensor_digital_WithPhysicalOnly_NoPGPins.v

write_verilog -include { pg_netlist physical_only_cells } ./output/sensor_digital_WithPhysicalOnly_WithPGPins.v


foreach corner [get_object_name [get_corners ]] {
	write_parasitics -output ./output/${design}_${corner} -compress -corner $corner
}
