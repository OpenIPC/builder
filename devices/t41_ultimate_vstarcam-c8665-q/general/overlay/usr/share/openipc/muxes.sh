#!/bin/sh
# Vstarcam C8665-Q (T41LQ): board GPIO preset, run on every boot by S30customizer
# (before S35modules and S40network).

gpio_out() {
	# $1 = GPIO number, $2 = level
	[ -d /sys/class/gpio/gpio$1 ] || echo $1 > /sys/class/gpio/export 2>/dev/null
	echo out > /sys/class/gpio/gpio$1/direction 2>/dev/null
	echo $2 > /sys/class/gpio/gpio$1/value 2>/dev/null
}

# AIC8800 (USB Wi-Fi/BT) is powered by PC19, on while high: OpenIPC U-Boot
# leaves it low and the module never shows up on USB; driving it low under
# the stock loader dropped the module off the bus. PA16 does not matter.
# Give it a moment to enumerate before S40network loads the driver.
gpio_out 83 1
i=0
while [ ! -e /sys/bus/usb/devices/1-1 ] && [ $i -lt 3 ]; do
	sleep 1
	i=$((i + 1))
done

# Speaker amplifier (PB31) off until majestic needs it.
gpio_out 63 0

# Ethernet PHY reset: PB28 (GPIO 60), active low. After OpenIPC U-Boot has
# brought the PHY up, Linux reads it fine over MDIO but never gets a link
# (BMSR link 0, no partner) until it is reset; the stock loader never touched
# the PHY. Before S40network, and before the register write below.
gpio_out 60 0
usleep 20000
gpio_out 60 1
usleep 100000

# Ethernet PHY extended register, as the stock ipcam.sh writes it
# (LED/mode setup). Only when the kernel exposes the Ingenic MDIO proc node.
if [ -w /proc/jz/mdio/cmd ]; then
	echo "w reg:0-0x1e-0x2056" > /proc/jz/mdio/cmd
	echo "w reg:0-0x1f-0xC000" > /proc/jz/mdio/cmd
fi

# SD slot power: PC20, on while low. OpenIPC U-Boot leaves it high, so at
# probe msc0 sees the card-detect but the card never answers; neither
# mmc-pwrseq nor a gpio-hog brought it up on this kernel. Power the slot,
# let the card settle, then re-bind the controller so it probes the card
# again -- the same as re-plugging it by hand, which works.
gpio_out 84 0
d=/sys/bus/platform/devices/13060000.msc
if [ ! -e /sys/block/mmcblk0 ] && [ -e $d/driver ]; then
	sleep 1
	drv=$(readlink -f $d/driver)
	echo 13060000.msc > $drv/unbind
	echo 13060000.msc > $drv/bind
fi

# Reset button (PB30, GPIO 62): hold 5 s for a factory reset.
pidof resetd.sh >/dev/null || (/usr/sbin/resetd.sh >/dev/null 2>&1 &)
