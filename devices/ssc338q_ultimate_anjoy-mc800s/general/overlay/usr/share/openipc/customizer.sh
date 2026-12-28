#!/bin/sh
#
# Perform basic settings on a known IP camera
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/ssc338q_ultimate_anjoy-mc800s-nor.tgz'
#
#
# Set custom majestic settings
#
# The lens board is on ttyS2 and relays pan/tilt to the RS-485 head itself.
#
cli -s .ptz.enabled true
cli -s .ptz.actuator anjoy
cli -s .ptz.port /dev/ttyS2
cli -s .ptz.baud 57600
#
# The head keeps preset numbers for commands of its own; 94 reboots it.
#
cli -s .ptz.presetMax 0
#
# Not anjoy: the WebUI sends that one to motorsd, which this image lacks.
#
fw_setenv ptz_control pelco-d
#
fw_setenv board anjoy-mc800s
#
(sleep 3 ; reboot -f) &
#

exit 0
