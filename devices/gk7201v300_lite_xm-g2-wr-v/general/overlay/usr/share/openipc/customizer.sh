#!/bin/sh

# Set custom upgrade url
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/gk7201v300_lite_xm-g2-wr-v-nor.tgz'

# Set memory allocation (64M physical RAM, 32M for Linux, 32M for MMZ/ISP)
fw_setenv totalmem 64M
fw_setenv osmem 32M

# Set sensor boot variable and Majestic ISP profile. The unit this was taken
# from (ipctool report r-vhd3d693) has a JX-H63P on I2C0 at 0x80, one MIPI
# lane, 1280x720 from 27 MHz. The vendor firmware also lists SC2336P,
# MIS2009 and F37P for this board, so other batches may differ: clear the
# variable and let load_goke probe if the picture does not come up.
fw_setenv sensor jxh63p
cli -s .isp.sensorConfig /etc/sensors/jxh63p_i2c_720p.ini

# Wireless driver configuration (configured via Web UI / CLI by the user)
fw_setenv wlandev ssv6020-gk7201v300-xm-g2-wr-v

# IR-cut is not set: the vendor drives it through an MX2208A bridge
# ("Ircut": {"mode": "mx2208a"}), and which pads reach it is not known yet.

exit 0
