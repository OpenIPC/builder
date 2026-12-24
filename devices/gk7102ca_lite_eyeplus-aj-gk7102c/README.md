# EYEPLUS AJ-GK7102C

This profile targets the EYEPLUS_DEV camera with board marking
`AJ-GK7102C-SP1405-2L-DBYTJ-V0.1`, 8 MiB SPI NOR, and an OV9732 sensor.
The on-board RDA5995 radio is USB device `1e04:8888`. The profile uses OpenIPC's
`rda5995-openipc` driver with built-in radio firmware and pulses active-low
Wi-Fi power on GPIO 12 before starting the network.

Build with `./builder.sh gk7102ca_lite_eyeplus-aj-gk7102c`. On this Wi-Fi-only
camera, enter the network credentials through the serial console during
initial setup, then restart networking.

```sh
fw_setenv wlanssid 'YOUR_SSID'
fw_setenv wlanpass 'YOUR_PASSWORD'
/etc/init.d/S40network restart
ip -4 addr show dev wlan0
```

The rebuilt split NOR image was tested on this board. It boots, reconnects
over Wi-Fi, and streams 1280×720 H.264. Pan and tilt, microphone capture,
speaker playback, and native photocell switching were verified on hardware.
[OpenIPC firmware issue #3255](https://github.com/OpenIPC/firmware/issues/3255)

## Pan and tilt

The profile includes `gpiostep.ko` and `majestic-af.so`. The driver uses GPIOs
`21,22,23,24` for pan and `4,5,27,28` for tilt, with `hold_ms=0` as tested on
this board. Startup enables Majestic pan and tilt the first time the profile
boots with no PTZ controller configured.

The head has no position feedback. Pan and tilt work with relative moves.
Homing and travel limits are left unset until the travel is measured in
`gpiostep` steps.

## Ambient light sensor

Majestic reads the photocell on `/dev/adc` channel 0. Higher readings mean
darker. The profile defaults to a night threshold of 700 with a six-second
delay and a day threshold of 450 with a twenty-second delay. Check
`night_adc_raw` in `/metrics/night` for the live reading. The profile sets the
IR LEDs to GPIO 17 and the IR-cut filter to GPIOs 13 and 15. These settings are
applied once, on first boot, so later changes are kept.

## Audio

The profile defaults Majestic's speaker amplifier enable to GPIO 11. The
GK7102C microphone supports sample rates up to 32 kHz.
