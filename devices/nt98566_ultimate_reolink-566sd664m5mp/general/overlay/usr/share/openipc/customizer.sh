#!/bin/sh
#
# Reolink IPC_566SD664M5MP (E340 5MP, E1 Zoom 5MP), on first boot
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/nt98566_ultimate_reolink-566sd664m5mp-nand.tgz'
fw_setenv sensor os05a10
fw_setenv wlandev rtl88x2cu-nt98566-reolink-566sd664m5mp

# The lens drives zoom and focus; the MS32006 head beside it pans, tilts and
# moves the IR-cut filter. Their boards are described in /etc/ms41908.conf and
# /etc/ms32006.conf. The WebUI finds the PTZ backend through ptz_control.
fw_setenv ptz_control ms41908
cli -s .system.plugins true
cli -s .ptz.enabled true
cli -s .ptz.actuator ms41908
cli -s .ptz.head ms32006

# The sensor's 2592x1944 frame, cropped to 4:3 at 2560x1920
cli -s .video0.size 2560x1920
cli -s .video0.crop 16x12x2560x1920
cli -s .video1.size 640x480

cli -s .audio.enabled true
cli -s .audio.outputEnabled true
cli -s .audio.speakerPin 234
cli -s .rtsp.backchannel true

cli -s .nightMode.lightMonitor true
cli -s .nightMode.backlightPin 134

# The board has no crystal for the SoC's battery-backed RTC. It runs at about a
# quarter of real time, so keep its driver from registering.
fw_setenv extras initcall_blacklist=nvt_rtc_init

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
