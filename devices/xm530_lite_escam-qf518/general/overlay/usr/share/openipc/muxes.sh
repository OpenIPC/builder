#!/bin/sh
#
# S30customizer runs this script on every boot, before majestic starts.
#
pad=0x10020124
devmem $pad 32 $(printf 0x%x $(( $(devmem $pad) & ~0xE )))
