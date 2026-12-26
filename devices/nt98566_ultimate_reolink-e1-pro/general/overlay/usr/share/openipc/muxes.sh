#!/bin/sh
# Reolink E1 Pro: AIC8800 Wi-Fi power enable.
# The stock firmware drives GPIO 133 high before loading the Wi-Fi driver.
if [ -d /sys/class/gpio ]; then
	echo 133 > /sys/class/gpio/export 2>/dev/null
	echo out > /sys/class/gpio/gpio133/direction 2>/dev/null
	echo 1 > /sys/class/gpio/gpio133/value 2>/dev/null
fi
exit 0
