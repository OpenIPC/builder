#!/bin/sh

fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/nt98566_lite_xm-ipg-n2-we2-nor.tgz'
fw_setenv board xm-ipg-n2-we2
fw_setenv wlandev atbm603x-generic-usb
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678

cli -s .nightMode.irCutPin1 225
cli -s .nightMode.backlightPin 232
cli -s .nightMode.whiteLightPin 233
cli -s .nightMode.switchBy exposure
cli -s .nightMode.colorNight true
cli -s .nightMode.whiteLight motion
cli -s .motionDetect.enabled true
cli -s .audio.speakerPin 132
cli -s .audio.outputEnabled true
cli -s .ptz.enabled true
cli -s .ptz.actuator gpiostep
fw_setenv ptz_control gpiostep
fw_setenv ptz_caps 'pan tilt'

exit 0
