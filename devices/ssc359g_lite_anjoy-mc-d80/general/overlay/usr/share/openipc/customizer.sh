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
# upside down, and the panorama joins the sensors at their outer edges
# instead of where their views meet.
#
cli -s .image.mirror true
cli -s .image.flip true
#
# The two sensors do not sit level, and without this everything
# in the panorama steps down where the two pictures meet. In rows of the
# panorama. Measured on one camera, so another may need a slightly different
# number: Settings, "Raise the right lens". The stacked view does not use it.
#
cli -s .lenses.raise 39
#
fw_setenv board anjoy-mc-d80
#
(sleep 3 ; reboot -f) &
#

exit 0
