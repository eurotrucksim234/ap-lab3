# Проверка на плате DE1 (17.12.2026)

## Прошивка ПЛИС

Команда: `quartus_pgm -c "USB-Blaster [USB-0]" -m JTAG -o "p;output_files/lab3.sof"`

```
Info (209060): Started Programmer operation at Thu Dec 17 14:49:11 2026
Info (209016): Configuring device index 1
Info (209017): Device 1 contains JTAG ID code 0x020B30DD
Info (209007): Configuration succeeded -- 1 device(s) configured
Info (209011): Successfully performed operation(s)
Info (209061): Ended Programmer operation at Thu Dec 17 14:49:12 2026
Info: Quartus II 64-Bit Programmer was successful. 0 errors, 0 warnings
```

## Запуск программы (Run As -> Nios II Hardware)

Загрузка traffic.elf: `Downloaded 7KB in 0.1s`, `Verified OK`, `Starting processor at address 0x00004140`.

Вывод в Nios II Console:

```
Светофор: главная 2 полосы, второстепенная 2 полосы
Фаза 1: главная - зелёный, второстепенная - красный
Фаза 2: главная - мигающий зелёный
Фаза 3: главная - жёлтый
Фаза 4: главная - красный, второстепенная - зелёный
Фаза 5: второстепенная - мигающий зелёный
Фаза 6: второстепенная - жёлтый
Фаза 1: главная - зелёный, второстепенная - красный
```

Фазы идут по кругу, светодиоды на плате переключаются в том же порядке.

## Отладка (Debug As -> Nios II Hardware)

Точка останова на строке 86 `set_lights(SIDE_RED, MAIN_GREEN);`.
После Resume (F8): `Thread [1] (Suspended: Breakpoint hit.)`, `main() main.c:86`,
в консоли выведены приветствие и сообщение о фазе 1.

Результат: проверка пройдена.
