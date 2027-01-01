#!/bin/sh
#
# devmem: this kernel has no CONFIG_OF_DTOVERLAY
#
devmem 0x200f0020 32 0x0   # GPIO2_2: IR-cut
devmem 0x200f00bc 32 0x0   # GPIO5_2: IR-cut
devmem 0x200f0128 32 0x0   # GPIO0_2: light sensor
#
# GPIO0_6: sensor reset, output high
#
devmem 0x200f0138 32 0x0
devmem 0x20140400 32 $(( $(devmem 0x20140400) | 0x40 ))
devmem 0x20140100 32 0x40
