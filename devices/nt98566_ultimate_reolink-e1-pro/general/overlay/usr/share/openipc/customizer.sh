#!/bin/sh
#
# Perform basic settings on a known IP camera
#
# Reolink E1 Pro (IPC_NT1NA45MP, SD5566_V3): Novatek NT98566 (NA51089),
# GalaxyCore GC5603 sensor, AIC8800D80 USB Wi-Fi (a69c:8d81), PTZ (MS32006),
# 64 MiB SPI NAND (Winbond W25N512GV), 128 MB DDR3.
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/nt98566_ultimate_reolink-e1-pro-nand.tgz'
fw_setenv board reolink-e1-pro
#
# Set wlan device: AIC8800D80 on USB
#
fw_setenv wlandev aic8800-generic
#
# Set sensor: GC5603 (set explicitly; ipcinfo does not probe it on Novatek)
#
fw_setenv sensor gc5603
#
# Set custom majestic settings
#
cli -s .isp.sensorConfig /etc/sensors/gc5603.yaml
cli -s .video0.codec h264
cli -s .video0.size 2880x1616
cli -s .video0.fps 30
cli -s .video0.bitrate 6144
#
# PTZ and IR-cut: the MS32006 stepper on I2C3 drives both (majestic-af)
#
cli -s .ptz.enabled true
cli -s .ptz.actuator ms32006
# Travel in steps from stop to stop, from the vendor firmware (7360 / 1240).
# headCalibrate homes the head into its stops at open when no saved position
# is known, as the vendor's PT self-test does on a hard restart.
cli -s .ptz.headPanTravel 7360
cli -s .ptz.headTiltTravel 1240
cli -s .ptz.headCalibrate true
cli -s .nightMode.lightMonitor true
#
# IR LEDs: PWM6 on P_GPIO6 (GPIO 38), 20 kHz. majestic drives the PWM block
# directly; the "pwm<channel>@gpio<pin>" form names the pad (dvr.xml:
# led0_pwm_ctl_pwm=6, led0_pwm_ctl_gpio=1).
#
cli -s .nightMode.irLightPwmChannel pwm6@gpio38
cli -s .nightMode.backlightPwmFreq 20000
#
# Audio: the E1 Pro has a built-in microphone (nvt_audio_module0).
# alaw (G.711 a-law, 8 kHz) — the codec every ONVIF client accepts.
#
cli -s .audio.enabled true
cli -s .audio.codec alaw
#
# Substream: 640x360 H.264 for ONVIF profile 2 and recorder thumbnails.
#
cli -s .video1.enabled true
cli -s .video1.size 640x360
cli -s .video1.bitrate 512
cli -s .video1.codec h264
#
# Orientation: the sensor reads the room upside down in the stock housing,
# mirror plus flip (a 180 degree rotation) makes the image upright.
#
cli -s .image.mirror true
cli -s .image.flip true
#
# Motion detection: on by default. majestic leaves it off, so the camera emits
# no ONVIF motion events at all -- HomeKit (HKSV), NVR motion recording and
# ONVIF clients all see a camera that never moves. It runs on the ISP's MDBC
# hardware engine (320x180 frames, ~3 MB), so the cost is small.
#
cli -s .motionDetect.enabled true
exit 0
