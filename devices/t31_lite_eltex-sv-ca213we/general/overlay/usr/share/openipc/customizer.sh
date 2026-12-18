#!/bin/sh

# Preserve a board-specific update URL supplied at installation.
if [ -z "$(fw_printenv -n upgrade 2>/dev/null)" ]; then
	fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/t31_lite_eltex-sv-ca213we-nor.tgz'
fi

if [ -z "$(fw_printenv -n wlandev 2>/dev/null)" ]; then
	fw_setenv wlandev rtl8188fu-generic
fi

fw_setenv board SV-CA213-WE
fw_setenv sensor mis4001
fw_setenv ptz_control gpio
fw_setenv ptz_gpio '16 51 54 17 50 61 62 63'
fw_setenv ptz_caps 'pan tilt'

cli -s .video0.size 2560x1440
cli -s .video0.fps 25
cli -s .video0.codec h265
cli -s .video0.rcMode avbr
cli -s .video0.bitrate 5120
cli -s .video1.enabled true
cli -s .video1.size 640x360
cli -s .video1.fps 15

cli -s .audio.enabled true
cli -s .audio.codec aac
cli -s .audio.srate 48000
cli -s .audio.outputEnabled true
cli -s .audio.speakerPin 14

# AUX0 reads higher in daylight. The two thresholds give hysteresis.
cli -s .nightMode.lightMonitor true
cli -s .nightMode.adcReadout true
cli -s .nightMode.adcInvert true
cli -s .nightMode.adcChannel 0
cli -s .nightMode.minThreshold 40
cli -s .nightMode.maxThreshold 150
cli -s .nightMode.irCutPin1 52
cli -s .nightMode.irCutPin2 53
cli -s .nightMode.colorToGray true
cli -s .nightMode.backlightEnabled true
cli -s .nightMode.backlightPin 49
cli -s .nightMode.backlightInvert false
