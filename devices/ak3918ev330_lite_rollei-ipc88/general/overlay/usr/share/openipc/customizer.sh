#!/bin/sh
#
# Perform basic settings on a known IP camera
#
# Rollei IPC-88: AK3918EV330 (AK3918EN080 V330L), CVSENS CV2003, 8 MB NOR,
# AltoBeam ATBM603x USB Wi-Fi (007a:888b), pan/tilt steppers on GPIO, IR-cut
# filter, IR LEDs, microSD, no Ethernet. PCB JSOA301_V2.0.
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/ak3918ev330_lite_rollei-ipc88-nor.tgz'
#
#
# Set wlan device and credentials if need. The device tree powers the module.
#
fw_setenv wlandev atbm603x-generic-usb
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
#
# Set custom majestic settings
#
# IR-cut on 42/81: a pulse on 81 opens the filter for night, one on 42 closes
# it for day. IR LEDs on 5, active high.
cli -s .nightMode.irCutPin1 81
cli -s .nightMode.irCutPin2 42
cli -s .nightMode.backlightPin 5
# Day and night by the exposure: there is no light sensor. Under a room's lamps
# the gain is already at its limit, so night also waits for the picture to be
# this dark (isp_avelum: 23-63 with the lamps on, 0-5 with them off or dimmed).
# The way back needs no value of its own: every 10 minutes Majestic looks with
# the IR LEDs off, and the lamps alone are then enough for day.
cli -s .nightMode.lightMonitor true
cli -s .nightMode.autoNightLuma 10
cli -s .video0.codec h264
#
#
# Pan/tilt through gpio-motors: Majestic for Anyka cannot load majestic-af.
# 2 ms per half-step is about 34 degrees/s; at 1 ms the pan motor did not run
# cleanly.
fw_setenv ptz_control gpio
fw_setenv ptz_gpio '8 9 68 69 7 6 67 66'
fw_setenv ptz_step_delay 2
fw_setenv ptz_caps 'pan tilt'

exit 0
