#!/bin/sh
#
# Perform basic settings on a known IP camera
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/xm535d1_lite_xm-x6e-weq-nor.tgz'
#
# Set wlan device and credentials if need
#
fw_setenv wlandev atbm603x-xm535d1-x6e-weq
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
fw_setenv sdio_slot 0
fw_setenv sdio_pdn 90
#
# Set custom majestic settings
#
# IR-cut, checked on a real board (OpenIPC/firmware#3376): 91 closes the filter
# (day), 92 opens it (night)
cli -s .nightMode.irCutPin1 92
cli -s .nightMode.irCutPin2 91
cli -s .nightMode.backlightPin 8
cli -s .nightMode.whiteLightPin 9
cli -s .nightMode.switchBy exposure
cli -s .audio.speakerPin 94
cli -s .audio.outputEnabled true
cli -s .image.mirror true
cli -s .image.flip true
cli -s .image.rotate 0
cli -s .ptz.enabled true
cli -s .ptz.actuator gpiostep
fw_setenv ptz_control gpiostep
fw_setenv ptz_caps 'pan tilt'

exit 0
