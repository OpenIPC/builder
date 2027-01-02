#!/bin/sh
#
# Perform basic settings on a known IP camera
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/t21_ultimate_wansview-q5-mt7601u-nor.tgz'
#
#
# Set custom majestic settings
#
cli -s .isp.blkCnt 1
cli -s .nightMode.irCutPin1 80
cli -s .nightMode.irCutPin2 79
cli -s .nightMode.backlightPin 49
cli -s .nightMode.lightMonitor true
cli -s .nightMode.adcReadout true
cli -s .nightMode.minThreshold 800
cli -s .nightMode.maxThreshold 1200
cli -s .video0.codec h264
cli -s .audio.enabled true
cli -s .audio.volume 40
cli -s .audio.outputEnabled true
cli -s .audio.outputVolume 30
cli -s .audio.speakerPinInvert true
cli -s .audio.speakerPin 63
#
#
# Set wlan device and credentials if need
#
fw_setenv wlandev mt7601sta-generic
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
#
# Set osmem and rmem
#
fw_setenv osmem 39M
fw_setenv rmem 25M@0x2700000
#
fw_setenv ptz_control gpio
fw_setenv ptz_gpio '81 82 51 53 77 76 75 78'
fw_setenv ptz_caps 'pan tilt'
fw_setenv ptz_invert tilt
#
exit 0
