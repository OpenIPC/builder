#!/bin/sh
#
# Perform basic settings on a known IP camera
#
# MBK IP-4510A: RV1109, IMX335, 8 GB eMMC (rootfs on system_a), IR-cut
# filter, IR illuminator on a DL3020 driver fed from PWM3. The kernel-side
# cam_ircut0 and flash_ir nodes are disabled in the OpenIPC linux tree
# (their drivers claim the same GPIOs and PWM as majestic, and the vendor
# ircut driver cannot even be unbound at runtime without panicking), so
# night mode belongs to majestic entirely.
#
#
# Set custom majestic settings
#
# The sensor is mounted rotated 180 degrees on this board; mirror + flip
# gives the normal image orientation.
cli -s .image.mirror true
cli -s .image.flip true
#
# IR-cut filter coil: GPIO 105 (3 B1, the DTS ircut-open pin) is the night
# position, GPIO 104 (3 B0, ircut-close) is day. If day and night come out
# reversed on the picture, swap the two.
cli -s .nightMode.irCutPin1 105
cli -s .nightMode.irCutPin2 104
cli -s .nightMode.irCut auto
# The IR lamp runs on PWM3 (pwm@ff430030, the channel the DTS flash-ir
# node used). Dimmed at the default 400 Hz it puts moving bars across the
# picture: an exposure spans few periods and catches the lamp mid-flash in
# some rows and not others. At 5 kHz an exposure spans many periods and
# the rows come out even.
cli -s .nightMode.irLightPwmChannel pwm3
cli -s .nightMode.backlightPwmFreq 5000
# The IR lamp on PWM3 and the IR-cut are driven by majestic (OpenIPC/majestic#427).
# Needs a build from the 2026-12-10 nightly or later: older rv1126 test
# builds had no PWM backend, and builds before 2026-12-10 crashed at night
# with the lamp lit (encoder output buffer smaller than a night keyframe, #427).
# There is no light sensor on the board (vendor software has none either;
# saradc channels 1..5 are unused), and the ISP reports no exposure state
# (checked on test 3, HEAD+411038f1: "automatic day/night disabled -- wire a
# light sensor pin instead"), so day/night is manual (/night/on|off) or
# scheduled until a build can read the ISP exposure.
# The white fill-light is not covered: the vendor fill-light API on this
# board reports ledModeList = [1] (IR only), so there is no supported white
# channel to drive.
#
# Board identity for userspace. The vendor U-Boot environment is not
# reachable on this eMMC board, so /etc/fw_env.config points fw_setenv at
# a file-backed environment in the writable rootfs (never flash). The
# sensor comes from the DTS; these variables only name the board in the
# hostname (S31hostname) and the shell profile.
fw_setenv soc rv1109
fw_setenv sensor imx335

exit 0
