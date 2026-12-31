#!/bin/sh
# Vstarcam C8665-Q (T41LQ): one-time defaults, run once by S30customizer.

fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/t41_ultimate_vstarcam-c8665-q-nor.tgz'

# Wi-Fi profile from /etc/wireless/usb, unless the user picked another one.
[ -z "$(fw_printenv -n wlandev 2>/dev/null)" ] && fw_setenv wlandev aic8800-generic

# Memory split: 40 MiB for Linux, 24 MiB rmem for the ISP/encoder at the
# end of RAM. With AIC8800 Wi-Fi up, 32 MiB left Linux about 5 MiB and the
# camera crawled; 24 MiB rmem is plenty for 1920x1080 (21 MiB was enough),
# not for 2560x1440. OpenIPC U-Boot keeps osmem and rmem as two separate
# variables: raising osmem alone left rmem at 0x2000000, inside Linux's
# memory, and the kernel died on corrupted slabs right after boot. Only
# from U-Boot's own defaults; takes effect on the next boot.
if [ "$(fw_printenv -n totalmem 2>/dev/null)" = 64M ] &&
	{ [ -z "$(fw_printenv -n osmem 2>/dev/null)" ] || [ "$(fw_printenv -n osmem)" = 32M ]; } &&
	[ "$(fw_printenv -n rmem 2>/dev/null)" = 32M@0x2000000 ]; then
	fw_setenv osmem 40M
	fw_setenv rmem 24M@0x2800000
fi
cli -s .video0.size 1920x1080

# Wi-Fi gets its own MAC: the stock ethaddr with the locally-administered
# bit set, or eth0 and wlan0 share one and DHCP hands both the same address.
mac=$(fw_printenv -n ethaddr 2>/dev/null)
if [ -n "$mac" ] && [ -z "$(fw_printenv -n wlanmac 2>/dev/null)" ]; then
	first=$(( 0x$(echo "$mac" | cut -d: -f1) | 2 ))
	rest=$(echo "$mac" | cut -d: -f2-)
	fw_setenv wlanmac "$(printf '%02X' "$first"):$rest"
fi

# Pan/tilt for the WebUI: gpio-motors on the stock motogpio.ko coil pins
# (pan PC2..PC5, tilt PC13..PC16), each axis listed in reverse: in the stock
# order the WebUI's arrows moved the head the wrong way on both axes.
[ -z "$(fw_printenv -n ptz_control 2>/dev/null)" ] && fw_setenv ptz_control gpio
[ -z "$(fw_printenv -n ptz_gpio 2>/dev/null)" ] && fw_setenv ptz_gpio '69 68 67 66 80 79 78 77'
[ -z "$(fw_printenv -n ptz_caps 2>/dev/null)" ] && fw_setenv ptz_caps 'pan tilt'

# Sensor wiring for sinfo/libimp: I2C0, reset PA18, no power-down.
cli -s .isp.sensorI2cBus 0
cli -s .isp.sensorResetPin 18
cli -s .isp.sensorPowerDownPin -1

# No image.mirror/flip: the stock app's Flip = 3 undid the stock sensor
# module's shvflip=1, so the sensor already gives an upright picture here.

# Day/night: IR-cut H-bridge on PB18 (pin 1) / PB17 (pin 2) -- the other way
# round put the filter in at night -- IR LEDs on PC18, photoresistor PC7.
# Key names as majestic reads them (lightSensorPin, not irSensorPin).
cli -s .nightMode.irCut auto
cli -s .nightMode.irCutPin1 50
cli -s .nightMode.irCutPin2 49
cli -s .nightMode.backlight auto
cli -s .nightMode.backlightPin 82
cli -s .nightMode.lightSensorPin 71

# White floodlight on PC17 (GPIO 81, high = on), checked on the board.
# GPIO 57 (PB25) is the red/blue LED at the bottom; majestic has no use for it.
cli -s .nightMode.whiteLightPin 81

# Speaker amplifier enable (PB31, active high).
cli -s .audio.enabled true
cli -s .audio.speakerPin 63
