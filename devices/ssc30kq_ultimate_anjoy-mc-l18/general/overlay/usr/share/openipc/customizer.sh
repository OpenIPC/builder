#!/bin/sh
#
# Perform basic settings on a known IP camera
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/ssc30kq_ultimate_anjoy-mc-l18-nor.tgz'
#
#
# Set custom majestic settings
#
# The night tuning file is set by muxes.sh, on every boot.
#
# No nightMode pins: the MC-L18 is a starlight camera with a fixed lens, no
# IR-cut filter and no lamp (its owner, OpenIPC/firmware#3210).
#
fw_setenv board anjoy-mc-l18
#
(sleep 3 ; reboot -f) &
#

exit 0
