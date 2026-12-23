#!/bin/sh
#
# Mercury MIPC251-4 V2.0: SSC325 (infinity6, ssc009a), SC2231 MIPI -- ipctool
# reads the die as SC2235E -- 8 MiB SPI NOR, 5-wire shared-coil pan/tilt
# steppers (phases 53/52/47/46, axis select GPIO 80, inverted: 1=pan, 0=tilt).
# IR lamp on GPIO 14 (high lights it, low turns it off; PWM channel 0 alone
# does not light it), white fill lamp on GPIO 15, IR-cut on GPIO 78
# (set = night, clear = day; the relay is audible). Speaker amplifier on
# GPIO 61.
#
# Known and tested: video (sensor_sc2231_mipi.ko + /etc/sensors/sc2235e.bin),
# pan/tilt, night mode, audio in and out, the reset button (button=66 in
# gpio.conf). Not mapped on this board yet: the status LEDs -- see NOTES.md
# before adding anything for them. The board has no Wi-Fi: Ethernet only.
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/ssc325_lite_mercury-mipc251-4-nor.tgz'
#
#
# Set sensor
#
fw_setenv sensor sc2235e
#
#
# Audio: the microphone is the SoC's own ADC, the speaker amplifier hangs on
# GPIO 61 (a GPIO sweep found it; the mic needs no pin)
#
cli -s .audio.enabled true
cli -s .audio.codec opus
cli -s .audio.srate 48000
cli -s .audio.volume 50
cli -s .audio.outputEnabled true
cli -s .audio.outputVolume 80
cli -s .audio.speakerPin 61
#
#
# Set night mode pins and let the picture drive day/night
#
cli -s .nightMode.irCut auto
cli -s .nightMode.irCutPin1 78
# The IR lamp is majestic's "camera light" (backlightPin); the white fill
# lamp is whiteLightPin. With whiteLight left at its default the white lamp
# stays off at night and only the IR one lights.
cli -s .nightMode.backlightPin 14
cli -s .nightMode.whiteLightPin 15
cli -s .nightMode.colorToGray true
cli -s .nightMode.lightMonitor true
# Day/night is decided on the sensor gain: daylight sits at about 2x
# (night_auto_gain_milli 2049), the dark far above it. Values in 1x
# multiples; autoNightGain must be 2 or more.
cli -s .nightMode.autoNightGain 8
cli -s .nightMode.autoDayGain 4
# Hold time before a day/night decision is taken, in seconds. The defaults are
# 15 s going to night and 60 s coming back to day; both are 8 s here so the
# switch takes about as long either way.
cli -s .nightMode.autoNightDelay 8
cli -s .nightMode.autoDayDelay 8
#
#
# Set 5-wire shared-coil PTZ motor pins (phases A/B/C/D + select pin)
#
fw_setenv ptz_control gpio
fw_setenv ptz_gpio '53 52 47 46 80'
fw_setenv ptz_select_invert 1
# On a 5-pin head both axes share the four phases, so a head whose tilt runs
# the other way gets it flipped by name rather than by pin order.
fw_setenv ptz_invert tilt
fw_setenv ptz_caps 'pan tilt'

exit 0
