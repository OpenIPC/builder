#!/bin/sh

. /usr/share/openipc/gpio.conf

# Power the internal RTL8188FU before USB enumeration.
gpio set "$usb"
gpio clear "$led_r"
gpio clear "$led_b"
