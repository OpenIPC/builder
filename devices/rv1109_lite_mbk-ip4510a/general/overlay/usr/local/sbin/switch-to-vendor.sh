#!/bin/sh
set -e
mkdir -p /dev/block/by-name
ln -sf /dev/mmcblk0p3 /dev/block/by-name/misc
exec env LD_LIBRARY_PATH=/usr/local/ue /usr/local/ue/updateEngine --misc=other --reboot
