#!/bin/sh
#
# Perform basic settings on a known IP camera
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/hi3518cv100_lite_biltema-24-0430-nor.tgz'
#
#
# Ethernet PHY is on MII, the kernel defaults to RMII
#
fw_setenv extras 'hieth.mdioifu=0'
#
#
# Memory: load_hisilicon assumes 64M in total when totalmem is missing
#
fw_setenv totalmem 128M
fw_setenv osmem 64M
#
#
# Sensor: detection rewrites the GPIO0 directions, which drops the sensor reset
#
fw_setenv sensor ov9712
#
#
# Set wlan device
#
fw_setenv wlandev mt7601sta-generic
#
#
# Day/night
#
cli -s .nightMode.irCutPin1 18
cli -s .nightMode.irCutPin2 42
cli -s .nightMode.lightMonitor true
cli -s .nightMode.lightSensorPin 2
#
#
# The default of 6 buffers loses a third of the frames
#
cli -s .isp.blkCnt 10
#
#
# Pan/tilt: i2cstep takes gpiostep's ioctl; a positive pan turns right
#
cli -s .ptz.enabled true
cli -s .ptz.actuator gpiostep
cli -s .ptz.headPanLeft false
fw_setenv ptz_control gpiostep
fw_setenv ptz_caps 'pan tilt'
#
#
# Reboot for the new kernel command line
#
(sleep 3 ; sync ; reboot -f) &

exit 0
