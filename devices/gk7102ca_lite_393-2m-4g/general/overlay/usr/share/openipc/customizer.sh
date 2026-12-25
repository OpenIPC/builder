#!/bin/sh
#
# Perform basic settings on a known IP camera
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/gk7102ca_lite_393-2m-4g-nor.tgz'
#
#
# Bind the sensor by name: load_goke -i reads the "sensor" env and links
# /etc/sensors/jxf37_hw.bin as the ISP table for sensor.ko (firmware #3137).
#
fw_setenv sensor jxf37
#
#
# Set custom majestic settings. The cli utility ships with the now-enabled
# majestic package; the PTZ keys come from majestic-af.
#
cli -s .nightMode.irCutPin1 14
cli -s .nightMode.irCutPin2 17
cli -s .nightMode.backlightPin 23
cli -s .nightMode.whiteLightPin 24
cli -s .nightMode.whiteLight manual
# The white LED on pin 24 is active-low on this board: without the inversion
# the WebUI and /night/white switch it backwards (verified on hardware).
cli -s .nightMode.whiteLightInvert true
cli -s .audio.speakerPin 12
cli -s .video0.codec h264
#
#
# Pan/tilt head on a 74HC595 shift register (gpiostep sr_gpios=5,28,27 in
# /etc/modules). The env vars are read by the now-enabled majestic;
# majestic-af's gpiostep actuator drives the head, gpiostep-ctl (installed
# alongside gpiostep.ko) is there for the calibration run.
#
fw_setenv ptz_control gpiostep
fw_setenv ptz_caps 'pan tilt'
cli -s .ptz.enabled true
cli -s .ptz.actuator gpiostep
#
#
# Set wlan device and credentials if need
#
fw_setenv wlandev rtl8188fu-generic
#
# Ethernet gets its address from DHCP, wi-fi stays available in parallel.
# With netmode=wifi, S40network skips the carrier watcher and pins eth0 to
# the 192.168.2.10 fallback; any other value (dual) hands eth0 to DHCP.
#
fw_setenv netmode dual
#fw_setenv wlanssid Router
#fw_setenv wlanpass 12345678
#
exit 0
