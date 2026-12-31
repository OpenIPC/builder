#!/bin/sh
#
# Perform basic settings on a known IP camera
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/xm530v200_lite_xm-x6c-weq-sv6355-nor.tgz'
#
# Set wlan device and credentials if need
#
fw_setenv wlandev ssv6x5x-xm530v200-x6c-weq
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
fw_setenv sdio_slot 0
fw_setenv sdio_pdn 86
#
# Set custom majestic settings
#
# majestic pulses irCutPin1 for night: the stock firmware pulses 76 then, 78 for day
cli -s .nightMode.irCutPin1 76
cli -s .nightMode.irCutPin2 78
cli -s .nightMode.backlightPin 10
cli -s .nightMode.whiteLightPin 11
cli -s .nightMode.switchBy exposure
cli -s .audio.speakerPin 75
cli -s .audio.outputEnabled true
# Both lenses are upright without mirror and flip (OpenIPC/openxiongmai#177)
cli -s .image.mirror false
cli -s .image.flip false
cli -s .image.rotate 0
cli -s .ptz.enabled true
cli -s .ptz.actuator gpiostep
fw_setenv ptz_control gpiostep
fw_setenv ptz_caps 'pan tilt'

exit 0
