package require -exact qsys 13.0
create_system nios_system
set_project_property DEVICE_FAMILY "Cyclone II"
set_project_property DEVICE EP2C20F484C7

add_instance clk_0 clock_source
set_instance_parameter_value clk_0 clockFrequency 50000000
set_instance_parameter_value clk_0 clockFrequencyKnown true

add_instance cpu altera_nios2_qsys
set_instance_parameter_value cpu impl Tiny
add_instance onchip_mem altera_avalon_onchip_memory2
set_instance_parameter_value onchip_mem memorySize 16384
set_instance_parameter_value onchip_mem dataWidth 32
set_instance_parameter_value onchip_mem writable true
add_instance jtag_uart altera_avalon_jtag_uart
add_instance timer altera_avalon_timer
add_instance switches altera_avalon_pio
set_instance_parameter_value switches width 10
set_instance_parameter_value switches direction Input
add_instance leds altera_avalon_pio
set_instance_parameter_value leds width 10
set_instance_parameter_value leds direction Output
add_instance ledg altera_avalon_pio
set_instance_parameter_value ledg width 8
set_instance_parameter_value ledg direction Output

set_instance_parameter_value cpu resetSlave onchip_mem.s1
set_instance_parameter_value cpu resetOffset 0x0
set_instance_parameter_value cpu exceptionSlave onchip_mem.s1
set_instance_parameter_value cpu exceptionOffset 0x20

foreach i {cpu jtag_uart timer switches leds ledg} { add_connection clk_0.clk $i.clk }
add_connection clk_0.clk onchip_mem.clk1
foreach i {cpu.reset_n jtag_uart.reset timer.reset switches.reset leds.reset ledg.reset onchip_mem.reset1} {
  add_connection clk_0.clk_reset $i
  add_connection cpu.jtag_debug_module_reset $i
}

proc dm {slave base} {
  add_connection cpu.data_master $slave
  set_connection_parameter_value cpu.data_master/$slave baseAddress $base
}
dm onchip_mem.s1 0x00004000
dm cpu.jtag_debug_module 0x00008800
dm jtag_uart.avalon_jtag_slave 0x00009000
dm timer.s1 0x00009020
dm switches.s1 0x00009040
dm leds.s1 0x00009050
dm ledg.s1 0x00009060
add_connection cpu.instruction_master onchip_mem.s1
set_connection_parameter_value cpu.instruction_master/onchip_mem.s1 baseAddress 0x00004000
add_connection cpu.instruction_master cpu.jtag_debug_module
set_connection_parameter_value cpu.instruction_master/cpu.jtag_debug_module baseAddress 0x00008800

add_connection cpu.d_irq jtag_uart.irq
set_connection_parameter_value cpu.d_irq/jtag_uart.irq irqNumber 0
add_connection cpu.d_irq timer.irq
set_connection_parameter_value cpu.d_irq/timer.irq irqNumber 1

add_interface clk clock sink
set_interface_property clk EXPORT_OF clk_0.clk_in
add_interface reset reset sink
set_interface_property reset EXPORT_OF clk_0.clk_in_reset
foreach p {switches leds ledg} {
  add_interface ${p}_external_connection conduit end
  set_interface_property ${p}_external_connection EXPORT_OF $p.external_connection
}
save_system nios_system.qsys
