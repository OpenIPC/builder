#!/bin/sh
#
# Perform basic settings on a known IP camera
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/ssc359g_lite_anjoy-mc-d80-nor.tgz'
#
#
# Set custom majestic settings
#
# Both sensors are mounted upside down. Without these two the picture is
# upside down, and isp.layout "panorama" joins the sensors at their outer
# edges instead of where their views meet.
#
cli -s .image.mirror true
cli -s .image.flip true
#
fw_setenv board anjoy-mc-d80
#
(sleep 3 ; reboot -f) &
#

exit 0
