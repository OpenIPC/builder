#!/bin/sh

# Initialize PTZ on fresh installs and upgrades that keep the old settings.
if [ -z "$(fw_printenv -n ptz_control 2>/dev/null)" ]; then
    cli -s .ptz.actuator gpiostep &&
        cli -s .ptz.enabled true &&
        fw_setenv ptz_caps 'pan tilt' &&
        fw_setenv ptz_control gpiostep
fi

set_majestic_default() {
    case "$(cli -g "$1" 2>/dev/null)" in
        ''|null) cli -s "$1" "$2" ;;
    esac
}

set_majestic_default .nightMode.backlightPin 17
set_majestic_default .nightMode.irCutPin1 13
set_majestic_default .nightMode.irCutPin2 15
set_majestic_default .nightMode.lightMonitor true
set_majestic_default .nightMode.adcReadout true
set_majestic_default .nightMode.adcChannel 0
set_majestic_default .nightMode.adcInvert false
set_majestic_default .nightMode.maxThreshold 700
set_majestic_default .nightMode.minThreshold 450
set_majestic_default .nightMode.autoNightDelay 6
set_majestic_default .nightMode.autoDayDelay 20
set_majestic_default .audio.speakerPin 11

# The factory custom_init.sh resets the active-low RDA5995 power switch.
# S30customizer runs this on every boot before S40network loads rdawfmac.
gpio set 12 || exit 1
sleep 2
gpio clear 12
