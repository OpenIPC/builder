#!/bin/sh
#
# Perform basic settings on a known IP camera
# This script targets: Yeskamo NK02

#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/hi3518ev200_lite_yeskamo-nk02-nor.tgz'

#
# Set custom majestic settings
#
cli -s .nightMode.lightSensorPin 62
cli -s .nightMode.lightSensorInvert true
cli -s .nightMode.lightMonitor true
cli -s .nightMode.irCutPin1 65
cli -s .nightMode.irCutPin2 64
cli -s .nightMode.backlightPin 1
cli -s .video0.codec h264
cli -s .video0.fps 30

#
# Set wlan device
#
fw_setenv wlandev rtl8188eu-generic

#
# Blacklist mci driver
# There is no SD slot, so probing fails and delays boot.
#
fw_setenv extras hisi_mci.disabled=1


exit 0
