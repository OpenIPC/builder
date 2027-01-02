#!/bin/sh
#
# Pad settings of the Zintronic IKPW430CMV2, taken from the stock firmware.
# Runs on every boot from S30customizer and again from S71pinmux, because the
# vendor modules reset some of the pads.

devmem 0x11130050 32 0x1005   # Wi-Fi enable (GPIO 61)
devmem 0x11130054 32 0x1005   # relay output (GPIO 60, not used)
devmem 0x17940088 32 0x1000   # reset button (GPIO 59)

# Pan/tilt motors (GPIO 49, 51, 48, 50 and 9, 63, 62, 6)
for r in 0x11130048 0x1113004C 0x11130038; do devmem $r 32 0x1000; done
devmem 0x11130030 32 0x1002
for r in 0x17940014 0x17940010 0x17940008 0x1794000C; do devmem $r 32 0x1001; done

# IR-cut filter (GPIO 1 and 8)
devmem 0x10260004 32 0x1000
devmem 0x1113003C 32 0x1000

# IR lamp (GPIO 10), white light (GPIO 11), speaker amplifier (GPIO 12)
devmem 0x11130040 32 0x1000
devmem 0x11130044 32 0x1002
devmem 0x11130004 32 0x1000

# SD card (SDIO0): clock, then command and data lines
devmem 0x10260034 32 0x1261
for r in 0x1026002c 0x10260030 0x10260038 0x1026003c 0x10260040; do devmem $r 32 0x11C1; done

exit 0
