#!/bin/sh
#
# Perform basic settings on a known IP camera
#
# Reolink E1 (IPC_MS4NO24MPW, E321): SigmaStar IFADO SSC032B-S01A (SSC375),
# OmniVision OS04L10 sensor, AIC8800DC USB Wi-Fi, MS32006 pan/tilt + IR-cut,
# 16 MiB SPI NOR, 64 MiB DDR3.
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/ssc375_lite_reolink-e1-nor.tgz'
fw_setenv board reolink-e1
#
# The kernel's device tree overlay for this board: PWM6 on its pin and the PWM
# clock for S39ms32006. It takes the reboot below.
#
fw_setenv dtoverlay reolink-e1
#
# Set wlan device: AIC8800DC on USB (the radio's power is GPIO 71, S38wifi)
#
fw_setenv wlandev aic8800-generic
#
# Set sensor: OS04L10 (8-bit address 0x3c on I2C1, page register 0xfd)
#
fw_setenv sensor os04l10
#
# Set custom majestic settings
#
cli -s .isp.sensorConfig /etc/sensors/os04l10.bin
cli -s .isp.sensorConfigNight /etc/sensors/os04l10_night.bin
cli -s .video0.codec h264
cli -s .video0.size 2560x1440
cli -s .video0.fps 15
cli -s .video0.bitrate 4096
cli -s .video1.enabled true
cli -s .video1.size 640x360
cli -s .video1.fps 10
cli -s .video1.bitrate 256
cli -s .video1.codec h264
#
# Audio: built-in microphone and speaker.
#
cli -s .audio.enabled true
cli -s .audio.codec alaw
#
# PTZ and IR-cut: the MS32006 stepper on I2C2 drives both (majestic-af).
# Travel in steps from stop to stop, from the vendor firmware (7360 / 1240).
# S39ms32006 provides the 14.4 MHz reference clock on PWM6.
#
cli -s .ptz.enabled true
cli -s .ptz.actuator ms32006
cli -s .ptz.headPanTravel 7360
cli -s .ptz.headTiltTravel 1240
cli -s .ptz.headCalibrate true
#
# IR LEDs: PWM7 on PAD_SPI0_DO (gpio 12), 20 kHz. The vendor drives channel 7
# at 100 kHz, 100 % duty; S39ms32006 leaves the pad to majestic.
#
cli -s .nightMode.irLightPwmChannel pwm7@gpio12
cli -s .nightMode.backlightPwmFreq 20000
#
# Motion detection: on by default (majestic leaves it off), so ONVIF/HomeKit
# motion and motion-triggered recording work out of the box.
#
cli -s .motionDetect.enabled true

(sleep 3 ; reboot -f) &

exit 0
