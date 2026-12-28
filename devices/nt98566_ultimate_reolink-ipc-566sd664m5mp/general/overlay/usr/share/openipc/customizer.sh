#!/bin/sh
#
# Reolink IPC_566SD664M5MP (E340 5MP, E1 Zoom 5MP), on first boot
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/nt98566_ultimate_reolink-ipc-566sd664m5mp-nand.tgz'
fw_setenv sensor os05a10
fw_setenv wlandev rtl88x2cu-nt98566-reolink-ipc-566sd664m5mp
# The head's I2C, its step clock and the lens's SPI are routed by the kernel's
# reolink-ipc-566sd664m5mp overlay.
fw_setenv dtoverlay reolink-ipc-566sd664m5mp

# The lens drives zoom and focus; the MS32006 head beside it pans, tilts and
# moves the IR-cut filter. The WebUI finds the PTZ backend through ptz_control.
fw_setenv ptz_control ms41908
cli -s .system.plugins true
cli -s .ptz.enabled true
cli -s .ptz.actuator ms41908
cli -s .ptz.head ms32006

# Lens: AN41908 on SPI 1, move strobe VD_FZ on GPIO 227, no done signal.
cli -s .ptz.lensSpiMode 3
cli -s .ptz.lensSpiHz 4000000
cli -s .ptz.lensHisilicon false
cli -s .ptz.lensStrobeGpio 227
cli -s .ptz.lensZoomUnits 16
cli -s .ptz.lensFocusUnits 20
cli -s .ptz.lensZoomInverted true
cli -s .ptz.lensZoomReversed true
cli -s .ptz.lensHome true
cli -s .ptz.lensStopClear 8
cli -s .ptz.lensWaitStream false
cli -s .ptz.lensZoomSteps 1044
# The far focus stop is about 1298 steps from the near stop, measured on this
# lens. Reolink's driver config gives 1550, which drives focus into the stop.
cli -s .ptz.lensFocusSteps 1290
# Reolink sells the lens as 2.8-8 mm with 3x optical zoom. Measured on the
# picture, the centre of the frame at the tele stop is 1.88 times its size at
# the wide stop, and the tele stop sits just past lensZoomSteps.
cli -s .ptz.lensZoomMax 1.88
# The zoom gear has about 25 steps of slack. A zoom-out ends 40 steps further
# wide and comes back, so the zoom rests approached from wide, the side the
# track table below was measured from.
cli -s .ptz.lensZoomOvershoot 40
# Focus for a subject 3 m away at each zoom position, measured on this lens.
cli -s .ptz.lensTrack 8:872,158:659,308:450,443:313,593:208,750:133,900:92,1044:67
# The focus gear has 16 to 18 steps of slack, measured on this lens.
cli -s .ptz.lensFocusBacklash 17
# A focus reading shows the lens where it was 2.05 frames before, measured at
# 25 fps. With it set, autofocus sweeps the lens and reads every frame.
cli -s .ptz.lensSweepLag 205

# Head: MS32006 on I2C 2, with no limit switches. It calibrates against its
# stops at start.
cli -s .ptz.headPanTravel 7360
cli -s .ptz.headTiltTravel 1240
cli -s .ptz.headCalibrate true
# Rates measured on this head: no steps lost at 1600 behind a ramp from 600 over
# 300 steps. It loses steps at 2400.
cli -s .ptz.headPanSpeed 1600
cli -s .ptz.headTiltSpeed 1600
cli -s .ptz.headPanStartSpeed 600
cli -s .ptz.headTiltStartSpeed 600
cli -s .ptz.headRampSteps 300
cli -s .ptz.headPanCalibrateSpeed 1600
cli -s .ptz.headTiltCalibrateSpeed 1600
# The seek into the stops goes only 100 steps past the travel, to spend less
# time against them.
cli -s .ptz.headCalibrateOver 100

# The sensor's 2592x1944 frame, cropped to 4:3 at 2560x1920
cli -s .video0.size 2560x1920
cli -s .video0.crop 16x12x2560x1920
cli -s .video1.enabled true
cli -s .video1.size 640x480

cli -s .audio.enabled true
cli -s .audio.srate 16000
# The microphone is wired to the codec's left input.
cli -s .audio.inputChannel left
cli -s .audio.outputEnabled true
cli -s .audio.speakerPin 234
cli -s .rtsp.backchannel true

cli -s .nightMode.lightMonitor true
cli -s .nightMode.backlightPin 134
# The exposure-based trigger does not fire on this board. A dim room stayed in
# colour at 250x gain and more, so night is taken from the gain. A lamp-lit
# room still looks right in colour at 39x.
cli -s .nightMode.autoNightGain 64
# In night mode the gain is 2x in full daylight and 35x in a dark room under
# the IR lamp. The default day threshold of 2x kept the camera in night mode
# on a bright morning.
cli -s .nightMode.autoDayGain 8

# majestic leaves motion detection off by default.
cli -s .motionDetect.enabled true

# The factory MAC: Reolink keeps it as text in the sp partition ("CSPS", then
# XML with <TmpMacAddr>). Stored as ethaddr, where the network scripts take it.
sp=$(grep '"sp"' /proc/mtd | cut -d: -f1)
if [ -n "$sp" ]; then
	mac=$(nanddump -l 2048 "/dev/$sp" 2>/dev/null | strings |
		sed -n 's/.*<TmpMacAddr>\([0-9A-Fa-f:]\{17\}\)<\/TmpMacAddr>.*/\1/p' | head -n 1 | tr 'A-F' 'a-f')
	case "$mac" in
	[0-9a-f][02468ace]:??:??:??:??:??)
		[ "$mac" = 00:00:00:00:00:00 ] || fw_setenv ethaddr "$mac"
		;;
	esac
fi

# U-Boot passes dtoverlay to the kernel at boot, so the head and the lens only
# respond from the next boot on.
(sleep 3 ; reboot -f) &
