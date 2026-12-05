#!/bin/sh
#
# Reolink IPC_566SD664M5MP board setup. S30customizer runs this on every boot, before the
# network, the vendor modules and majestic.
#
# The board module (package reolink-ipc-566sd664m5mp-board) holds SP2_CLK, the
# 15 MHz reference the MS32006 pan/tilt driver steps from, and registers the
# AN41908 lens driver on SPI 1 as /dev/spidev1.0. majestic-af drives both
# chips; without the module the head does not move and the lens has no device
# node.
modprobe reolink_ipc_566sd664m5mp
