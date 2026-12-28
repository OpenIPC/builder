![OpenIPC logo][logo]

## OpenIPC Builder
_Experimental system for building OpenIPC firmware for known devices_


### Release notes for the device

**Moes P52** (Tuya, product code NC7-class; the same shell sold as
WCM-P52 on Ingenic) — AnyCloud39AV100 / AK3918AV100N, SmartSens SC3336 on
2-lane MIPI, AltoBeam ATBM6012B on USB, 64 MB RAM, 8 MB SPI NOR, microSD on
mmc1, pan/tilt head (two HZF-24BYJ48 steppers), IR-cut filter, IR lamp, white
lamp, microphone and speaker.

> **Draft status.** Everything below comes from the stock firmware's full
> 8 MB NOR dump (the `Moes_P52.zip` posted in
> [OpenIPC/builder#36](https://github.com/OpenIPC/builder/issues/36)) and
> from the merged OpenIPC profiles it was modelled on. **Nothing here has
> run on hardware yet** — every pin, number and default in this profile is
> dump-derived or inherited from a template, not measured on a P52.

#### Board specifics

- **Flash and boot** — the stock layout is 9 partitions (U-Boot 2019.10,
  ENV 0x37000 + ENVBK 0x38000, DTB, kernel 1600K, rootfs 2200K, CONFIG 400K,
  FACTORY 64K, APP 3636K mounted over /usr). This profile builds the
  OpenIPC layout instead — OpenIPC U-Boot + `post-image-split.sh`
  firmware.bin (kernel + squashfs), `FLASH_SIZE=8`, exactly the oQo
  ICF001 shape. Installing it on a stock camera is its own stage-2 task
  with its own plan; this profile only produces the image and the
  `-nor.tgz` for `sysupgrade`. The stock vendor U-Boot helps there: it
  interrupts (`bootdelay=1`, Ctrl+C on the UART console) and can fatload
  a kernel, rootfs and APP off a FAT SD card by fixed file names — the
  recovery paths already exist.
- **Devicetree** — `arch/arm/boot/dts/ak3918av100-moes-p52.dts`, selected by the kernel config fragment
  line
  `CONFIG_AK_OPENIPC_DTB="ak3918av100-moes-p52"`. Source of truth is the
  stock DTB (`SQ38_MBM_AK3918AV100N(SC3336)_V1.0.03 board`, decompiled
  from the dump), itself built on the SDK
  reference `SQ38_MBM_AK3918AV100N_SC3336_V1.0.0.dts` already in the
  OpenIPC/linux tree. Facts to carry over: sensor I2C 0x30, reset GPIO 19
  and power-down GPIO 18 (both active low); microSD on mmc1, card detect
  GPIO 49 (active low), slot power GPIO 50 (inverted); USB host on; no
  SDIO host; Ethernet node present but the board has no PHY (the stock
  `load_eth.sh` prints "not support eth0 exit"); 64 MB RAM with a 27 MB
  DMA/ION reserve at 0x81400000; the EVB's leds/gpiokeys/adkeys nodes off.
  The kernel fragment's `CONFIG_LEDS_GPIO`/`CONFIG_LEDS_TRIGGER_HEARTBEAT`
  lines assume the DTS describes the status LEDs as gpio-leds (oQo
  pattern, OpenIPC/linux#847) — keep them in sync with the DTS.
- **Wi-Fi** — an AltoBeam ATBM6012B on USB, enumerated as 007a:888b (the
  one USB ID the stock `atbm603x_comb_wifi_usb.ko` claims, its `modinfo`
  alias; the OpenIPC comb driver binds both 007a:888b and 007a:8888). The
  stock `load_wifi.sh` loads it with `wifi_bt_comb=1` and talks BLE
  through `/dev/atbm_ioctl` for Tuya. This image ships no BLE daemon, and
  the driver's `wifi_bt_comb` parameter only picks which built-in
  firmware image the module loads (Wi-Fi+BLE comb at 1, Wi-Fi-only at 0,
  the default — `fwio.c` of OpenIPC/atbm_60xx), so the profile's arm
  loads the module without the parameter, the way every upstream arm
  does. **No power or reset pad for the radio**: the stock scripts and
  the DTB's USB node touch no GPIO around it (unlike, say, the HVT3610S3,
  which switches its ATBM6012B from a GPIO), it is always powered from
  the bus — so the board's `atbm603x-ak3918av100-moes-p52` arm of
  `/etc/wireless/usb` only modprobes and waits for wlan0; the
  `/etc/wireless/adapters` file offers that arm alone (no wired port to
  fall back to). `ak_hcd` reaches `/etc/modules` through the osdrv
  package's post-build hook.
- **Pan/tilt** — two 4-wire steppers (HZF-24BYJ48), stock DTB motor0
  `pwm-pins <7 6 4 8>` with a 512-step travel and motor1 `<10 9 5 11>`
  with 4096 steps (both 4096 steps to a circle), driven here by
  `gpiostep` (`pan_gpios=7,6,4,8 tilt_gpios=10,9,5,11` in
  `/etc/modules`) through `majestic-af`'s gpiostep actuator — the juan
  5523-W6-Q and appix SC03-W pattern. **No limit switches**: the stock
  vendor driver only counts steps between 0 and total-steps, so gpiostep's
  calibration sweeps are software-bounded the same way. The stock driver
  (`ak_motor.ko`, timers 3/5) is not shipped and its DTB nodes stay out of
  the board DTS, the pads going to GPIO claim. **Unverified:** the coil
  order within each motor (the stock DTB's pwm-pins order is the vendor
  driver's wiring order, and juan's stock DTB lied about the same thing),
  which motor is pan and which is tilt — the travels argue motor1 (4096,
  a full circle) = pan and motor0 (512, about 45°) = tilt, the reverse of
  this draft's `/etc/modules` mapping, and the stock app's own
  direction-override flags (`/tmp/S_MOTOR_UPDOWN_F`/`LEFTRIGHT_F`) hint
  the directions may need majestic's headPanLeft/headTiltUp keys — and
  the pan speed in `S31ptzhead`, which is juan's rate as a starting
  point, commented as such in the script. The head ships uncalibrated:
  no travel keys (at the schema default 0 the travel is "not known" — no
  soft limits, no position, no calibration) and `headCalibrate false`,
  so a boot never drives an unmeasured axis into its stops. One
  `gpiostep-ctl` command per motor settles the axes, directions and coil
  order on hardware; then count both travels, set
  `headPanTravel`/`headTiltTravel` in `S31ptzhead`, and only then turn
  calibration on.
- **Night mode** — the IR-cut solenoid is on GPIO 65/66. The one config
  the stock app reads is its own copy `/usr/bin/ps_ir.conf` (`ircut_a=66`,
  `ircut_b=65`, day levels 1/0; the `/etc/ps_ir_*.conf` files serve other
  board batches and are never opened), and it holds **66 high for day** —
  so majestic gets `irCutPin1 65` (night pulse) and `irCutPin2 66` (day
  pulse), the reverse of the stock file's a/b order (majestic's pin 1 is
  the night pulse). TODO on hardware: confirm by the lens
  reflection, as on oQo. The IR lamp is GPIO 2 (`backlightPin`), the
  white lamp GPIO 55 (`whiteLightPin`), both active high (stock DTB
  irled/w_led).
- **Automatic day/night** — from the sensor's exposure state, not from a
  light sensor. The stock firmware's `photosensitive_port = saradc1`
  entries and their 900/400 thresholds are vestigial: no binary carries
  the `photosensitive` string, and the SARADC driver never loads (its
  insmod is commented out in the stock `main.sh`) — the stock build
  switches day/night from the frame's brightness (`day_mode_check EV`,
  `day_to_night_lum`). So the profile runs `lightMonitor true` with no
  `lightSensorPin` (majestic's is GPIO-only anyway), `autoDayGain 2`
  (schema default) and `autoNightGain 8` as a **placeholder** — the
  schema draws no night rule without an explicit `autoNightGain`, and
  nothing here is calibrated.
- **Sensor and tuning** — the osdrv package's prebuilt
  `sensor_sc3336.ko` (identical file in the stock APP) with the stock
  ISP tuning shipped in this profile:
  `/etc/sensor/isp_sc3336_mipi_2lane_av100.conf`, 282 668 B, sha256
  `f901ddfb829c643c742a3b96f383cb8f15738371a5c7f43d6e1597538652908c`.
  That is **not** the juan 5523-W6-Q tuning (`eb6352be…`) — the profiles
  deliberately ship their own stock files. No open_sensor driver exists
  for the SC3336, so `anyka-opensdk-ak3918av100` is **not** in the
  defconfig (it only builds open_sensor_sc5336/mis4001; the userspace
  libraries majestic needs come from the osdrv package itself).
- **Audio** — microphone and speaker through the SoC codec (ak_pcm), as
  in the stock G711 setup; the profile sets Opus 48 kHz for RTSP. The
  speaker amplifier's enable is **GPIO 69, active high** — stock apps_main
  turns the amplifier on with `gpio_set(69, 1)` and off with `gpio_set(69, 0)`
  (sysfs value = physical level), and ak_pcm's probe reads the u32
  `speak-gpios-en` (default 1) while ignoring the DTB flags cell
  (`of_get_named_gpio_flags(..., NULL)`), so the stock DTB's
  `speak-gpios = <... 69 1>` flag does not make it active low. The profile
  sets `audio.speakerPin 69` and `audio.speakerPinInvert false` — the
  explicit non-inverted (active-high) majestic default. TODO on hardware:
  confirm by ear — a tone to `/play_audio`, the way the oQo speaker was
  checked; the active-high sense comes from the stock userspace calls, not
  from a meter.
- **Status LEDs** — green GPIO 26 and red GPIO 58, both active low (red
  default-on in the stock DTB), gpio-leds in the board's draft DTS (not
  yet in the linux tree).
  This draft ships no LED state script (the oQo one is board-specific and
  hardware-verified; copying it unverified would pretend more than it
  is). The kernel fragment already enables leds-gpio so the leds appear
  as `/sys/class/leds/{gled,rled}` once the DTS lands.
