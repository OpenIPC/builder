#!/bin/sh
#
# Perform basic settings on a known IP camera
#
# Juan 5523-W6-Q pan/tilt camera: AK3918AV100X, SmartSens SC3336, 8 MB NOR,
# AIC8800D80 USB Wi-Fi, pan/tilt steppers on GPIO, Ethernet, IR and white
# lights, light sensor, microphone and speaker, reset button.
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/ak3918av100x_lite_juan-5523-w6-q-nor.tgz'
#
#
# Set wlan device and credentials if need
#
fw_setenv wlandev aic8800-generic
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
#
# microSD slot power is GPIO 37, active low. Without sdpower, U-Boot pulses
# GPIO 50 (a pan coil here) and GPIO 98 (the card detect) high on every boot.
fw_setenv sdpower 37
# load_anyka detects the sensor but does not save it, and the WebUI and
# S31hostname read only this variable.
fw_setenv sensor sc3336
# The SC3336 ISP tuning is not shipped, and there is no video without it. It
# is the stock firmware's /usr/local/0x3336.conf: copy it before flashing, and
# put it on the camera as /etc/sensor/isp_sc3336_mipi_2lane_av100.conf (again
# after a factory reset), then restart majestic.
#
#
# Set custom majestic settings
#
cli -s .audio.enabled true
cli -s .audio.outputEnabled true
# The pins the vendor app drives: IR-cut on 8/9 (8 high opens the filter for
# night), IR LEDs on 2, white LEDs on 56, light sensor on 11 (high in light).
# The white LEDs light the sensor too, so they serve only for colour night.
cli -s .nightMode.irCutPin1 8
cli -s .nightMode.irCutPin2 9
cli -s .nightMode.backlightPin 2
cli -s .nightMode.whiteLightPin 56
cli -s .nightMode.lightSensorPin 11
cli -s .nightMode.lightMonitor true
# The sensor sits rotated 180 degrees in the head. The WebUI's pan/tilt pad
# also refuses every move while one of these three keys is missing.
cli -s .image.mirror true
cli -s .image.flip true
cli -s .image.rotate 0
# Pan/tilt through majestic-af's gpiostep actuator (/ptz, ONVIF, WebUI); the
# head is described by /etc/init.d/S31ptzhead. Leave ptz_orient unset: the
# WebUI and ONVIF both swap directions for the flipped picture, and
# ptz_orient=upright would stop only the WebUI's swap.
cli -s .ptz.enabled true
cli -s .ptz.actuator gpiostep
fw_setenv ptz_control gpiostep
fw_setenv ptz_caps 'pan tilt'

exit 0
