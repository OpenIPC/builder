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
| Fill lamp | GPIO 15, `set` lights it, `clear` turns it off | GPIO sweep on the board, then `gpio set/clear 15` |
| IR LED | GPIO 14 | vendor dn_switch log `ir_led_gpio_port 14`; toggling it does not light the fill lamp |
| IR-cut | GPIO 78, `set` = night, `clear` = day (relay audible) | vendor dn_switch log `ir_cut_gpio_port 78`; `gpio set/clear 78` on the board |
| Lamps off at boot | `muxes.sh` drives GPIO 15 and 14 low | script placed in `/usr/share/openipc/muxes.sh` on the board, rebooted; lamp stays dark until majestic takes over |
| Web UI PTZ | Live page pan/tilt pad moves the head; Motor controls shows Service Available / Backend gpio / Axes pan tilt | PTZ files and `gpio-motors` copied onto the board from the webui dist, then rebooted |
| Microphone | works: `/audio.pcm` returns samples | `curl http://127.0.0.1/audio.pcm` with `audio.enabled true` |
| Speaker | GPIO 61, the amplifier enable | GPIO sweep while playing a tone; `audio.speakerPin 61` makes it audible |
| Tilt direction | inverted, `ptz_invert tilt` | the webui's up button moved the head down; a 5-pin head shares its four phases between the axes, so the pin order cannot fix it |
| SD card | works: 64 GB card formats to exFAT and takes recordings | webui: format the card, record, then download the clip to a PC |
| Wi-Fi | none — the board has an Ethernet port only | no Wi-Fi module on the board |

## Night mode

`customizer.sh` sets `nightMode.irCut auto`, `irCutPin1 78`, `backlightPin 15`,
`lightMonitor true`, `autoNightGain 8` / `autoDayGain 4`, and
`autoNightDelay` / `autoDayDelay` 8 s. The switch is driven by the gain
threshold: daylight sits at about 2x (`night_auto_gain_milli 2049`), the dark
well above it.

The driver used to report an exposure ceiling of 333 s -- a units bug, the
value is microseconds -- so exposure exhaustion could never fire; the review
fixed it to 0.333 s. Re-checked after that fix: covering the lens brings the
lamp on and the picture to black and white in about 8 s, and uncovering it
returns to day in the same time.

## Web UI PTZ

The PTZ controls in the webui are not a setting: `cgi-bin/p/common.cgi` derives
them from the environment (`ptz_control`, `ptz_gpio`, `ptz_caps`) and from
`gpio-motors` being on the image. What puts them in an image is
`BR2_PACKAGE_GPIO_MOTORS=y` in the defconfig -- `BR2_PACKAGE_MAJESTIC_WEBUI_PTZ`
defaults to it, and without it `a/preview-ptz.js`, `cgi-bin/p/motor.cgi` and the
rest are stripped at build time (`motor.cgi` is emptied, never removed).

## Not mapped yet

Reset button, status LEDs, light sensor. Do not add `gpio.conf` entries
for them until they are measured -- the sibling `ssc325_lite_mercury-ms200c`
has guesses for some of these and they do not carry over.

## What this device needs outside this directory

Three pieces live in other repositories and are **not** part of the device
profile:

1. `openipc/sensors` — `sigmastar/infinity6/sensor_sc2231_mipi.c`, the sensor
   driver. Without it `load_sigmastar` has no `sc2235e` arm and no module to
   load.
2. `OpenIPC/firmware` — the `sc2235e` arm in
   `general/package/sigmastar-osdrv-infinity6/files/script/load_sigmastar`.
3. `OpenIPC/firmware` — `ln -sf sc2239.bin $(TARGET_DIR)/etc/sensors/sc2235e.bin`
   in the same package's `.mk`. `BR2_OPENIPC_SNS_MODEL` is left unset on this
   device on purpose: with it set the install glob would look for a
   `sc2235e.bin` that does not exist in the package.

## Collected data

`mipc251-4-creak/` in the firmware workspace holds the vendor firmware dump,
the ABI comparison of the vendor modules against the OpenIPC image, the
sensor register-table cross-check against openipc/openhisilicon, and the
build artifacts used while bringing the board up.
