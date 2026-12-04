#!/bin/sh
#
# Perform basic settings on a known IP camera
#
# Tuya F1602-D2 indoor pan/tilt camera (board sticker "F1602-D2", stock OEM
# firmware for platform "HC1702"): FH8852V200, MIS4001 4 MP MIPI sensor, 8 MB NOR,
# RTL8733BU USB Wi-Fi, two 4-wire pan/tilt steppers on SoC GPIOs, IR-cut, IR LEDs,
# white light, photocell on SADC channel 0, microphone + speaker, reset button.
# Device page: https://github.com/OpenIPC/wiki/blob/master/en/device-tuya-f1602-d2-fh8852v200.md
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/fh8852v200_lite_tuya-f1602-d2-nor.tgz'
#
#
# Set sensor, wlan device and credentials if need
#
fw_setenv sensor mis4001
# The RTL8733BU only enumerates with the dwc2 VBUS fix (OpenIPC/firmware#3026).
fw_setenv wlandev rtl8733bu-fh8852v200
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
#
# Set custom majestic settings
#
# The camera stands upright, so the picture is neither flipped nor mirrored.
# Hung upside down it needs both true (this SoC can't rotate), and pan_left and
# tilt_up in /etc/gpiostep.conf the other way round.
cli -s .image.flip false
cli -s .image.mirror false
# Pins from the stock firmware (dgiot), checked on the camera.
cli -s .nightMode.irCutPin1 9
cli -s .nightMode.irCutPin2 10
cli -s .nightMode.backlightPin 44
cli -s .nightMode.whiteLightPin 43
# Day/night from the photocell on SADC channel 0 (pad 59, its default function),
# in millivolts: ~1800 in room light, ~18 covered. Thresholds are the stock
# firmware's (product.cof), tested on the camera (OpenIPC/majestic#411).
cli -s .nightMode.lightMonitor true
cli -s .nightMode.adcReadout true
cli -s .nightMode.adcInvert true
cli -s .nightMode.adcChannel 0
cli -s .nightMode.minThreshold 320
cli -s .nightMode.maxThreshold 1400
# Microphone and speaker; GPIO4 enables the speaker amplifier (OpenIPC/majestic#410).
cli -s .audio.enabled true
cli -s .audio.outputEnabled true
cli -s .audio.speakerPin 4
# Two-way audio: ONVIF Profile T talkback track on RTSP (G.711, e.g. push-to-talk in
# OpenIPC Viewer); a 60 ms jitter buffer smooths the incoming speech over Wi-Fi.
cli -s .rtsp.backchannel true
cli -s .audio.jitterBufferMs 60
# Pan/tilt through majestic-af's gpiostep actuator (/ptz, ONVIF, WebUI), both in the
# image (OpenIPC/majestic#412, OpenIPC/firmware#3040); the module line with this
# board's pins is in /etc/modules, the head's travel and directions in
# /etc/gpiostep.conf.
cli -s .ptz.enabled true
cli -s .ptz.actuator gpiostep
fw_setenv ptz_control gpiostep
fw_setenv ptz_caps 'pan tilt'
#
#
# SD card: the slot wires only DATA0, so it works in 1-bit mode only
# (OpenIPC/linux#350, OpenIPC/linux#352). Add fh_mci.buswidth=1 to the bootargs
# once for every later boot, and switch the controller now so the card works on
# this first boot too.
#
# Empty bootargs are left alone: writing them would replace U-Boot's defaults.
args=$(fw_printenv -n bootargs)
if [ -n "$args" ]; then
	case " $args " in
		*" fh_mci.buswidth=1 "*) ;;
		*" fh_mci.buswidth="*)
			fw_setenv bootargs "$(printf '%s\n' "$args" | sed 's/fh_mci\.buswidth=[^ ]*/fh_mci.buswidth=1/')" ;;
		*) fw_setenv bootargs "$args fh_mci.buswidth=1" ;;
	esac
fi
if [ -w /sys/module/fh_mci/parameters/buswidth ]; then
	echo 1 > /sys/module/fh_mci/parameters/buswidth
	echo fh_mci.0 > /sys/bus/platform/drivers/fh_mci/unbind
	echo fh_mci.0 > /sys/bus/platform/drivers/fh_mci/bind
fi

exit 0
