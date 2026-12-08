# 393-2M-4G — Goke GK7102C-A

Body marking `ST393-2M-4G`. A pan/tilt indoor camera that shares the
GK7102C-A board family with `gk7102ca_lite_umea-qc01x` but is a different
product: a different sensor and a different radio.

| | this board | umea-qc01x |
|---|---|---|
| Sensor | jxf37 | MIS2003 |
| Wi-Fi | RTL8188FU, USB | RDA5995, USB |
| Pan/tilt | 74HC595 via gpiostep | — |

## Sensor

jxf37, bound by name at boot: `customizer.sh` sets `fw_setenv sensor jxf37`
and `load_goke -i` links `/etc/sensors/jxf37_hw.bin` for `sensor.ko`. The
env-lookup block in `load_goke` is **OpenIPC/firmware#3137 — not merged yet**:
until it lands, a plain master build leaves `sensor.ko` unbound (the nightly
gk7102s images already ship that block, md5 `3367d11b…`). The ISP tables are
the goke-osdrv-gk710x package's own jxf37 copies — identical to the stock
`/bak` ones, byte for byte. No vendor sensordetect blob is shipped (firmware
#3130); `ipctool` is the detection path.

## Device nodes

The `/dev/gk_*` media nodes are created by the profile's `S11devnode` overlay
script. `load_goke` creating them itself is **OpenIPC/firmware#3133 — not
merged yet**; until then the overlay script is the only thing that makes
them, which is why the profile ships it.

## Wi-Fi

RTL8188FU on USB, no power GPIO — `modprobe 8188fu` is enough (the common
`/etc/wireless/usb` already handles `wlandev=rtl8188fu-generic`, which
`customizer.sh` sets). `BR2_PACKAGE_RTL8188FU_OPENIPC=y` builds the module
against the 3.4.43 kernel; cfg80211/mac80211 ship as modules in the kernel
config.

## Pan/tilt head

The coils sit on a 74HC595 shift register:

| Signal | GPIO |
|---|---|
| 74HC595 SRCLK (sck) | 5 |
| 74HC595 SER (si) | 28 |
| 74HC595 RCLK (rck) | 27 |

`/etc/modules` loads `gpiostep sr_gpios=5,28,27`; `/etc/gpiostep.conf` holds
placeholder calibration values marked as such in the file.

## Other pins

| Function | GPIO |
|---|---|
| IR lamp — `nightMode.backlightPin` | 23 |
| White lamp — `nightMode.whiteLightPin` | 24 |
| IR-cut coil, night — `nightMode.irCutPin1` | 14 |
| IR-cut coil, day — `nightMode.irCutPin2` | 17 |
| Speaker — `audio.speakerPin` | 12 |

The light sensor is a CDS cell on an ADC, not a GPIO — it has no
`nightMode.lightSensorPin`. The majestic `cli` lines are commented out
because there is no majestic build for gk710x yet; uncommenting them (plus
the `.ptz.*` lines) is all that is left when it lands.

## To calibrate on hardware

- `pan_travel` / `tilt_travel` in `/etc/gpiostep.conf` — steps between the
  gearbox stops;
- `pan_left` / `tilt_up` — direction signs against the sensor orientation;
- `pan_delay_us` / `tilt_delay_us` — step rate headroom (20000 is a slow
  placeholder);
- `pan_frame_steps` / `tilt_frame_steps` — steps per frame at 1080p;
- `home` — enable homing once travel is measured.
