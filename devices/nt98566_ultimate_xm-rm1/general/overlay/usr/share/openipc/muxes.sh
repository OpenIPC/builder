#!/bin/sh
#
# XM IPC-RM1-BLK562 pads, run by S30customizer at every boot, before
# S40network loads the Wi-Fi driver.
#
# The ATBM6062 is powered through DSI 7 (gpio 231), on when LOW (stock
# LIBXMDVR.json WlanParams "PowerGpio": [7, 7]). Nothing else drives the pin:
# left alone after a cold boot the module stays off, lsusb shows only the root
# hub and atbm606x_wifi_usb loads with no device, so there is no wlan0 and the
# web interface offers no Wi-Fi. Tested on the board: `gpio clear 231`
# enumerates 007a:6052 within seconds and wlan0 and p2p0 appear.
#
gpio clear 231 >/dev/null

# Give the module time to enumerate, so the driver S40network loads finds it.
i=0
while [ $i -lt 5 ] && ! grep -qs 6052 /sys/bus/usb/devices/*/idProduct; do
	sleep 1
	i=$((i + 1))
done

exit 0
