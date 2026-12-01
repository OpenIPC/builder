#!/bin/sh
#
# XM G2-WR-V: pads for the 240x320 SPI TFT, run by S30customizer at every
# boot, before S71spilcd brings the panel up from /etc/lcd_cfg.json.
#
# From the vendor's XmDemux table for this die (function select in bits
# 3:0 of each IO-config register):
#   0x112c0074 GPIO6_4 pad -> 7 SPI0_SCLK
#   0x112c006c GPIO6_6 pad -> 7 SPI0_SDO
#   0x112c0068 GPIO6_7 pad -> 7 SPI0_CSN    (lcd_cfg "cs": 67)
#   0x112c0070 GPIO6_5     -> 0 GPIO, D/C   ("rs": 65)
#   0x120c0018 GPIO1_6     -> 2 GPIO, reset ("rst": 16)
#   0x120c0010 GPIO1_4     -> 2 GPIO, TE    ("te": 14)
#   0x120c0020 GPIO2_0 pad -> 4 PWM3, backlight ("pwmNo": -3)
#
# The panel table: /etc/lcd_cfg.json links to the NV3030B one the unit
# this was taken from carries. Units ship their own in the stock
# firmware's /mnt/mtd/Log/lcd_cfg.json; if the screen stays white, replace
# the link with that file (rm it first, then copy).

mux() {
	v=$(devmem "$1" 32)
	devmem "$1" 32 $(( (v & ~0xf) | $2 ))
}

mux 0x112c0074 7
mux 0x112c006c 7
mux 0x112c0068 7
mux 0x112c0070 0
mux 0x120c0018 2
mux 0x120c0010 2
mux 0x120c0020 4
