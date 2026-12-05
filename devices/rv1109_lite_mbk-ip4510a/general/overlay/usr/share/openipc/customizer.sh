#!/bin/sh
# MBK-IP4510A (RV1109 eMMC, IMX335): base OpenIPC.
# Network: /etc/init.d/S39net (DHCP on eth0).
# Slot success: /etc/init.d/S39slot (copies vendor updateEngine from the
# stock slot and runs --misc=now).
# No U-Boot environment on eMMC; no majestic/rkvenc backend yet
# (OpenIPC/majestic#427); zoom/focus is not supported by the OpenIPC kernel.
