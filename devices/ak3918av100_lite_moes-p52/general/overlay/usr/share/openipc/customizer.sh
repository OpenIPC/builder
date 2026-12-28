#!/bin/sh
#
# Perform basic settings on this camera.
#
# Moes P52 (Tuya): AK3918AV100N, SmartSens SC3336 on 2-lane MIPI, 8 MB NOR,
# AltoBeam ATBM6012B on USB, pan/tilt steppers on GPIO, IR-cut filter, IR and
# white LEDs, microphone and speaker, microSD.
#
# Updates come from this device's own build, not from the family image: the
# uImage carries the board's devicetree, and a family image would bring the
# EVB's back, which leaves the camera without its own pin assignment.
#
# Set custom upgrade url
#
# The plain -nor.tgz name must stay: CI renames the compound-device artifact
# to exactly <device>-nor.tgz, and sysupgrade's nor_split_url() rewrites this
# to the -nor-split.tgz (split-firmware) variant with a fallback to this URL.
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/ak3918av100_lite_moes-p52-nor.tgz'
#
#
# Set sensor
#
# The sensor is the SmartSens SC3336. Naming it here makes load_anyka load
# sensor_sc3336 by name and S31hostname name the camera ak3918av100-sc3336;
# without it a clean (erased) env falls back to the build default
# openipc-ak3918av100 and load_anyka tries every sensor module.
fw_setenv sensor sc3336
# The SC3336 ISP tuning, /etc/sensor/isp_sc3336_mipi_2lane_av100.conf, is the
# stock firmware's /etc/isp_sc3336_mipi_2lane_av100.conf; there is no video
# without it. sha256:
# f901ddfb829c643c742a3b96f383cb8f15738371a5c7f43d6e1597538652908c
# (a different tuning from the juan 5523-W6-Q's eb6352be..., which is why the
# stock P52 file ships with this profile).
#
#
# Set wlan device and credentials if need
#
# The radio is a USB ATBM6012B; the board's atbm603x-ak3918av100-moes-p52 arm
# of /etc/wireless/usb loads the driver and waits for wlan0.
fw_setenv wlandev atbm603x-ak3918av100-moes-p52
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
#
# Set custom majestic settings
#
# Night mode pins from the board. The IR-cut filter is a two-coil solenoid on
# GPIO 65/66, driven from the one config the stock app reads, the APP copy
# /usr/bin/ps_ir.conf: ircut_a=66, ircut_b=65, and for day it holds 66 high
# and 65 low (the ps_ir_*.conf copies in /etc serve other board variants and
# are never opened). Majestic pulses irCutPin1 for night and irCutPin2 for
# day, so the day pin 66 goes to irCutPin2 and the night pin 65 to irCutPin1
# -- the reverse of the stock file's ircut_a/ircut_b order, the appix-sc03w
# precedent. TODO(hardware): confirm by the lens reflection, as on oQo --
# with majestic's night position the day reflection on the lens must
# disappear; swap the two pins if the filter moves the wrong way.
# The IR LED is on GPIO 2 and the white lamp on GPIO 55 (the stock DTB's
# irled and w_led, both active high).
cli -s .nightMode.irCutPin1 65
cli -s .nightMode.irCutPin2 66
cli -s .nightMode.backlightPin 2
cli -s .nightMode.whiteLightPin 55
# Automatic day/night from the sensor's own exposure state. The stock
# firmware switches day/night from the frame's brightness too (its
# day_mode_check/day_to_night_lum code): the photosensitive_port=saradc1
# entries in the ps_ir configs are vestigial -- the string appears in no
# binary, and the stock build never loads the SARADC driver. So no light
# sensor pin here either (majestic's lightSensorPin is GPIO-only): the
# camera decides from its exposure. autoDayGain is the schema default;
# autoNightGain has no default and no night rule is drawn without it -- 8 is
# a placeholder, not a measured value: TODO(hardware) tune, and keep
# colorToGray at its default.
cli -s .nightMode.lightMonitor true
cli -s .nightMode.autoDayGain 2
cli -s .nightMode.autoNightGain 8
# The WebUI's pan/tilt pad reads mirror, flip and rotate, and refuses every
# move while one of them is missing. How the sensor sits in this head is not
# known yet: TODO(hardware) turn these to true/90 if the picture stands on
# its head.
cli -s .image.mirror false
cli -s .image.flip false
cli -s .image.rotate 0
#
#
# Set audio
#
# The microphone and speaker run through the SoC codec (ak_pcm), as in the
# stock firmware's G711 setup; RTSP carries Opus at 48 kHz here. The speaker
# amplifier's enable is GPIO 69, active high: the stock DTB declares
# speak-gpios = <... 69 1> / speak-gpios-en = <1>, but ak_pcm's probe calls
# of_get_named_gpio_flags(..., NULL) -- the DTB flag cell is ignored -- and
# stock apps_main drives the enable with gpio_set(69, 1) to turn the
# amplifier on and gpio_set(69, 0) to turn it off (sysfs value = physical
# level, so enable = HIGH). majestic's speakerPinInvert defaults to false =
# non-inverted = active high, so it is only set here to be explicit.
# TODO(hardware): confirm by ear -- a tone to /play_audio, the way the oQo
# speaker was checked.
cli -s .audio.enabled true
cli -s .audio.srate 48000
cli -s .audio.codec opus
cli -s .audio.outputEnabled true
cli -s .audio.speakerPin 69
cli -s .audio.speakerPinInvert false
#
#
# Set pan/tilt
#
# The head is wired for majestic-af's gpiostep actuator (/ptz, ONVIF, WebUI;
# the head's travel and speed are described by /etc/init.d/S31ptzhead), but
# the axis mapping, the coil order, the directions and the travel have never
# been seen on a P52 -- manual control before that is settled can drive a
# possibly wrong motor into an unknown stop. So the controls stay disabled
# until hardware verification: ptz.enabled false here and no ptz_control /
# ptz_caps in the env, so the WebUI and ONVIF advertise no pan/tilt pad;
# calibration stays off too (headCalibrate false in S31ptzhead). To enable
# after verification: settle the axes, the coil order and the directions
# with gpiostep-ctl, count both travels into headPanTravel/headTiltTravel
# in S31ptzhead, then set ptz.enabled true and ptz_control gpiostep /
# ptz_caps 'pan tilt' here (as the juan 5523-W6-Q and appix SC03-W do).
cli -s .ptz.enabled false
cli -s .ptz.actuator gpiostep
#fw_setenv ptz_control gpiostep
#fw_setenv ptz_caps 'pan tilt'

exit 0
