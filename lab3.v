// Файл верхнего уровня ЛР3 (плата DE1).
// Имена портов совпадают с именами в pins.tcl.
// Если Qsys назвал порты nios_system иначе - посмотри их в
// nios_system/synthesis/nios_system.v и поправь строки ниже.
module lab3
(
  input        CLOCK_50,   // генератор 50 МГц
  input  [0:0] KEY,        // KEY0 - сброс (нажата = 0)
  input  [9:0] SW,         // тумблеры
  output [9:0] LEDR,       // красные светодиоды
  output [7:0] LEDG        // зелёные светодиоды
);

  nios_system u0
  (
    .clk_clk                             (CLOCK_50),
    .reset_reset_n                       (KEY[0]),
    .switches_external_connection_export (SW),
    .leds_external_connection_export     (LEDR),
    .ledg_external_connection_export     (LEDG)
  );

endmodule
