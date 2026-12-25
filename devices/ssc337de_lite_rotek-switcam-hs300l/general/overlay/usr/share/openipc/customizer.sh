#!/bin/sh
# GPIO from stock fw etc/ipcdb.yml (hw-type 912)

# Set custom upgrade url
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/ssc337de_lite_rotek-switcam-hs300l-nor.tgz'

# Sensor / video
cli -s .video0.codec h264
cli -s .video0.fps 25

cli -s .nightMode.irCutPin1 79
cli -s .nightMode.irCutPin2 78
cli -s .nightMode.colorToGray true

cli -s .nightMode.backlightPin 52
cli -s .nightMode.backlightInvert false

# stock DTB has amp-gpio = <15 1> (active-low)
# On this board amp SD is physically on GPIO14 (active-low), confirmed by hardware test.
# NOTE: GPIO14 conflicts with sensor_pwdn mapping from stock notes; sensor works with pwdn=-1.
cli -s .audio.enabled true
cli -s .audio.srate 16000
cli -s .audio.inputChannel 0
cli -s .audio.outputEnabled true
cli -s .audio.outputVolume 80
cli -s .audio.speakerPin 14
cli -s .audio.speakerPinInvert true

fw_setenv wlandev rtl8188fu-ssc337de-broadband

# Red power LED (GPIO1, active-high): off after boot
gpio clear 1 2>/dev/null

exit 0
