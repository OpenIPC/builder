#!/bin/sh
#
# Perform basic settings on this camera.
#
# Updates come from this device's own build, not from the family image: the
# uImage carries the board's devicetree, and a family image would bring the
# EVB's back, which leaves the camera without its own pin assignment.
#
# Set custom upgrade url
#
# The plain -nor.tgz name is what CI renames the artifact to; sysupgrade
# rewrites it to the split-firmware variant with a fallback to this URL.
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/ak3918av100_lite_moes-p52-nor.tgz'
#
#
# Set sensor
#
# The sensor is the SmartSens SC3336: naming it here makes load_anyka load
# sensor_sc3336 by name and S31hostname name the camera ak3918av100-sc3336.
# The stock ISP tuning ships in this profile; there is no video without it.
fw_setenv sensor sc3336
#
#
# Set wlan device and credentials if need
#
# The radio is a USB ATBM6012B (007a:888b) with no power pad; the board's
# atbm603x-ak3918av100-moes-p52 arm of /etc/wireless/usb waits for wlan0.
fw_setenv wlandev atbm603x-ak3918av100-moes-p52
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
#
# Set custom majestic settings
#
# Night mode pins from the board: the IR-cut solenoid is on GPIO 65/66 --
# irCutPin1 65 pulses night, irCutPin2 66 pulses day (TODO(hardware) confirm
# by the lens reflection; swap the pins if it moves the wrong way). The IR
# LED is on GPIO 2 and the white lamp on GPIO 55, both active high.
cli -s .nightMode.irCutPin1 65
cli -s .nightMode.irCutPin2 66
cli -s .nightMode.backlightPin 2
cli -s .nightMode.whiteLightPin 55
# Automatic day/night runs from the sensor's exposure state: no light sensor
# pin, lightMonitor on, autoDayGain is the schema default and autoNightGain 8
# is a placeholder -- TODO(hardware) tune.
cli -s .nightMode.lightMonitor true
cli -s .nightMode.autoDayGain 2
cli -s .nightMode.autoNightGain 8
# The WebUI's pan/tilt pad needs mirror, flip and rotate; how the sensor sits
# in this head is unknown -- TODO(hardware) fix if the picture stands on it.
cli -s .image.mirror false
cli -s .image.flip false
cli -s .image.rotate 0
#
#
# Set audio
#
# Microphone and speaker through the SoC codec (ak_pcm); RTSP carries Opus at
# 48 kHz. The speaker amplifier's enable is GPIO 69, active high (the stock
# app drives it with gpio_set(69, 1)), so the non-inverted speakerPinInvert
# default is only set to be explicit. TODO(hardware): confirm by ear.
cli -s .audio.enabled true
cli -s .audio.srate 48000
cli -s .audio.codec opus
cli -s .audio.outputEnabled true
cli -s .audio.speakerPin 69
cli -s .audio.speakerPinInvert false
#
#
# Set pan/tilt
#
# The head is wired for the gpiostep actuator, but the axis mapping and the
# travels are unmeasured, so the controls stay disabled until hardware
# verification (no ptz_control/ptz_caps, headCalibrate false in S31ptzhead).
# To enable: settle the axes with gpiostep-ctl, count the travels into
# S31ptzhead, then set ptz.enabled true and the two lines below (juan
# 5523-W6-Q / appix SC03-W pattern).
cli -s .ptz.enabled false
cli -s .ptz.actuator gpiostep
#fw_setenv ptz_control gpiostep
#fw_setenv ptz_caps 'pan tilt'

exit 0
