#!/bin/sh
#
# Perform basic settings on a known IP camera
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/xm530v200_lite_xm-x2-wq-bl-nor.tgz'
#
# Set wlan device and credentials if need
#
fw_setenv wlandev ssv6x5x-xm530v200-x2-wq-bl
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
# Set the SD card power pad
#
fw_setenv sdio_pdn 0
#
# Set custom majestic settings
#
cli -s .nightMode.irCutPin1 165
cli -s .nightMode.irCutPin2 166
cli -s .nightMode.backlightPin 86
cli -s .nightMode.whiteLightPin 87
cli -s .nightMode.switchBy exposure
cli -s .audio.speakerPin 162
cli -s .audio.outputEnabled true
cli -s .image.mirror true
cli -s .image.flip true
cli -s .image.rotate 0
cli -s .ptz.enabled true
cli -s .ptz.actuator gpiostep
fw_setenv ptz_control gpiostep
fw_setenv ptz_caps 'pan tilt'

exit 0
