#!/bin/sh
#
# Anjoy MC-L18 settings; S30customizer runs this on every boot, before
# majestic starts.
#
# The night tuning is the stock firmware's own (OpenIPC/firmware#3210), and
# majestic uses it only when isp.sensorConfigNight names it. customizer.sh
# runs once, on a camera with no settings, so an upgrade that keeps them
# would never get the key: write it wherever majestic.yaml has none. An
# owner's own value stays.
#
if [ -z "$(cli -g .isp.sensorConfigNight 2>/dev/null)" ]; then
	cli -s .isp.sensorConfigNight /etc/sensors/gc5603_night.bin
fi
