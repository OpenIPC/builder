#!/bin/sh
#
# Mercury MIPC251-4 lamps. S30customizer runs this script on every boot.
#
# GPIO 15 is the fill lamp (high lights it, low turns it off) and GPIO 14 the
# vendor's ir_led pin; neither is driven until majestic's nightMode comes up,
# and left floating the lamp is lit from power-on. Park both low.
#
echo 15 > /sys/class/gpio/export 2>/dev/null
echo out > /sys/class/gpio/gpio15/direction 2>/dev/null
echo 0 > /sys/class/gpio/gpio15/value
echo 14 > /sys/class/gpio/export 2>/dev/null
echo out > /sys/class/gpio/gpio14/direction 2>/dev/null
echo 0 > /sys/class/gpio/gpio14/value

exit 0
