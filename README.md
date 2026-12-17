# ЛР3 по САПР — вариант 2

Система на программном процессорном ядре Nios II и программа управления
светофорами на перекрёстке. Quartus II 13.0 SP1, Qsys, Nios II SBT for Eclipse.

| Параметр | Значение |
|---|---|
| Задание | регулирование движения на перекрёстке |
| Дороги | главная — 2 полосы, второстепенная — 2 полосы |
| Плата / ПЛИС | DE1 / EP2C20F484C7 (Cyclone II) |
| Процессор | Nios II/e, 50 МГц |
| Память | On-Chip RAM 16 КБ |

## Файлы

- `nios_system.qsys` — процессорная система (Nios II/e, память, JTAG UART, таймер, PIO);
- `nios_system.tcl` — скрипт, которым система собрана в Qsys;
- `lab3.v` — модуль верхнего уровня, подключает систему к выводам платы;
- `pins.tcl`, `lab3.sdc` — привязка выводов DE1 и тактовая частота 50 МГц;
- `lab3.qpf`, `lab3.qsf`, `create_project.tcl` — проект Quartus II;
- `software/traffic/main.c` — программа светофора на C;
- `software/traffic_bsp/settings.bsp` — настройки библиотеки поддержки платы.

## Светодиоды

На DE1 нет жёлтых светодиодов, жёлтый сигнал показан отдельными красными.

| Дорога | Красный | Жёлтый | Зелёный |
|---|---|---|---|
| Главная | LEDR9, LEDR8 | LEDR7, LEDR6 | LEDG7, LEDG6 |
| Второстепенная | LEDR1, LEDR0 | LEDR3, LEDR2 | LEDG1, LEDG0 |

SW0 = 1 включает ночной режим (мигает жёлтый), KEY0 — сброс процессора.

## Запуск на плате

1. Подключить DE1 через разъём BLASTER, переключатель RUN/PROG в положение RUN.
2. Quartus II: Tools → Programmer → Add File `output_files/lab3.sof` → Start.
3. Eclipse (workspace `C:\quartus\lab3\software`): правый щелчок `traffic` → Run As → Nios II Hardware.
