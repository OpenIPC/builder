#!/bin/sh
#
# Perform basic settings on a known IP camera
#
# LookCam V3089-V2 (16 MB SPI NOR upgrade, e.g. W25Q128JVSQ): AK3918EV200
# (80-pin, 64 MB RAM), SOI JX-H63P 720p DVP sensor (fixed lens, no IR-cut
# filter), RTL8188FU USB Wi-Fi (0bda:f179, Wi-Fi-only, no Ethernet jack),
# IR LEDs on GPIO 23, built-in mic, Li-ion battery divider on SAR-ADC AIN0.
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/ak3918ev200_ultimate_lookcam-v3089-v2-nor.tgz'
#
#
# Set wlan device: RTL8188FU on USB; no Ethernet jack on this board
#
fw_setenv wlandev rtl8188fu-generic
fw_setenv netmode wifi
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
#
# Set custom majestic settings
#
# No motorized IR-cut filter; IR LEDs are wired to GPIO 23 and switched
# automatically by ISP exposure via lightMonitor.
cli -s .nightMode.irCut off
cli -s .nightMode.lightMonitor true
cli -s .nightMode.backlightPin 23
# Li-ion battery divider on SAR-ADC AIN0 (measured on V3089-V2 hardware).
cli -s .battery.adcChannel 0
cli -s .battery.emptyMv 1250
cli -s .battery.fullMv 1670
cli -s .battery.chargingMv 1750
# Built-in microphone and secondary sub-stream.
cli -s .audio.enabled true
cli -s .audio.srate 48000
cli -s .audio.codec opus
cli -s .video1.enabled true

exit 0
