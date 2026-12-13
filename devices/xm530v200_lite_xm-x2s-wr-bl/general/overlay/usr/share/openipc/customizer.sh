#!/bin/sh
#
# Perform basic settings on a known IP camera
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/xm530v200_lite_xm-x2s-wr-bl-nor.tgz'
#
# Set wlan device and credentials if need
#
fw_setenv wlandev ssv6020-xm530v200-x2s-wr-bl
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
fw_setenv sdio_slot 1
fw_setenv sdio_pdn 128
#
# Set custom majestic settings
#
cli -s .nightMode.irCutPin1 135
cli -s .nightMode.irCutPin2 129
cli -s .nightMode.backlightPin 86
cli -s .nightMode.whiteLightPin 87
cli -s .nightMode.switchBy exposure
cli -s .audio.speakerPin 132
cli -s .audio.outputEnabled true
cli -s .image.mirror false
cli -s .image.flip false
cli -s .image.rotate 0
cli -s .ptz.enabled true
cli -s .ptz.actuator gpiostep
fw_setenv ptz_control gpiostep
fw_setenv ptz_caps 'pan tilt'

exit 0
