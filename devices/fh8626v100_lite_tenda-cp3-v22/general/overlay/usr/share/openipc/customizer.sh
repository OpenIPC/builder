#!/bin/sh
#
# Perform basic settings on a known IP camera
#
# Tenda CP3 V2.2: FH8626V100, GC2083 1080p sensor, 8 MB NOR, RTL8188FU USB
# Wi-Fi (0bda:f179), no Ethernet, pan/tilt on SoC GPIOs, IR-cut, IR LEDs, white
# light, microphone, speaker, reset button. The pins are Rogash1's, measured on
# the camera (OpenIPC/linux#248, OpenIPC/linux#366).
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/fh8626v100_lite_tenda-cp3-v22-nor.tgz'
#
#
# The kernel's device tree overlay for this board. It takes a reboot, below: until
# then the Ethernet driver holds a pin of the pan motor.
#
fw_setenv dtoverlay tenda-cp3-v22
#
#
# Set sensor, wlan device and credentials if need
#
fw_setenv sensor gc2083
fw_setenv wlandev rtl8188fu-fh8626v100-tenda
fw_setenv netmode wifi
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
#
# Set custom majestic settings
#
cli -s .video0.size 1920x1080
cli -s .nightMode.irCutPin1 5
cli -s .nightMode.irCutPin2 4
cli -s .nightMode.backlightPin 26
cli -s .nightMode.whiteLightPin 28
cli -s .audio.enabled true
cli -s .ptz.enabled true
cli -s .ptz.actuator gpiostep
fw_setenv ptz_control gpiostep
fw_setenv ptz_caps 'pan tilt'

(sleep 3 ; reboot -f) &

exit 0
