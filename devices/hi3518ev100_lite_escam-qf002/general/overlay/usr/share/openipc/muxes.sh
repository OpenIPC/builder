#!/bin/sh
#
# Escam QF002 pinmux preset; S30customizer runs it on every boot.
#
# The pan/tilt stepper pads (GPIO 72-79, see ptz_gpio in customizer.sh) do not
# come up as GPIO. The stock firmware's init script selects mux function 0 on
# each of them; gpio-motors cannot drive them until it has.
#

for reg in 0x200f0120 0x200f0124 0x200f0128 0x200f012c 0x200f0130; do
	devmem $reg 32 0x0
done
