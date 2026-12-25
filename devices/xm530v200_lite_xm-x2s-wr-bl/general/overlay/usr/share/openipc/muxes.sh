#!/bin/sh
# The U-Boot muxes pads 128..136 to the Ethernet MAC, which this board
# does not have; the kernel hands a muxed pad to nobody. Give the key,
# speaker amplifier, IR-cut and pan motor pads back to GPIO
# (builder#316). 128 (SD power) and 130 (Wi-Fi power) are set by their
# modules.
for pad in 129 131 132 133 135 136; do
	devmem $((0x10020000 + pad * 4)) 32 0
done
devmem 0x10020218 32 0x400
usleep 10000
devmem 0x10020218 32 0xc00
