#!/bin/sh
#
# VStarcam C8622 lamp lines. S30customizer runs this script on every boot.
#
# GPIO62 (active low) controls wifi module power.
# PB17 (GPIO49) is the shared brightness line for both lamps: held high,
# GPIO61 (IR) and GPIO50 (white) become plain on/off switches that
# majestic's nightMode drives. Park the lamps off at boot.
#
for p in 49 61 62 50; do
	echo "$p" > /sys/class/gpio/export 2>/dev/null
	echo out > "/sys/class/gpio/gpio$p/direction" 2>/dev/null
done
echo 1 > /sys/class/gpio/gpio49/value
echo 0 > /sys/class/gpio/gpio61/value
echo 0 > /sys/class/gpio/gpio62/value
echo 0 > /sys/class/gpio/gpio50/value

exit 0
