/*
 * ЛР3. Система управления движением на перекрёстке (вариант 2)
 * Главная дорога - 2 полосы, второстепенная - 2 полосы. Плата DE1, Nios II/e.
 *
 * Раскладка светодиодов (на DE1 нет жёлтых, "жёлтый" - отдельные красные):
 *   Главная:        красный LEDR9, LEDR8   жёлтый LEDR7, LEDR6   зелёный LEDG7, LEDG6
 *   Второстепенная: красный LEDR1, LEDR0   жёлтый LEDR3, LEDR2   зелёный LEDG1, LEDG0
 * SW0 = 1 - ночной режим: на обеих дорогах мигает жёлтый.
 */
#include <stdio.h>
#include <unistd.h>                    /* usleep */
#include "system.h"                    /* базовые адреса компонентов из Qsys */
#include "altera_avalon_pio_regs.h"    /* макросы доступа к PIO */

/* биты красных светодиодов (порт leds) */
#define MAIN_RED     ((1 << 9) | (1 << 8))
#define MAIN_YELLOW  ((1 << 7) | (1 << 6))
#define SIDE_YELLOW  ((1 << 3) | (1 << 2))
#define SIDE_RED     ((1 << 1) | (1 << 0))
/* биты зелёных светодиодов (порт ledg) */
#define MAIN_GREEN   ((1 << 7) | (1 << 6))
#define SIDE_GREEN   ((1 << 1) | (1 << 0))

/* длительности фаз, мс */
#define T_MAIN_GREEN  10000
#define T_SIDE_GREEN   6000
#define T_BLINK        3000
#define T_YELLOW       2000
#define T_HALF_BLINK    500

static void set_lights(int red, int green)
{
    IOWR_ALTERA_AVALON_PIO_DATA(LEDS_BASE, red);
    IOWR_ALTERA_AVALON_PIO_DATA(LEDG_BASE, green);
}

static int night_mode(void)
{
    return IORD_ALTERA_AVALON_PIO_DATA(SWITCHES_BASE) & 0x1;
}

/* пауза с проверкой ночного режима; возвращает 1, если включён ночной режим */
static int wait_ms(int ms)
{
    while (ms > 0) {
        if (night_mode())
            return 1;
        usleep(100000);
        ms -= 100;
    }
    return 0;
}

/* мигание зелёным: red - постоянно горящие красные, green - мигающие зелёные */
static int blink_green(int red, int green)
{
    int i;
    for (i = 0; i < T_BLINK / (2 * T_HALF_BLINK); i++) {
        set_lights(red, green);
        if (wait_ms(T_HALF_BLINK)) return 1;
        set_lights(red, 0);
        if (wait_ms(T_HALF_BLINK)) return 1;
    }
    return 0;
}

static void night(void)
{
    printf("Ночной режим: мигает жёлтый\n");
    while (night_mode()) {
        set_lights(MAIN_YELLOW | SIDE_YELLOW, 0);
        usleep(T_HALF_BLINK * 1000);
        set_lights(0, 0);
        usleep(T_HALF_BLINK * 1000);
    }
    printf("Дневной режим\n");
}

int main(void)
{
    printf("Светофор: главная 2 полосы, второстепенная 2 полосы\n");
    while (1) {
        if (night_mode()) { night(); continue; }

        printf("Фаза 1: главная - зелёный, второстепенная - красный\n");
        set_lights(SIDE_RED, MAIN_GREEN);
        if (wait_ms(T_MAIN_GREEN)) continue;

        printf("Фаза 2: главная - мигающий зелёный\n");
        if (blink_green(SIDE_RED, MAIN_GREEN)) continue;

        printf("Фаза 3: главная - жёлтый\n");
        set_lights(MAIN_YELLOW | SIDE_RED, 0);
        if (wait_ms(T_YELLOW)) continue;

        printf("Фаза 4: главная - красный, второстепенная - зелёный\n");
        set_lights(MAIN_RED, SIDE_GREEN);
        if (wait_ms(T_SIDE_GREEN)) continue;

        printf("Фаза 5: второстепенная - мигающий зелёный\n");
        if (blink_green(MAIN_RED, SIDE_GREEN)) continue;

        printf("Фаза 6: второстепенная - жёлтый\n");
        set_lights(MAIN_RED | SIDE_YELLOW, 0);
        if (wait_ms(T_YELLOW)) continue;
    }
    return 0;
}