- **Buttons** — the board's one active button input is GPIO 56: the stock
  app polls it (edge=both) and a click runs the Tuya doorbell/call
  handler (`IPC_DOORBELL_PRESS`, a 10-second window to repress and
  cancel). GPIO 98 is dead code in this build — its setup function is
  never called, the exported input is read by nobody, and the `key98en`
  flag file only marks "first click after a config reset". There is **no
  factory-reset button** (the stock "reset" is a cloud command).
  `RESET_BUTTON` stays omitted and `gpio.conf` has `button=-1`. If the
  doorbell button is ever wanted under OpenIPC, it is a gpio-keys node in
  the board DTS (TODO, optional) — not a reset handler.
- **Hostname** — not pinned: `customizer.sh` sets `sensor=sc3336`, so
  `S31hostname` names the camera `ak3918av100-sc3336`.
- **Updates** stay on this profile — `customizer.sh` sets `upgrade` to
  `ak3918av100_lite_moes-p52-nor.tgz` (the plain `-nor.tgz` name is what CI
  renames the artifact to; sysupgrade's `nor_split_url()` rewrites it to the
  split-firmware variant with a fallback to the plain URL).

#### Installing OpenIPC from microSD (`installer/test_shell/install.sh`)

The profile ships `installer/test_shell/install.sh`, the SD-card installer
for this camera: the stock firmware executes everything under
`/tmp/sdcard/test_shell/` as root ~5 s into APP-mode boot, and the script
uses that to back up the stock flash and install OpenIPC in one boot —
no UART or SPI programmer needed. The wiki install guide references this
script; the user copies it to the card root as `test_shell/install.sh`
next to the release's `firmware.bin.ak3918av100` (+ `.md5sum`) and
`u-boot-ak3918av100-nor.bin`. It is **not** installed into the image:
`installer/` sits outside `general/overlay/`, so nothing lands in the
rootfs. The script derives its flash plan from the actual firmware file
size (any builder release that fits 7168 KiB), backs up the full stock
8 MiB (`stock-8M.bin` + per-partition images + MANIFEST) before touching
anything, and keeps the `upgrade` env URL above for later sysupdates.

