#!/bin/sh
#
# Perform basic settings on a known IP camera
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/xm535d1_lite_xm-x6e-weq-nor.tgz'
#
# Set wlan device and credentials if need
#
fw_setenv wlandev atbm603x-xm535d1-x6e-weq
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
fw_setenv sdio_slot 0
fw_setenv sdio_pdn 90
#
# Set custom majestic settings
#
# IR-cut, checked on a real board (OpenIPC/firmware#3376): 91 closes the filter
# (day), 92 opens it (night)
cli -s .nightMode.irCutPin1 92
cli -s .nightMode.irCutPin2 91
cli -s .nightMode.backlightPin 8
cli -s .nightMode.whiteLightPin 9
cli -s .nightMode.switchBy picture
cli -s .nightMode.lightMonitor true
# The white lamp beside the IR one: on "auto" it lights only a colour night, and
# the web page has no button for it
cli -s .nightMode.whiteLight manual
cli -s .audio.speakerPin 94
cli -s .audio.outputEnabled true
# Off is upright: the turn of the lens modules is in the layout below
cli -s .image.mirror false
cli -s .image.flip false
cli -s .image.rotate 0
cli -s .ptz.enabled true
cli -s .ptz.actuator gpiostep
# The pan motor's forward direction turns the head right. Checked with all four
# arrows of the web page, the camera upright (OpenIPC/firmware#3376)
cli -s .ptz.headPanLeft false
# The head, measured on one camera (OpenIPC/firmware#3376): 377 pan and 145 tilt
# steps from stop to stop, less about 7 steps of gear slack. Steps per frame are
# the second lens's. The degrees and the field of view are worked out from the
# steps, taking 512 to a turn. The head finds its stops once per boot, then
# centres.
cli -s .ptz.headPanTravel 370
cli -s .ptz.headTiltTravel 138
cli -s .ptz.headPanFrame 92
cli -s .ptz.headTiltFrame 52
cli -s .ptz.headPanDegrees 260
cli -s .ptz.headTiltDegrees 97
cli -s .ptz.lensFovH 64.7
cli -s .ptz.lensFovV 36.6
cli -s .ptz.headCalibrate true
fw_setenv ptz_control gpiostep
fw_setenv ptz_caps 'pan tilt'
#
# Each lens at 1920x1080, without the combined picture and the 640x360 streams
# the automatic layout adds. Those fit only at mem=22M, without snapshots, and
# Linux ran out of memory there with Wi-Fi and the web page in use
# (OpenIPC/firmware#3376). The sensors are probed: SC2331 and SC2336 are both
# seen on this board. Both lenses are turned on the one assembled camera checked,
# with SC2331 sensors. The stock firmware turned only the first lens in an emulator
# and the reason isn't known, so check this on other boards (SC2336).
#
cli -s .lenses.combined false
cli -s .isp.layout "chip xm535d1;fps 12;sensor auto bus=0 addr=0x30 x0=1 width=1920 height=1080 flip=0x66;sensor auto bus=0 addr=0x32 x0=1 width=1920 height=1080 phy=1 vi_idx=1 flip=0x66;stream 1920x1080 sensors=0;stream 1920x1080 sensors=1"
#
# The memory split for it, of 64 MB: at 29M the video zone had 168 KB left on
# the camera. A vendor U-Boot has mem= written out in bootargs, OpenIPC's takes
# it from osmem.
#
args=$(fw_printenv -n bootargs | sed 's/mem=[0-9]*M/mem=28M/')
[ -n "$args" ] && fw_setenv bootargs "$args"
fw_setenv osmem 28M
#
# mem= applies at boot
#
grep -q 'mem=28M' /proc/cmdline || (sleep 3 ; reboot -f) &

exit 0
