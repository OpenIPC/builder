![OpenIPC logo][logo]

## OpenIPC Builder
_Experimental system for building OpenIPC firmware for known devices_


### Release notes for the device

**Moes P52** (Tuya; the same shell sold as WCM-P52 on Ingenic) —
AnyCloud39AV100 / AK3918AV100N, SmartSens SC3336 on 2-lane MIPI, AltoBeam
ATBM6012B on USB, 64 MB RAM, 8 MB SPI NOR, microSD on mmc1, pan/tilt head
(two steppers), IR-cut filter, IR and white lamps, microphone and speaker.

#### Board specifics

- **Devicetree** — `arch/arm/boot/dts/ak3918av100-moes-p52.dts`, selected by
  the kernel config fragment line
  `CONFIG_AK_OPENIPC_DTB="ak3918av100-moes-p52"`: sensor I2C 0x30, reset
  GPIO 19 and power-down GPIO 18 (both active low), microSD on mmc1 (card
  detect GPIO 49 active low, slot power GPIO 50 inverted), USB host on, no
  SDIO host, no Ethernet PHY, 64 MB RAM with a 27 MB DMA/ION reserve. The
  DTS is drafted and compiles clean; landing it in the OpenIPC/linux tree
  is pending.
- **Sensor and tuning** — the osdrv package's prebuilt `sensor_sc3336.ko`
  with the stock ISP tuning shipped in this profile:
  `/etc/sensor/isp_sc3336_mipi_2lane_av100.conf`, sha256
  `f901ddfb829c643c742a3b96f383cb8f15738371a5c7f43d6e1597538652908c` (not
  the juan 5523-W6-Q tuning). No open_sensor driver exists for the SC3336,
  so `anyka-opensdk-ak3918av100` is not in the defconfig.
- **Wi-Fi** — an AltoBeam ATBM6012B on USB, enumerated as 007a:888b, with no
  power or reset pad: it is always powered from the bus. The board's
  `atbm603x-ak3918av100-moes-p52` arm of `/etc/wireless/usb` only modprobes
  and waits for wlan0; `/etc/wireless/adapters` offers that arm alone (no
  wired port to fall back to). `ak_hcd` reaches `/etc/modules` through the
  osdrv package's post-build hook.
- **Pan/tilt** — two 4-wire steppers driven by `gpiostep`
  (`pan_gpios=7,6,4,8 tilt_gpios=10,9,5,11` in `/etc/modules`) through
  majestic-af's gpiostep actuator. The controls ship disabled and
  uncalibrated — `ptz.enabled false`, no `ptz_control`/`ptz_caps`,
  `headCalibrate false` — because the axis mapping (which motor is pan) and
  the travels are unmeasured, and manual control could drive a possibly
  wrong motor into an unknown stop. To enable after hardware verification:
  settle the axes with `gpiostep-ctl`, count both travels into
  `headPanTravel`/`headTiltTravel` in `S31ptzhead`, then set `ptz.enabled
  true` and the `ptz_control`/`ptz_caps` lines (juan 5523-W6-Q / appix
  SC03-W pattern).
- **Night mode** — the IR-cut solenoid is on GPIO 65/66: majestic pulses
  `irCutPin1 65` for night and `irCutPin2 66` for day (TODO on hardware:
  confirm by the lens reflection). The IR lamp is GPIO 2 (`backlightPin`),
  the white lamp GPIO 55 (`whiteLightPin`), both active high.
- **Automatic day/night** — from the sensor's exposure state, not from a
  light sensor (the stock photoresistor entries are vestigial):
  `lightMonitor true` with no `lightSensorPin`, `autoDayGain 2` (schema
  default) and `autoNightGain 8` as a placeholder — nothing is calibrated.
- **Audio** — microphone and speaker through the SoC codec (ak_pcm); RTSP
  carries Opus 48 kHz. The speaker amplifier's enable is GPIO 69, active
  high: `audio.speakerPin 69`, `audio.speakerPinInvert false`. TODO on
  hardware: confirm by ear (a tone to `/play_audio`).
- **Status LEDs** — green GPIO 26 and red GPIO 58, both active low,
  described as `gpio-leds` in the board DTS (the kernel fragment enables
  `CONFIG_LEDS_GPIO`); no LED state script ships with this profile.
- **Buttons** — the one active button input is GPIO 56, the Tuya
  doorbell/call button in the stock app; there is no factory-reset button
  (the stock "reset" is a cloud command, and GPIO 98 is dead code in the
  stock build), so `RESET_BUTTON` stays omitted and `gpio.conf` has
  `button=-1`. A gpio-keys node for the doorbell button in the board DTS is
  an optional future task.
- **Hostname** — not pinned: `customizer.sh` sets `sensor=sc3336`, so
  `S31hostname` names the camera `ak3918av100-sc3336`.
- **Updates** stay on this profile — `customizer.sh` sets `upgrade` to
  `ak3918av100_lite_moes-p52-nor.tgz`; sysupgrade's `nor_split_url()`
  rewrites it to the split-firmware variant with a fallback to the plain
  URL.

#### Verified on hardware

Nothing on a camera yet: the profile has been built once, offline, and the
image fits the OpenIPC split layout. No P52 has booted any of it.

#### TODO

- Land the board DTS in the OpenIPC/linux tree (its own PR).
- Measure the pins on hardware: motor coil order, pan/tilt assignment and
  directions, IR-cut direction by the lens reflection, IR/white lamp
  polarity, speaker by ear (the head has no limit switches) — then enable
  the PTZ controls (see Pan/tilt).
- Rootfs size against the 8 MB NOR with the ~1 MB ATBM module: confirm with
  the build's size report.
- Check `fw_printenv` at the first boot: the stock ENV lives at 0x37000
  (unlike oQo's 0x3c000).
- Onboarding screenshots and the wiki page, after a booting image.

[logo]: https://raw.githubusercontent.com/OpenIPC/.github/refs/heads/main/assets/openipc-logo-black.svg
