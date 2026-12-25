#!/bin/sh
#
# Perform basic settings on a known IP camera
#
#
# Escam QF002: XiongMai board HI3518E_RA50H10L_8188_S39 (HI3518EV100 + JXH22,
# RTL8188EUS on USB, 8M NOR), pan/tilt dome.
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/hi3518ev100_lite_escam-qf002-nor.tgz'
#
#
# rtl8188eu-generic is the /etc/wireless/usb profile that runs `modprobe 8188eu`,
# the module rtl8188eus-openipc builds.
#
fw_setenv wlandev rtl8188eu-generic
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
#
# Pan/tilt: two unipolar steppers driven straight from GPIO (gpio-motors).
# Pan coils first, then tilt; checked on hardware for direction. The pads
# are switched to GPIO by muxes.sh on every boot.
#
fw_setenv ptz_control gpio
fw_setenv ptz_gpio '76 79 75 78 74 73 77 72'
fw_setenv ptz_caps 'pan tilt'
#
#
# Ethernet: the PHY answers at MDIO address 1 on the up port and 2 on the down
# port over RMII, not where hieth and U-Boot look by default, and neither gets a
# link until told. phyaddru/phyaddrd/mdio_intf are read by U-Boot's own network
# (tftp); extras goes onto the kernel command line for hieth.
#
fw_setenv phyaddru 1
fw_setenv phyaddrd 2
fw_setenv mdio_intf rmii
fw_setenv extras 'hieth.phyaddru=1 hieth.phyaddrd=2'
#
#
# Reboot so the kernel command line takes effect.
#
(sleep 3 ; sync ; reboot -f) &

exit 0
