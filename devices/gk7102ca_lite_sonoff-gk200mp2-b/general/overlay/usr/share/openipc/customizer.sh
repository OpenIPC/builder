#!/bin/sh
#
# Perform basic settings on a known IP camera
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/gk7102ca_lite_sonoff-gk200mp2-b-nor.tgz'
#
#
# Bind the sensor by name: load_goke -i links /etc/sensors/gc2053_hw.bin
#
fw_setenv sensor gc2053
#
#
# Every unit ships with the same ethaddr, so two of them clash on one LAN.
# Make one from this unit's own Wi-Fi address (5A:... becomes 5E:...).
#
if [ "$(fw_printenv -n ethaddr 2>/dev/null | tr a-f A-F)" = 3C:97:0E:22:E1:20 ]; then
	mac=$(fw_printenv -n wlanmac 2>/dev/null | tr a-f A-F)
	case "$mac" in
		5A:??:??:??:??:??) fw_setenv ethaddr "5E:${mac#5A:}" ;;
	esac
fi
#
#
# Video: libadi refuses 1080p above 15 fps on this SoC
#
cli -s .video0.codec h264
cli -s .video0.fps 15
#
#
# Day and night from the photocell on ADC channel 0. It reads higher with more
# light: 14-48 in the dark, 50-70 in the dark with the IR LEDs on, 1023 in a
# lit room. The ISP reports no exposure state here, so switching by picture
# turns itself off.
#
cli -s .nightMode.irCutPin1 14
cli -s .nightMode.irCutPin2 17
cli -s .nightMode.backlightPin 15
cli -s .nightMode.lightMonitor true
cli -s .nightMode.adcReadout true
cli -s .nightMode.adcChannel 0
cli -s .nightMode.adcInvert true
cli -s .nightMode.minThreshold 55
cli -s .nightMode.maxThreshold 144
#
#
# Speaker amplifier on GPIO16, on when the pin is low
#
cli -s .audio.speakerPin 16
cli -s .audio.speakerPinInvert true
#
#
# Pan and tilt: gpiostep.ko with the pins from /etc/modules
#
fw_setenv ptz_control gpiostep
fw_setenv ptz_caps 'pan tilt'
cli -s .ptz.enabled true
cli -s .ptz.actuator gpiostep
cli -s .ptz.headPanLeft false
cli -s .ptz.headTiltUp false
#
#
# Set wlan device and credentials if need
#
fw_setenv wlandev rtl8188fu-generic
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
exit 0
