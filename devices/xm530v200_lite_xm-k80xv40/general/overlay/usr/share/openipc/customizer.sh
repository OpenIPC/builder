#!/bin/sh
#
# Perform basic settings on a known IP camera
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/xm530v200_lite_xm-k80xv40-nor.tgz'
#
# Set wlan device and credentials if need
#
fw_setenv wlandev atbm603x-xm-v200-pad163
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
fw_setenv sdio_slot 1
fw_setenv sdio_pdn 160
#
# Set custom majestic settings
#
cli -s .nightMode.irCutPin1 166
cli -s .nightMode.irCutPin2 165
cli -s .nightMode.backlightPin 86
cli -s .nightMode.switchBy exposure
cli -s .audio.speakerPin 162
cli -s .audio.outputEnabled true
cli -s .image.mirror false
cli -s .image.flip false
cli -s .image.rotate 0

exit 0
