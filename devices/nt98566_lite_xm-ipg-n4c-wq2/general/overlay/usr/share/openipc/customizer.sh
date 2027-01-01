#!/bin/sh

fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/nt98566_lite_xm-ipg-n4c-wq2-nor.tgz'
fw_setenv board xm-ipg-n4c-wq2
# Two SC2336: the automatic detection finds nothing on this board
fw_setenv sensor sc2336
fw_setenv wlandev atbm603x-generic-usb
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678

cli -s .image.mirror true
cli -s .image.flip true
cli -s .nightMode.irCutPin1 225
cli -s .nightMode.irCutSingleInvert true
cli -s .nightMode.backlightPin 232
cli -s .nightMode.whiteLightPin 233
cli -s .nightMode.lightMonitor true
cli -s .nightMode.colorNight true
cli -s .nightMode.whiteLight motion
cli -s .motionDetect.enabled true
cli -s .audio.speakerPin 132
cli -s .audio.outputEnabled true
cli -s .ptz.enabled true
cli -s .ptz.actuator gpiostep
cli -s .ptz.headPanLeft false
cli -s .ptz.headTiltUp false
cli -s .ptz.headPanTravel 1020
cli -s .ptz.headTiltTravel 150
cli -s .ptz.headCalibrate true
fw_setenv ptz_control gpiostep
fw_setenv ptz_caps 'pan tilt'

exit 0
