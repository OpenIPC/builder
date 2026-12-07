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
# IR-cut filter coil: GPIO 105 (3 B1, the DTS ircut-open pin) is the night
# position, GPIO 104 (3 B0, ircut-close) is day. If day and night come out
# reversed on the picture, swap the two.
cli -s .nightMode.irCutPin1 105
cli -s .nightMode.irCutPin2 104
cli -s .nightMode.irCut auto
# The IR lamp runs on PWM3 (pwm@ff430030). Dimmed at the default 400 Hz it
# puts moving bars across the picture: an exposure spans few periods and
# catches the lamp mid-flash in some rows and not others. At 5 kHz an
# exposure spans many periods and the rows come out even.
cli -s .nightMode.irLightPwmChannel pwm3
cli -s .nightMode.backlightPwmFreq 5000
# The white fill-light is not covered: the vendor fill-light API on this
# board reports ledModeList = [1] (IR only), so there is no supported white
# channel to drive.

exit 0
