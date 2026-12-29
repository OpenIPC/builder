#!/bin/sh
#
# Perform basic settings on a known IP camera
#
# JRS_P08GM1SXN_MB0825 pan/tilt camera: GM8135S, SmartSens SC1045, 8 MB NOR,
# MT7601U USB Wi-Fi, pan/tilt steppers on GPIO, Ethernet, IR LEDs, microphone
# and speaker, reset button.
#
# The vendor U-Boot stays, and its environment (64 KB at 0x50000) has to be
# saved once before the first boot from flash: until then there is nothing for
# fw_setenv to write to. See NOTES.md of this profile in OpenIPC/builder.
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/gm8135_lite_jrs-p08gm1sxn-nor.tgz'
#
#
# Set wlan device and credentials if need
#
fw_setenv wlandev mt7601sta-generic
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
#
fw_setenv sensor sc1045
#
#
# Set custom majestic settings
#
cli -s .nightMode.irCutPin1 60
# The light sensor is on the SoC's ADC and reads two levels only: 0 in bright
# light, about 180 otherwise, so an ordinary room counts as night. Automatic
# switching is off; the levels are here for whoever turns it on.
cli -s .nightMode.lightMonitor false
cli -s .nightMode.adcReadout true
cli -s .nightMode.minThreshold 100
cli -s .nightMode.maxThreshold 150
# majestic takes the JPEG size from this key: without it /image.jpg and /mjpeg
# fail on this SoC with "bs_width 0 over 64" (OpenIPC/majestic#189).
cli -s .video0.size 1280x720
# The sensor is mounted so that the picture comes out mirrored.
cli -s .image.mirror true
# The microphone is very quiet at the default volume, 50. On one camera a quiet
# room recorded an RMS of about 25 at 50 and 143 at 86. Audio needs the majestic
# from OpenIPC/majestic#498.
cli -s .audio.volume 86
#
#
# Set motors
#
fw_setenv ptz_control gpio
fw_setenv ptz_gpio '28 29 30 31 52 53 54 57'
fw_setenv ptz_caps 'pan tilt'
# Right for the picture as set above: the WebUI turns the arrows with it.
fw_setenv ptz_invert tilt
# The WebUI's five steps at 10 ms barely turn this head: eight times as far,
# at 1 ms.
fw_setenv ptz_step 8
fw_setenv ptz_step_delay 1

exit 0
