#!/bin/sh
#
# Perform basic settings on this camera.
#
# Updates come from this device's own build, not from the family image: the
# uImage carries the board's devicetree, and a family image would bring the
# EVB's back (microSD card detect on GPIO 9 instead of 4, no Wi-Fi power rail),
# which leaves the camera without its card and without Wi-Fi.
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/ak3918av100_lite_oqo-icf001-nor.tgz'

# The radio is a USB RTL8733BU; S36wifipower raises its rail before the USB
# host probes, this loads the driver (the generic arm of /etc/wireless/usb).
fw_setenv wlandev 'rtl8733bu-generic'
