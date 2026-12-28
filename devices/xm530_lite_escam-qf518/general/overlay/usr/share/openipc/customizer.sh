#!/bin/sh
#
# Perform basic settings on a known IP camera
fw_setenv ptz_control kmotor
#
# Set custom upgrade url
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/xm530_lite_escam-qf518-nor.tgz'
#
# Set wlan device, its PDN gpio and credentials if need
fw_setenv wlandev atbm603x-xm530
fw_setenv wifipdn 96
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
set_allocator xm 72
#
cli -s .video0.size 2592x1944
cli -s .video0.fps 15
cli -s .video0.rcMode avbr
cli -s .ptz.enabled true
cli -s .ptz.actuator kmotor
cli -s .audio.enabled true
cli -s .audio.codec opus
cli -s .audio.srate 8000
cli -s .audio.volume 85
cli -s .audio.speakerPin 73
cli -s .audio.outputEnabled true
cli -s .nightMode.irCutPin1 1
cli -s .nightMode.irCutPin2 2
cli -s .nightMode.whiteLightPin 39
#
(sleep 3 ; reboot -f) &

exit 0
