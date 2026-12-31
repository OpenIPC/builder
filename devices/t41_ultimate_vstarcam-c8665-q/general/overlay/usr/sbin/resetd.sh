#!/bin/sh
# Reset button watcher, from OpenIPC/builder's t23_lite_jooan-q3r-u resetd.sh.
# Hold the button 5 s: the LED blinks and the camera is reset to defaults
# (firstboot wipes the overlay: root password, majestic.yaml, Wi-Fi files).
# Started in the background by muxes.sh.

[ -e /usr/share/openipc/gpio.conf ] && . /usr/share/openipc/gpio.conf

if [ -z "$button" ] || [ "$button" -lt 0 ]; then
	echo "GPIO pin for resetd is not set" | logger -t resetd
	exit 0
fi

if [ ! -d /sys/class/gpio/gpio$button ]; then
	echo "$button" > /sys/class/gpio/export
	echo in > /sys/class/gpio/gpio$button/direction
fi

count=0
while true; do
	if [ "$(cat /sys/class/gpio/gpio$button/value)" -eq 1 ]; then
		count=0
	else
		count=$((count + 1))
		# 20 counts at 0.25 s = 5 s held
		if [ $count -eq 20 ]; then
			if [ -n "$led1" ] && [ "$led1" -ge 0 ]; then
				i=0
				while [ $i -lt 10 ]; do
					gpio toggle "$led1"; usleep 300000
					gpio toggle "$led1"; usleep 300000
					i=$((i + 1))
				done >/dev/null 2>&1
			fi
			echo "RESETTING FIRMWARE" | logger -t resetd
			firstboot
		fi
	fi
	# busybox here has no fractional sleep: "sleep 0.25" fails at once and
	# would turn this into a busy loop, so usleep.
	usleep 250000
done
