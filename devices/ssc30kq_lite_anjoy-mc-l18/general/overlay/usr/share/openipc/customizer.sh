#!/bin/sh
#
# Perform basic settings on a known IP camera
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/ssc30kq_lite_anjoy-mc-l18-nor.tgz'
#
#
# Set custom majestic settings
#
# The night tuning file is set by muxes.sh, on every boot.
#
# IR-cut and IR lamp pins are not known yet: the vendor app holds them, not
# its config. Find them with ipctool's gpio scan and set nightMode here.
#cli -s .nightMode.irCutPin1 XX
#cli -s .nightMode.irCutPin2 XX
#cli -s .nightMode.backlightPin XX
#
fw_setenv board anjoy-mc-l18
#
(sleep 3 ; reboot -f) &
#

exit 0
