#!/bin/sh
#
# Perform basic settings on a known IP camera
#
# Add-on Wi-Fi camera of the Ginzzu HK-428W, HK-429W, HK-840W and HK-841W NVR
# kits: FH8856V100, JX-K05 5 MP MIPI sensor (board SENSOR-K05-V1.1), MT7601U
# USB Wi-Fi (board WIFI-TBW7601-V1.1). OpenIPC/firmware#3269, #3270.
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/fh8856v100_lite_ginzzu-hk-428w-nor.tgz'
#
#
# Set sensor, wlan device and credentials if need
#
fw_setenv sensor jxk05_mipi
fw_setenv wlandev mt7601u-fh8856v100-ginzzu
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678

exit 0
