project_new lab3 -overwrite
set_global_assignment -name FAMILY "Cyclone II"
set_global_assignment -name DEVICE EP2C20F484C7
set_global_assignment -name TOP_LEVEL_ENTITY lab3
set_global_assignment -name PROJECT_OUTPUT_DIRECTORY output_files
set_global_assignment -name VERILOG_FILE lab3.v
set_global_assignment -name QIP_FILE nios_system/synthesis/nios_system.qip
source pins.tcl
project_close
