#!/bin/sh
#
# Perform basic settings on a known IP camera
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/xm530v200_lite_xm-ipg-x6-weq2-nor.tgz'
#
# Set wlan device and credentials if need
#
fw_setenv wlandev ssv6020-xm530v200-ipg-x6-weq2
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
fw_setenv sdio_slot 0
fw_setenv sdio_pdn 86
#
# Set custom majestic settings
#
# IR-cut, checked on a real board (OpenIPC/majestic#496): 78 closes the filter
# (day), 76 opens it (night), as on the X2-WQ2. The stock IrCutSwap flag
# suggests the opposite; the X6-WEQ and X6C-WEQ profiles follow it, untested.
cli -s .nightMode.irCutPin1 76
cli -s .nightMode.irCutPin2 78
cli -s .nightMode.backlightPin 9
cli -s .nightMode.whiteLightPin 8
cli -s .nightMode.switchBy exposure
cli -s .audio.speakerPin 75
cli -s .audio.outputEnabled true
cli -s .image.mirror false
cli -s .image.flip false
cli -s .image.rotate 0
cli -s .ptz.enabled true
cli -s .ptz.actuator gpiostep
fw_setenv ptz_control gpiostep
fw_setenv ptz_caps 'pan tilt'

exit 0
