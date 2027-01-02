#!/bin/sh
#
# Perform basic settings on a known IP camera
#
# Yoosee SC-B3 (also sold as IT BLUE SC-B3) indoor pan/tilt camera: FH8626V200,
# which is the FH8852V201's die and takes its image, SC2336 1080p MIPI sensor,
# RTL8188FU USB Wi-Fi and Ethernet, two pan/tilt steppers on SoC GPIOs, IR-cut,
# IR LEDs, photocell on SADC channel 0, microphone and speaker.
# OpenIPC/firmware#3149.
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/fh8852v201_lite_yoosee-sc-b3-nor.tgz'
#
#
# Set wlan device and credentials if need
#
fw_setenv wlandev rtl8188fu-fh8852v201
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
#
# Set custom majestic settings
#
# load_fullhan sets this only while there is no majestic.yaml, which the lines
# below create. Majestic's own default is more than the scaler takes.
cli -s .video0.size 1920x1080
# IR-cut filter on one pin: high is day, low is night. The IR LEDs have no pin:
# the board switches them itself, from the light.
cli -s .nightMode.irCutPin1 4
cli -s .nightMode.irCutSingleInvert true
# Day/night from the photocell: about 65 in the dark, 1200 with the room lit.
cli -s .nightMode.lightMonitor true
cli -s .nightMode.adcReadout true
cli -s .nightMode.adcInvert true
cli -s .nightMode.adcChannel 0
cli -s .nightMode.minThreshold 300
cli -s .nightMode.maxThreshold 700
# Microphone and speaker, tested at 16 kHz. GPIO 43 high turns the speaker
# amplifier on.
cli -s .audio.enabled true
cli -s .audio.srate 16000
cli -s .audio.codec aac
cli -s .audio.outputEnabled true
cli -s .audio.speakerPin 43
cli -s .audio.speakerPinInvert false
# Pan/tilt for the web interface and ONVIF. The pins are in /etc/modules, the
# travel, directions and speeds in /etc/init.d/S31ptzhead.
cli -s .ptz.enabled true
cli -s .ptz.actuator gpiostep
fw_setenv ptz_control gpiostep
fw_setenv ptz_caps 'pan tilt'

exit 0
