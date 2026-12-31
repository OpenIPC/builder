#!/bin/sh
#
# Perform basic settings on a known IP camera
#
# JORTAN A03AK2H1N_JW_SC1345_V1_0, sold as a Yoosee pan/tilt camera:
# AK3918EV200, SmartSens SC1345 720p DVP sensor, 8 MB NOR, RDA5995 USB Wi-Fi
# (1e04:8888), no Ethernet jack, one-pad IR-cut filter, an IR lamp that
# switches itself by its own light sensor, microphone and speaker. The pins
# are the stock firmware's, checked on the camera (OpenIPC/majestic#468,
# OpenIPC/majestic#469).
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/ak3918ev200_lite_jortan-a03ak2h1n-nor.tgz'
#
#
# The kernel's device tree for this board: the sensor's reset on GPIO 5, and
# GPIO 0 left to the speaker amplifier. It takes the reboot below. An
# environment saved by a U-Boot from before dtoverlay does not pass the
# variable on, so there the name goes into extras, after what it holds.
#
fw_setenv dtoverlay jortan-a03ak2h1n
extras=$(fw_printenv -n extras 2>/dev/null)
case "$(fw_printenv -n bootargs 2>/dev/null) $extras" in
	*dtoverlay=*) ;;
	*) fw_setenv extras "${extras:+$extras }dtoverlay=jortan-a03ak2h1n" ;;
esac
#
#
# Set wlan device and credentials if need
#
fw_setenv wlandev rda5995-generic
fw_setenv netmode wifi
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
#
# Set custom majestic settings
#
# One pad moves the IR-cut filter: high holds it out for night, low lets its
# spring bring it back. The IR lamp needs no pin.
cli -s .nightMode.irCutPin1 42
cli -s .nightMode.lightMonitor true
# The amplifier's enable is GPIO 0, active low.
cli -s .audio.enabled true
cli -s .audio.outputEnabled true
cli -s .audio.speakerPin 0
cli -s .audio.speakerPinInvert true

(sleep 3 ; reboot -f) &

exit 0