#### Sources

- The stock full-NOR dump posted in
  [OpenIPC/builder#36](https://github.com/OpenIPC/builder/issues/36)
  (`Moes_P52.zip`) and its analysis: decompiled stock DTB, extracted
  rootfs1/rootfs2, live U-Boot env, the ps_ir configs. Every
  "stock"/"dump" statement above traces there.
- A runtime read of the stock firmware — who touches which pin, dead
  code, vestigial configs. The speaker GPIO 69,
  the 007a:888b radio with no power pad, the vestigial photoresistor, the
  GPIO 56 doorbell button (and the dead GPIO 98), the interruptible
  U-Boot and the motor numbers above come from there.
- Profile templates: `ak3918av100_lite_oqo-icf001` (defconfig shape,
  customizer/gpio.conf/wireless files), `ak3918av100x_lite_juan-5523-w6-q`
  (PTZ, SC3336), `ak3918ev300l_lite_appix-sc03w` (ATBM603x comb + PTZ +
  night pins in one profile). Package facts from OpenIPC/firmware
  `atbm603x-comb-openipc` (module name, USB VID/PID, `wifi_bt_comb`
  default 0), `gpiostep-openipc` (`pan_gpios`/`tilt_gpios`, no pins →
  refuses to load), `majestic-af` (`ptz.actuator gpiostep`), and the
  majestic-webui schema (nightMode/audio/image key names and types).

#### Verified on hardware

Nothing on a camera. The profile has been built once, offline, in
isolated copies of the trees (this builder at `4ad23a35`, firmware
`185899b85`, the `anyka-ak3918av100` kernel plus this board's DTS): the
build completes, and the image fits the OpenIPC split layout — uImage
1 766 508 B against the 1 769 472 B kernel slot (2 964 B to spare),
rootfs.squashfs 5 357 568 B, firmware.bin 7 143 424 B against the
7 552 K split limit. That proves the image assembles and carries this
profile's DTS, modules and overlay; it proves nothing about the camera.
No P52 has booted any of it.

#### TODO

- Board DTS `ak3918av100-moes-p52.dts` is drafted (it compiles clean with
  the tree's dtc 1.4.1, 0 warnings); landing it in the linux tree (its own
  PR) remains. The first full offline build is done: the uImage carries the
  board's DTB and fits the 1 769 472 B kernel slot with 2 964 B to spare.
- Rootfs size: 8 MB NOR with a ~1 MB Wi-Fi module. The oQo rootfs (with
  QUIRC and rtl8733bu, keeping mac80211) ended ~42 KB short of its slot
  (OpenIPC/builder#36); this draft trades QUIRC out (as juan and appix),
  ATBM in for RTL, gpiostep in, and excludes mac80211 + USB serial +
  fb/backlight modules. The build's size report decides; further levers
  if short: drop `ak_eth.ko` (~50 KB, no PHY on this board — the osdrv
  hook skips it once the module is gone), `MAJESTIC_FONTS`,
  `VTUND_OPENIPC`.
- Every pin: coil order and pan/tilt assignment of the motors (and their
  directions — majestic's headPanLeft/headTiltUp if an axis runs
  backwards), IR-cut direction by the lens reflection, IR/white lamp
  polarity and brightness by eye, PA enable by ear (GPIO 69 click). The
  radio's enumeration is 007a:888b from the stock files — confirm with
  `lsusb` at the first boot.
- The doorbell button (GPIO 56): if a use under OpenIPC is wanted, a
  gpio-keys node in the board DTS — future task, not part of this
  profile.
- `S31ptzhead`: the pan/tilt travels are absent until measured, and
  calibration stays off until then (the mapping may be the reverse — see
  Pan/tilt above); the pan speed is inherited. `image.mirror/flip` and
  `autoNightGain` are placeholders — measure and set.
- fw_env on the stock layout: ENV/ENVBK live at 0x37000/0x38000 (unlike
  oQo's 0x3c000); the uboot-tools env-autosearch patch should find them,
  check `fw_printenv` at the first boot.
- Onboarding screenshots and the wiki page, after a booting image.

[logo]: https://raw.githubusercontent.com/OpenIPC/.github/refs/heads/main/assets/openipc-logo-black.svg
