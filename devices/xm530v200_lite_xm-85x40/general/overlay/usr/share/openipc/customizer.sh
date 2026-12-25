#!/bin/sh
#
# Perform basic settings on a known IP camera
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/xm530v200_lite_xm-85x40-nor.tgz'
#
# Set custom majestic settings
#
cli -s .nightMode.switchBy exposure
cli -s .audio.speakerPin 162
cli -s .audio.outputEnabled true

exit 0
