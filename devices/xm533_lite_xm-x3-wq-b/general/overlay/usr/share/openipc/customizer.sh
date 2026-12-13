#!/bin/sh
#
# Perform basic settings on a known IP camera
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/xm533_lite_xm-x3-wq-b-nor.tgz'
#
# Set wlan device and credentials if need
#
fw_setenv wlandev ssv6020-xm533-x3-wq-b
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
fw_setenv sdio_slot 1
fw_setenv sdio_pdn 11
#
# Set pan/tilt motor pins for open_motor
#
fw_setenv motor_params 'gpio_pin=8,9,1007,1006,33,36,89,1009,-1,-1,-1,-1 auto_test=0'
#
# Set custom majestic settings
#
cli -s .nightMode.irCutPin1 140
cli -s .nightMode.irCutPin2 139
cli -s .nightMode.backlightPin 86
cli -s .nightMode.whiteLightPin 87
cli -s .nightMode.switchBy exposure
cli -s .audio.speakerPin 138
cli -s .audio.outputEnabled true
cli -s .image.mirror true
cli -s .image.flip true
cli -s .image.rotate 0

exit 0
