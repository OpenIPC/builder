#!/bin/sh
#
# Perform basic settings on this camera.
#
# Updates come from this device's own build, not from the family image: the
# uImage carries the board's devicetree, and a family image would bring the
# EVB's back (microSD card detect on GPIO 9 instead of 4, no Wi-Fi power rail),
# which leaves the camera without its card and without Wi-Fi.
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/ak3918av100_lite_oqo-icf001-nor.tgz'
#
#
# Set sensor
#
# The sensor is the MIS5001, which reports MIS4001's chip id: the driver and
# the tuning in the image carry the mis4001 names. Naming it here makes
# load_anyka load open_sensor_mis4001 by name and S31hostname name the camera
# ak3918av100-mis4001; without it a clean (erased) env falls back to the
# build default openipc-ak3918av100 and load_anyka tries every sensor module.
fw_setenv sensor mis4001
#
#
# Set wlan device and credentials if need
#
# The radio is a USB RTL8733BU whose 3.3 V rail is GPIO 98 (the line the EVB
# drives as mmc2's SDIO card power; this board has no SDIO device). The
# board's rtl8733bu-oqo-icf001 arm of /etc/wireless/usb (OpenIPC/firmware)
# raises the rail, loads the driver and waits for wlan0; the generic
# rtl8733bu-generic arm would load the driver and leave the rail down.
fw_setenv wlandev rtl8733bu-oqo-icf001
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
#
# Set custom majestic settings
#
# Night mode pins from the board: the IR-cut filter is a two-pin motor on
# GPIO 58/66, the IR LED is on GPIO 65 (confirmed by eye; GPIO 10/68 do not
# light it).
cli -s .nightMode.irCutPin1 58
cli -s .nightMode.irCutPin2 66
cli -s .nightMode.backlightPin 65
# Automatic day/night from the sensor's own gain: night at 4x, day again at
# 2x. Majestic refuses the day return while the camera's own IR lamp is what
# lights the scene ("day refused: with the lamp down the gain is 15972 — the
# lamp was the daylight"), so the pair does not hunt with the backlight on.
# Verified on the camera 2026-12-25 in the dark: night in ~18 s of arming,
# day return refused with the lamp-fed gain, no flapping.
cli -s .nightMode.lightMonitor true
cli -s .nightMode.monitorDelay 5
cli -s .nightMode.autoNightGain 4
cli -s .nightMode.autoDayGain 2
# These four are repeated in S31oqo-nightmode: the customizer runs once
# (guarded by /etc/custom.ok), an upgrade keeps that marker with the rest of
# the overlay, so values first added here never reach a camera that ran its
# first boot on the manual-only image -- the init script applies them there,
# filling in only the keys the camera does not have yet.
# OSD text uses the font shipped by the majestic-fonts package.
cli -s .osd.enabled true
#
#
# Set audio
#
# The microphone is wired to the SoC codec (ak_pcm): on this camera RTSP
# carries a live Opus 48 kHz track. The speaker amplifier on the SPK connector
# is enabled by GPIO 37, active low (confirmed on the camera by playing a tone
# through /play_audio).
cli -s .audio.enabled true
cli -s .audio.srate 48000
cli -s .audio.codec opus
cli -s .audio.outputEnabled true
cli -s .audio.speakerPin 37
cli -s .audio.speakerPinInvert true
