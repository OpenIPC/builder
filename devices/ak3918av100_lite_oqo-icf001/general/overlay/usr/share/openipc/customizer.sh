#!/bin/sh
#
# Perform basic settings on this camera.
#
# Updates come from this device's own build, not from the family image: the
# uImage carries the board's devicetree, and a family image would bring the
# EVB's back (microSD card detect on GPIO 9 instead of 4, no Wi-Fi power rail),
# which leaves the camera without its card and without Wi-Fi.
#
# S30customizer runs this once and touches /etc/custom.ok whatever the exit
# code, so a failure here never blocks the boot — but it must not pass
# silently: without `wlandev` the Wi-Fi driver never loads, and without
# `upgrade` the camera takes its next update from the family image and loses
# the card and the Wi-Fi with it.
set_env() {
	if ! fw_setenv "$1" "$2"; then
		echo "customizer: fw_setenv $1 failed; $1 keeps its old value" >&2
		logger -t customizer "fw_setenv $1 failed; $1 keeps its old value" 2>/dev/null
		return 1
	fi
}

rc=0
set_env upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/ak3918av100_lite_oqo-icf001-nor.tgz' || rc=1

# The sensor is the MIS5001, which reports MIS4001's chip id: the driver and
# the tuning in the image carry the mis4001 names. Naming it here makes
# load_anyka load open_sensor_mis4001 by name and S31hostname name the camera
# ak3918av100-mis4001; without it a clean (erased) env falls back to the
# build default openipc-ak3918av100 and load_anyka tries every sensor module.
set_env sensor mis4001 || rc=1

# The radio is a USB RTL8733BU whose 3.3 V rail is GPIO 98 (the line the EVB
# drives as mmc2's SDIO card power; this board has no SDIO device). The
# board's rtl8733bu-oqo-icf001 arm of /etc/wireless/usb (OpenIPC/firmware)
# raises the rail, loads the driver and waits for wlan0; the generic
# rtl8733bu-generic arm would load the driver and leave the rail down.
set_env wlandev 'rtl8733bu-oqo-icf001' || rc=1

exit $rc
