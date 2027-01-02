#!/bin/sh
#
# First-boot settings for the Zintronic IKPW430CMV2 (runs once; the pinmux
# and the drivers are set up on every boot by muxes.sh and S71pinmux).
#
fw_setenv sensor sc4336p
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/hi3516cv6xx_ultimate_zintronic-ikpw430cmv2-nor.tgz'
fw_setenv wlandev rtl8733bu-ikpw430cmv2

# Device tree overlay (OpenIPC/linux): the SD card is on SDIO0. It takes effect
# with the reboot at the end of this script.
fw_setenv dtoverlay zintronic-ikpw430cmv2

# Night mode: IR-cut filter (two GPIOs), IR lamp and white light.
cli -s .nightMode.irCutPin1 8
cli -s .nightMode.irCutPin2 1
cli -s .nightMode.backlightPin 10
cli -s .nightMode.whiteLightPin 11
cli -s .nightMode.lightMonitor true

# Pan/tilt head through majestic-af's gpiostep actuator (/ptz, ONVIF, WebUI).
# The head itself is described in /etc/init.d/S31ptzhead; the gpiostep
# module and its pins are set up in /etc/init.d/S71pinmux.
cli -s .ptz.enabled true
cli -s .ptz.actuator gpiostep
fw_setenv ptz_control gpiostep
fw_setenv ptz_caps 'pan tilt'

# Speaker amplifier enable (GPIO 12) and microphone input.
cli -s .audio.enabled true
cli -s .audio.outputEnabled true
cli -s .audio.speakerPin 12
cli -s .audio.input differential

(sleep 3 ; reboot -f) &

exit 0