#!/bin/sh
#
# Perform basic settings on a known IP camera
#
# Dahua IPC-HFW4431R-Z (also sold as IPC-HFW5431R-Z): hi3516dv100, OmniVision
# OV4689, motorized 2.8-12 mm lens on an MS41909, 16 MB NOR. The Ethernet PHY
# answers at MDIO address 3, not 1 as in the device tree; the kernel takes the
# address from its command line, which U-Boot ends with ${extras}. The first boot
# has no network: this script sets the variable and reboots.
#
# S30customizer runs this once, on the first boot without /etc/custom.ok.
# That is also the first boot of a camera that comes from the generic image with
# its settings kept, so a majestic setting is written only where there is none.
#
#
# Set custom upgrade url
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/hi3516dv100_lite_dahua-hfw4431r-z-nor.tgz'
#
# Ethernet PHY address
#
fw_setenv extras of_mdio.higmacphy=3
#
#
# Set custom majestic settings
#
seed() {
	[ -n "$(cli -g "$1" 2>/dev/null)" ] || cli -s "$1" "$2"
}
#
# Two ini files match the sensor; a camera with no settings yet starts with the
# full-resolution one. A camera that has settings keeps the mode it runs in.
#
[ -s /etc/majestic.yaml ] || cli -s .isp.sensorConfig /etc/sensors/ov4689_i2c_4M.ini
#
# IR-cut coils on GPIO0_4 (night) and GPIO0_3 (day), IR LEDs on GPIO10_5, dimmed
# by PWM channel 4 on the same pad.
#
seed .nightMode.enabled true
seed .nightMode.irCutPin1 4
seed .nightMode.irCutPin2 3
seed .nightMode.backlightPin 85
seed .nightMode.irLightPwmChannel pwm4
#
# The lens is driven by lensctl (OpenIPC/motors ms41909-lens). Do not set ptz.actuator to
# ms41908 here: that backend's fixed pins are this board's IR LEDs (GPIO10_5) and
# IR-cut coils (GPIO0_3, GPIO0_4).
#
#
# Reboot so the environment takes effect.
#
(sleep 3 ; reboot -f) &

exit 0
