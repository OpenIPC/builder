# Mercury MIPC251-4 V2.0 (SSC325 + SC2231)

Device profile notes. Only what was actually measured on this board is written
down here; everything else is listed as unknown so it is not invented later.

## Confirmed on hardware

| What | Value | How it was established |
| --- | --- | --- |
| SoC | SSC325 (infinity6, ssc009a) | `ipcinfo` |
| Flash | 8 MiB SPI NOR | the image that was flashed, `make list` |
| Sensor | SmartSens SC2231, die id 0x2232 | `ipcinfo -s` reports it as `sc2235e` |
| Sensor bus | MIPI, 2 lanes, 27 MHz MCLK | `sensor_sc2231_mipi.ko` streams |
| Pan/tilt | 5-wire shared-coil, phases 53/52/47/46, select GPIO 80 | vendor `gpio-motor.ko` `.data`, then `gpio-motors` on the board |
| Axis select | inverted (`ptz_select_invert 1`) | `20 0` moves pan, `0 20` moves tilt only with this value |
| Coil polarity | active-high (default) | motors turn with `ptz_coil_active` unset |
| Fill lamp | white lamp, GPIO 15; `nightMode.whiteLightPin 15` | GPIO sweep on the board, then `gpio set/clear 15` |
| IR LED | GPIO 14, high lights it, low turns it off; `nightMode.backlightPin 14` | vendor dn_switch log `ir_led_gpio_port 14`; `gpio set 14` lights it and `gpio clear 14` turns it off. PWM channel 0 exists (`/sys/class/pwm/pwmchip0/pwm0`, npwm 11) but enabling it alone lights nothing |
| IR-cut | GPIO 78, `set` = night, `clear` = day (relay audible) | vendor dn_switch log `ir_cut_gpio_port 78`; `gpio set/clear 78` on the board |
| Lamps off at boot | `muxes.sh` drives GPIO 15 and 14 low | script placed in `/usr/share/openipc/muxes.sh` on the board, rebooted; lamp stays dark until majestic takes over |
| Web UI PTZ | Live page pan/tilt pad moves the head; Motor controls shows Service Available / Backend gpio / Axes pan tilt | PTZ files and `gpio-motors` copied onto the board from the webui dist, then rebooted |
| Microphone | works: `/audio.pcm` returns samples | `curl http://127.0.0.1/audio.pcm` with `audio.enabled true` |
| Speaker | GPIO 61, the amplifier enable | GPIO sweep while playing a tone; `audio.speakerPin 61` makes it audible |
| Tilt direction | inverted, `ptz_invert tilt` | the webui's up button moved the head down; a 5-pin head shares its four phases between the axes, so the pin order cannot fix it |
| SD card | works: 64 GB card formats to exFAT and takes recordings | webui: format the card, record, then download the clip to a PC |
| Wi-Fi | none — the board has an Ethernet port only | no Wi-Fi module on the board |
| Reset button | GPIO 66, pressed reads 0 | exported as an input, `cat /sys/class/gpio/gpio66/value`: 1 at rest, 0 while the button is held; with `gpio.conf` (`button=66`) and `reset-button` on the image, holding it 5 s beeps and reboots |

## Night mode

`customizer.sh` sets `nightMode.irCut auto`, `irCutPin1 78`, `backlightPin 14`
(the IR lamp), `whiteLightPin 15` (the white lamp), `colorToGray true`,
`lightMonitor true`, `autoNightGain 8` / `autoDayGain 4`, and
`autoNightDelay` / `autoDayDelay` 8 s. The switch is driven by the gain
threshold: daylight sits at about 2x (`night_auto_gain_milli 2049`), the dark
well above it.

At night the IR lamp lights and the white one stays off -- `whiteLight` is left
at its default, and covering the lens lit only the IR lamp. (Before the IR lamp
was mapped, `backlightPin 15` put the white lamp on the "camera light" key and
that is what lit up; it worked, but it was the wrong lamp on the wrong key.)

The driver used to report an exposure ceiling of 333 s -- a units bug, the
value is microseconds -- so exposure exhaustion could never fire; the review
fixed it to 0.333 s. Re-checked after that fix: covering the lens brings the
lamp on and the picture to black and white in about 8 s, and uncovering it
returns to day in the same time.

Dark room, the IR lamp lighting a wall 1-2 m away, six minutes: with the lamp
on the gain reads 1719-1769, under `autoDayGain 4` (4000), so the policy does
count toward day -- and majestic turns the lamp off and re-reads before it
believes it:

    day refused: with the lamp down the gain is 16384 -- the lamp was the daylight

three times in the six minutes. `night_flips_1h` stayed at 5 and there was no
`Change mode to DAY`, so the camera holds night. `night_auto_dwell_seconds`
climbed 16 -> 32 -> 64 (the flap penalty at its 8x cap), so the worst case
return-to-day delay is 64 s.

