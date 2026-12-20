#!/bin/sh
#
# Perform basic settings on a known IP camera
#
fw_setenv ptz_control kmotor
fw_setenv motor_params 'gpio_pin=3,70,75,77,74,76,69,71,-1,-1,-1,-1'
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/xm530_lite_escam-fq518-nor.tgz'
#
# Set wlan device, its PDN gpio and credentials if need
#
fw_setenv wlandev atbm603x-xm530
fw_setenv wifipdn 96
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
# The XM550 has 128 MB, but the stock environment boots with the XM530's
# mem=35M: 93 MB of media zone, of which the pipeline uses about 31. With the
# streams below (5 MP main, 640x360 sub) the owner measured, over several days
# (OpenIPC/firmware#2853), 31.3 MB of a 56 MB zone and 49 MB of Linux's 68 in
# use; 64 MB for Linux was too tight there. set_allocator rewrites mem= in
# bootargs and osmem together; the reboot below applies it.
#
set_allocator xm 72
#
# The sensor's full 5 MP, and the sub-stream the split above was measured with.
# The issue's first report called 5 MP impossible on this board; that was at
# mem=35M, with 32 MB for Linux. At 72/56 the owner ran these for days.
#
cli -s .video0.size 2592x1944
cli -s .video0.fps 15
cli -s .video0.rcMode avbr
cli -s .video1.enabled true
cli -s .video1.size 640x360
cli -s .video1.fps 12
cli -s .ptz.enabled true
cli -s .ptz.actuator kmotor
#
# The microphone, as the owner tested it in OpenIPC/firmware#2853: Opus at
# 8000 Hz, volume 85
#
cli -s .audio.enabled true
cli -s .audio.codec opus
cli -s .audio.srate 8000
cli -s .audio.volume 85
#
# The speaker: the amplifier's enable is GPIO 73, active high, which
# muxes.sh frees at every boot (OpenIPC/firmware#2853)
#
cli -s .audio.speakerPin 73
cli -s .audio.outputEnabled true
#
# Night mode, confirmed on this camera in OpenIPC/firmware#2853. The board
# has no light sensor (the stock Isp.json sets InfraredIO 255), so it
# switches on exposure: night at isp_exposureismax, day under 6x gain, well
# below the 15.5x it sits at with the IR LEDs on.
#
cli -s .nightMode.irCutPin1 1
cli -s .nightMode.irCutPin2 2
cli -s .nightMode.whiteLightPin 39
cli -s .nightMode.switchBy exposure
cli -s .nightMode.autoDayGain 6
#
(sleep 3 ; reboot -f) &

exit 0
