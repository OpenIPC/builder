#!/bin/sh

# Set custom upgrade url
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/gk7201v300_lite_xm-g2-wr-v-nor.tgz'

# Set memory allocation (64M physical RAM, 32M for Linux, 32M for MMZ/ISP)
fw_setenv totalmem 64M
fw_setenv osmem 32M

# Set sensor boot variable and Majestic ISP profile. The unit this was taken
# from (ipctool report r-vhd3d693) has a JX-H63P on I2C0 at 0x80, one MIPI
# lane, 1280x720 from 27 MHz. The vendor firmware also lists SC2336P,
# MIS2009 and F37P for this board, so other batches may differ: clear the
# variable and let load_goke probe if the picture does not come up.
fw_setenv sensor jxh63p
cli -s .isp.sensorConfig /etc/sensors/jxh63p_i2c_720p.ini

# Wireless driver configuration (configured via Web UI / CLI by the user)
fw_setenv wlandev ssv6020-gk7201v300-xm-g2-wr-v

# Day/night. The IR-cut sits behind the MX2208A, not on GPIOs majestic can
# drive, so no irCutPin is set: mx2208a's follower (S96mx2208a) moves the
# filter when night_enabled changes. Pins from the vendor's LIBXMVIDEO.json: the
# photoresistor on gpio50 ("IRStatusGpio", "bIRStatusReversed": 1), the IR
# LEDs on gpio13 ("IRCtrlGpio"), the white light on gpio4 (PWM1's pad,
# "UsePWMNo": 1, switched here as a plain GPIO).
cli -s .nightMode.lightMonitor true
cli -s .nightMode.lightSensorPin 50
cli -s .nightMode.lightSensorInvert true
cli -s .nightMode.backlightPin 13
cli -s .nightMode.whiteLightPin 4
cli -s .nightMode.colorToGray true

# Speaker amplifier ("AudioPowerCtrlGpio": GPIO8_4)
cli -s .audio.enabled true
cli -s .audio.speakerPin 68

# Pan/tilt: the WebUI's pad calls gpio-motors, here a link to mx2208a;
# ptz_gpio only has to be set for the WebUI to offer it (the pins are in
# /etc/mx2208a.conf).
fw_setenv ptz_control gpio
fw_setenv ptz_gpio mx2208a

exit 0