Removing both gain thresholds to go back to the exposure trigger does not work
on this part: the camera enters night and never returns to day, with
`isp_exptime 30016` us and `isp_exposureismax 0` in both states.

## PTZ self-test

`S94ptz-selftest` sweeps the head at boot: left, back, right, back
(pan +20, -20, -20, +20), then up, back, down, back (tilt +10, -10, -10, +10),
all at 10 ms a micro-step. 20 pan steps turn the picture about 20 degrees,
eyeballed from the picture shift rather than measured. It is off by default;
turn it on with

    fw_setenv ptz_selftest on

and off again with `fw_setenv ptz_selftest`.

It is numbered S94 so it runs *before* S95majestic, and it runs in the
foreground: until majestic is up there is no webui and no CGI (the PTZ pad
calls `cgi-bin/j/ptz.cgi`), so no user command can land in the middle of the
sweep. The price is that video and recording start about 10 s later.

Somebody has to be watching the camera: `gpio-motors` cannot see a dead coil or
a stalled motor and reports success for both. Only a call that fails outright
stops the sweep, with a line in syslog under `ptz-selftest`.

For the same reason the head returns to its start only if it was clear of the
mechanical stops. Parked closer to one than the sweep goes, it loses the
outward steps but not the return, and ends up to 20 pan / 10 tilt steps from
where it was aimed.

There are no end switches: `ptz_limits` is unset, and the one candidate pin a
3-position GPIO scan turned up (GPIO 54: 0 at centre, 1 at every end on both
axes) failed a longer read -- it flips 0/1 at random in every position, so it
is a floating pin like the 82/83/85 the light-sensor hunt found. So the sweep
is kept small on purpose and there is no homing.

The pins and the tilt inversion come from the U-Boot env `customizer.sh` sets;
with no env the script does nothing.

## Web UI PTZ

The PTZ controls in the webui are not a setting: `cgi-bin/p/common.cgi` derives
them from the environment (`ptz_control`, `ptz_gpio`, `ptz_caps`) and from
`gpio-motors` being on the image. What puts them in an image is
`BR2_PACKAGE_GPIO_MOTORS=y` in the defconfig -- `BR2_PACKAGE_MAJESTIC_WEBUI_PTZ`
defaults to it, and without it `a/preview-ptz.js`, `cgi-bin/p/motor.cgi` and the
rest are stripped at build time (`motor.cgi` is emptied, never removed).

## Not mapped yet

Status LEDs. Do not add `gpio.conf` entries for them until they are measured --
the sibling `ssc325_lite_mercury-ms200c` has guesses for some of these and
they do not carry over.

An output sweep (driving every unassigned GPIO high and low) rebooted the
board partway through: one of them is wired to something a camera must not
drive. Do not run that sweep again as a whole; if it has to be finished, do it
a pin at a time and remember the pin that brought the board down.

The red and green LEDs blink alternately while the camera works, and both go
dark once every GPIO has been set to input -- so they are SoC pins that U-Boot
left driven as outputs, not the PHY's link/activity pair. Which two pins was
not pinned down: a per-pin output sweep over 0..60 did not light either of
them before the session ended. Nothing in this image drives a status LED, so
mapping them is cosmetic.

Light sensor: none found. A 5 s input sweep that happened to cover a light
change first showed GPIO 82 and 85 moving, but polling 82, 83 and 85 once a
second for 20 s has all three flipping 0 and 1 at random while the room light
was toggled on a known rhythm -- they are floating pins, not a sensor. The
kernel has CONFIG_IIO off and no SSC325 ADC driver, so an analogue sensor
could not be read on this image either. Day/night stays on the gain thresholds
(see Night mode).

## What this device needs outside this directory

Four things live in other repositories and are **not** part of the device
profile:

1. `OpenIPC/sensors` (merged as #18) -- `sigmastar/infinity6/sensor_sc2231_mipi.c`,
   the sensor driver module itself.
2. `OpenIPC/firmware` #3296 -- the `sc2235e` arm in
   `general/package/sigmastar-osdrv-infinity6/files/script/load_sigmastar`.
   Without it the detected name reaches the unsupported-sensor branch and the
   driver from item 1 is never loaded.
3. `OpenIPC/firmware` #3296 -- the `sc2235e.bin -> sc2239.bin` link in the same
   package's `.mk`, made only when `sc2239.bin` is in the image.
   `BR2_OPENIPC_SNS_MODEL` is left unset on this device on purpose: with it set
   the install glob would look for a `sc2235e.bin` that does not exist in the
   package.
4. `OpenIPC/firmware` #3296 -- `ptz_invert` in `gpio-motors`. Without it the
   tilt axis runs backwards; the four phases are shared between the two axes
   on this 5-wire head, so the pin order cannot turn one of them round.

This profile therefore has to go in **after** #3296: before it, an image built
from it has no video and `ptz_invert` does nothing.
