#!/bin/sh
#
# Perform basic settings on a known IP camera
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/gk7102ca_lite_umea-qc01x-nor.tgz'
#
#
# Set custom majestic settings. The cli utility ships with majestic, which is
# not built for gk710x yet - uncomment when it lands for this SoC.
#
#cli -s .nightMode.irCutPin1 14
#cli -s .nightMode.irCutPin2 17
#cli -s .nightMode.backlightPin 23
#cli -s .nightMode.whiteLightPin 24
#cli -s .audio.speakerPin 12
#cli -s .video0.codec h264
#
#
# Pan/tilt head on a 74HC595 shift register (gpiostep sr_gpios=5,28,27 in
# /etc/modules). The env vars are read by majestic once it ships for gk710x;
# until then the head is driven with gpiostep-ctl, which the gpiostep package
# installs alongside gpiostep.ko.
#
fw_setenv ptz_control gpiostep
fw_setenv ptz_caps 'pan tilt'
#cli -s .ptz.enabled true
#cli -s .ptz.actuator gpiostep
#
#
# Set wlan device and credentials if need
#
#fw_setenv wlandev rda-generic
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
#
# reset gpio - 16
# wifi gpio - 4
#
exit 0
