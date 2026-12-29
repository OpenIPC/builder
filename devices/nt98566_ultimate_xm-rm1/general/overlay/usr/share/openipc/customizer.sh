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
# Pan/tilt: two unipolar steppers straight from GPIO. Stock loadpublic:
# XmMotor gpio_pin=0x76,0x75,0x74,0x73,0x22,0x23,0x7A,0x70 x_stepmax=8388
# y_stepmax=1438, packed as XM's group << 4 | pin with group 7 the DSI pads and
# group 2 the S pads. Tested on the board with gpio-motors' half-step sequence:
# 230 229 228 227 is the tilt motor (that order steps down) and 66 67 234 224
# the pan motor (that order steps left). gpio-motors takes pan first and the
# web pad sends right and up as positive, so each four is listed reversed.
#
fw_setenv ptz_control gpio
fw_setenv ptz_gpio '224 234 67 66 227 228 229 230'
fw_setenv ptz_caps 'pan tilt'
#
# Set majestic settings
#
# Night mode, confirmed on this board with the Day / Night pin map: the IR-cut
# filter is a single pad (DSI 1, LOW at night), the IR lamp DSI 8 and the white
# lamp DSI 9 (both lit HIGH). No photocell is fitted: A_GPIO0, stock's
# IRStatusGpio [6, 0], is an empty pad, and stock switches on exposure instead.
# DSI 7 (231) is not a light sensor but the Wi-Fi module's power switch (stock
# LIBXMDVR.json WlanParams PowerGpio [7, 7], on when low; see muxes.sh), and
# majestic holding it as an input left the ATBM6062 unpowered.
#
cli -s .nightMode.irCutPin1 225
cli -s .nightMode.irCutSingleInvert true
cli -s .nightMode.backlightPin 232
cli -s .nightMode.whiteLightPin 233
#
# With no photocell, day and night are judged by exposure, as stock does (its
# saved settings hold Flags/SoftPhotosensitiveFlag and DayNightColor 0x5).
# Tuned on the board: back to day once the gain falls to 11, and 5 s in each
# direction before switching, so the IR lamp lighting the scene does not
# bounce it straight back.
#
cli -s .nightMode.lightMonitor true
cli -s .nightMode.autoDayGain 11
cli -s .nightMode.autoNightDelay 5
cli -s .nightMode.autoDayDelay 5

exit 0
