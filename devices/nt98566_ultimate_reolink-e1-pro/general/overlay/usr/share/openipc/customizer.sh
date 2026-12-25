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
# Set sensor: GC5603 (ipcinfo has no gc5603 entry, set it explicitly)
#
fw_setenv sensor gc5603
#
# Set custom majestic settings
#
cli -s .isp.sensorConfig /etc/sensors/gc5603.yaml
cli -s .video0.codec h265
cli -s .video0.size 2880x1616
cli -s .video0.fps 30
cli -s .video0.bitrate 4096
exit 0
