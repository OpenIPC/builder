#!/bin/sh
#
# Perform basic settings on a known IP camera
#
# Mercury / TP-Link MS200C v1.0: SSC325, GC2053 MIPI, 16 MiB SPI NOR,
# RTL8188FTV USB Wi-Fi (power on GPIO 16 active-high), 5-wire shared-coil
# pan/tilt steppers (phases 53/52/47/46, axis select GPIO 80: 1=pan, 0=tilt),
# speaker amp on GPIO 61, IR-cut on GPIO 78, IR LED on GPIO 14, reset button
# on GPIO 66 (active-low), status LEDs on GPIO 76 (green) / 77 (red).
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/ssc325_lite_mercury-ms200c-nor.tgz'
#
#
# Set sensor
#
fw_setenv sensor gc2053
#
#
# Set custom majestic settings
#
cli -s .image.mirror true
cli -s .image.flip true
cli -s .image.rotate 0
cli -s .video0.codec h264
cli -s .nightMode.irCutPin1 78
cli -s .nightMode.backlightPin 14
cli -s .nightMode.colorToGray true
cli -s .nightMode.lightMonitor true
cli -s .audio.enabled true
cli -s .audio.codec opus
cli -s .audio.srate 48000
cli -s .audio.volume 80
cli -s .audio.outputEnabled true
cli -s .audio.outputVolume 80
cli -s .audio.speakerPin 61
#
#
# Set wlan device and credentials if needed
#
fw_setenv wlandev rtl8188fu-ssc325-mercury-ms200c
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
#
# Set 5-wire shared-coil PTZ motor pins (phases A/B/C/D + select pin; 1=pan, 0=tilt)
#
fw_setenv ptz_control gpio
fw_setenv ptz_gpio '53 52 47 46 80'
fw_setenv ptz_select_invert 1
fw_setenv ptz_caps 'pan tilt'

exit 0
