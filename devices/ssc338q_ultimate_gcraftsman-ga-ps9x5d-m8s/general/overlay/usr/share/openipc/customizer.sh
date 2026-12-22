#!/bin/sh
#
# G.Craftsman GA-PS9X5D-M8S (Anjoy/Anjvision MC800S2): SSC338Q, IMX415,
# 5x motorised lens on a pan/tilt head. Hardware map from OpenIPC/builder#285.
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/ssc338q_ultimate_gcraftsman-ga-ps9x5d-m8s-nor.tgz'
#
# Day/night: IR-cut on GPIO23/24, IR lamp on PWM1 (GPIO60), white lamp on
# PWM0 (GPIO59)
cli -s .nightMode.irCutPin1 23
cli -s .nightMode.irCutPin2 24
cli -s .nightMode.irLightPwmChannel pwm1@gpio60
cli -s .nightMode.whiteLightPwmChannel pwm0@gpio59
#
# Pan/tilt/zoom/focus: one Pelco-D board on the FUART (/dev/ttyS2), address 1,
# at 57600 baud -- the stock comm_server's rate for AF lenses, not the 2400 its
# exported XML claims. Majestic takes actuator, port and baud from these.
fw_setenv ptz_control pelco-d
fw_setenv ptz_caps 'pan tilt zoom focus'
fw_setenv ptz_port /dev/ttyS2
fw_setenv ptz_speed 57600
cli -s .ptz.panInvert true
cli -s .ptz.tiltInvert true
cli -s .ptz.lensZoomMax 5

exit 0
