#!/bin/sh
#
# Perform basic settings on a known IP camera
#
# XM board IPC-RM1-BLK562-M335-MINI-ETH V1.02 (NT98566 + SC501AI, 16 MB NOR,
# AltoBeam ATBM6062 Wi-Fi 6 on USB), pan/tilt dome sold as Loosafe. Stock
# firmware General_IPC_NT98566_N8-WQ_S38 (product IPG-N8-WQ-BL).
#
# GPIO numbers are the kernel's (gpio-nvt-na51089, base 0): C_GPIO 0x00,
# P 0x20, S 0x40, L 0x60, D 0x80, H 0xA0, A 0xC0, DSI 0xE0, plus the pin.
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/nt98566_ultimate_xm-rm1-nor.tgz'
#
#
# Set wlan device and credentials if need
#
fw_setenv wlandev atbm606x-generic-usb
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
# Pan/tilt: two unipolar steppers straight from GPIO, pan coils first, then
# tilt. Stock loadpublic: XmMotor gpio_pin=0x76,0x75,0x74,0x73,0x22,0x23,0x7A,0x70
# x_stepmax=8388 y_stepmax=1438, packed as XM's group << 4 | pin with group 7
# the DSI pads and group 2 the S pads.
#
fw_setenv ptz_control gpio
fw_setenv ptz_gpio '230 229 228 227 66 67 234 224'
fw_setenv ptz_caps 'pan tilt'
#
# Set majestic settings
#
# Night mode, confirmed on this board with the Day / Night pin map: the IR-cut
# filter is a single pad (DSI 1, LOW at night), the IR lamp DSI 8 and the white
# lamp DSI 9 (both lit HIGH), the photocell DSI 7 (HIGH when dark). The XM
# IVG-N8S table in the wiki has the photocell and white lamp the other way
# round.
#
cli -s .nightMode.irCutPin1 225
cli -s .nightMode.irCutSingleInvert true
cli -s .nightMode.backlightPin 232
cli -s .nightMode.whiteLightPin 233
cli -s .nightMode.lightMonitor true
cli -s .nightMode.lightSensorPin 231

exit 0
