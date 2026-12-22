#!/bin/sh
# Power-cycle the USB Wi-Fi radio (GPIO 7, active high), as the stock kernel
# does for this board: low, 1.5 s, high. S30customizer runs this every boot,
# before S35modules loads the USB host driver.
gpio clear 7 >/dev/null
usleep 1500000
gpio set 7 >/dev/null
