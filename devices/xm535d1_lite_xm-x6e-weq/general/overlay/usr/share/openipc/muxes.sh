#!/bin/sh
#
# XM X6E-WEQ board pinmux preset.
# S30customizer runs this script on every boot, before /etc/modules is loaded.
#
# The pan/tilt motors are on GPIO 80-87. The camera's own U-Boot leaves most of
# those pads at MUX3 (0x78), and the xm530 kernel's GPIO driver refuses a muxed
# pad: "gpiostep: gpiostep-pan gpio 80 request failed (-16)", and no pan or tilt
# (OpenIPC/firmware#3376). OpenIPC's U-Boot leaves them as GPIOs. Clearing bits
# 1-3 (MUX1..MUX3) makes them GPIOs and keeps the other bits.
#
# devmem, not a device tree overlay: the xm530 kernel has no
# CONFIG_OF_DTOVERLAY.
#
for pad in 0x10020140 0x10020144 0x10020148 0x1002014c \
	0x10020150 0x10020154 0x10020158 0x1002015c; do
	devmem $pad 32 $(printf 0x%x $(( $(devmem $pad) & ~0xE )))
done
