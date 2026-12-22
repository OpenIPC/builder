#!/bin/sh

# Initialize PTZ on fresh installs and upgrades that keep the old settings.
if [ -z "$(fw_printenv -n ptz_control 2>/dev/null)" ]; then
    cli -s .ptz.actuator gpiostep &&
        cli -s .ptz.enabled true &&
        fw_setenv ptz_caps 'pan tilt' &&
        fw_setenv ptz_control gpiostep
fi

# The factory custom_init.sh resets the active-low RDA5995 power switch.
# S30customizer runs this on every boot before S40network loads rdawfmac.
gpio set 12 || exit 1
sleep 2
gpio clear 12
