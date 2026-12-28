#!/bin/sh

fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/gk7102ca_lite_eyeplus-aj-gk7102c-nor.tgz'
fw_setenv sensor ov9732
fw_setenv wlandev rda5995-generic
fw_setenv netmode wifi

# The shipped Majestic configuration disables automatic day/night switching.
cli -s .nightMode.lightMonitor true
cli -s .nightMode.backlightPin 17
cli -s .nightMode.irCutPin1 13
cli -s .nightMode.irCutPin2 15
cli -s .nightMode.adcReadout true
cli -s .nightMode.adcChannel 0
cli -s .nightMode.adcInvert false
cli -s .nightMode.maxThreshold 700
cli -s .nightMode.minThreshold 450
cli -s .nightMode.autoNightDelay 6
cli -s .nightMode.autoDayDelay 20
cli -s .audio.speakerPin 11
