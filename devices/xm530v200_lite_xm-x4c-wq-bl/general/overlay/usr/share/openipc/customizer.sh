#!/bin/sh
#
# Perform basic settings on a known IP camera
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/xm530v200_lite_xm-x4c-wq-bl-nor.tgz'
#
# Set wlan device and credentials if need
#
fw_setenv wlandev ssv6x5x-xm530v200-x4c-wq-bl
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
fw_setenv sdio_slot 1
fw_setenv sdio_pdn 160
#
# Set custom majestic settings
#
# The MMZ is what mem= leaves of the 64 MB. majestic needs 34 MB of it for
# 1920x1080 (mem=30M); the stock split, mem=34M, leaves 30 MB and only
# 1280x720 gets an encoder ("no encoder for 1920x1080").
total=$(fw_printenv -n totalmem 2>/dev/null | tr -dc 0-9)
total=${total:-64}	# not every bootloader env has totalmem; the board has 64 MB
os=$(tr ' ' '\n' < /proc/cmdline | sed -n 's/^mem=\([0-9]*\)M$/\1/p')
if [ -n "$total" ] && [ -n "$os" ] && [ $((total - os)) -ge 34 ]; then
	cli -s .video0.size 1920x1080
else
	cli -s .video0.size 1280x720
fi
cli -s .video1.size 320x180
# majestic pulses irCutPin1 for night: pad 166 takes the filter out, 165 puts it back
cli -s .nightMode.irCutPin1 166
cli -s .nightMode.irCutPin2 165
cli -s .nightMode.backlightPin 86
cli -s .nightMode.whiteLightPin 87
cli -s .nightMode.switchBy exposure
cli -s .audio.enabled true
cli -s .audio.srate 8000
cli -s .audio.speakerPin 162
cli -s .audio.outputEnabled true
cli -s .image.mirror true
cli -s .image.flip true
cli -s .image.rotate 0
cli -s .ptz.enabled true
cli -s .ptz.actuator gpiostep
fw_setenv ptz_control gpiostep
fw_setenv ptz_caps 'pan tilt'

exit 0
