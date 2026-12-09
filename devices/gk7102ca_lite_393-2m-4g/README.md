# 393-2M-4G — Goke GK7102C-A

Body marking `393-2M-4G`. An outdoor pan/tilt camera (dual light: IR and white LEDs, two antennas) that shares the
GK7102C-A board family with `gk7102ca_lite_umea-qc01x` but is a different
product: a different sensor and a different radio.

| | this board | umea-qc01x |
|---|---|---|
| Sensor | jxf37 | MIS2003 |
| Wi-Fi | RTL8188FU, USB | RDA5995, USB |
| Pan/tilt | 74HC595 via gpiostep | — |

## Sensor

jxf37, bound by name at boot: `customizer.sh` sets `fw_setenv sensor jxf37`
and `load_goke -i` links `/etc/sensors/jxf37_hw.bin` for `sensor.ko`
(OpenIPC/firmware#3137). Keep the env set: without it `load_goke -i` falls
back to asking ipctool. The ISP tables come from the firmware tree's own
goke-osdrv-gk710x package, which installs the jxf37 set for `gk7102ca`. No
vendor sensordetect blob is shipped (firmware #3130); `ipctool` is the
detection path.

## Goke SDK and device nodes

The image carries the firmware tree's goke-osdrv-gk710x package as is — the
GK710X SDK **v2.1.0** set for `gk7102ca` (OpenIPC/firmware#3174): the vendor
DSP firmware `gk_fw_7102c_a.bin` installed as `gk_fw.bin`, `libadi` **R17041**
and the jxf37 tables in `/etc/sensors`. The published gk710x majestic build is
linked against that libadi, so the profile ships no override of the package.
The `/dev/gk_*` media nodes are created by `load_goke` itself
(OpenIPC/firmware#3133).

## Kernel

The kernel follows the firmware tree's `gk7102ca_lite` config: the
`openipc/linux` `goke-gk710x` tree with `gk710xs.generic.config` — the same
source the v2.1.0 SDK's modules are built against (it exports
`gk_set_sensor_gpio` and `get_logo_{virt,pitch,size}`, which the vendor
`media.ko` r17085 needs). The profile keeps no kernel config of its own.

## Wi-Fi

RTL8188FU on USB, no power GPIO — `modprobe 8188fu` is enough (the common
`/etc/wireless/usb` already handles `wlandev=rtl8188fu-generic`, which
`customizer.sh` sets). `BR2_PACKAGE_RTL8188FU_OPENIPC=y` builds the module
against the 3.4.43 kernel; cfg80211/mac80211 ship as modules in the kernel
config.

## 4G modem (prepared, link not fully tested)

The camera carries a separate RNAF380-V1.01 modem board: a SIM slot, two
u.FL antenna connectors, power present — the two LEDs are on. The support
is prepared in the image but the modem path has not been fully exercised on
hardware yet. RNDIS path only, kept deliberately small for the ~450 KB of
free rootfs space (~300–400 KB saved against the full modem set):

- kernel drivers, all as modules: `option`/`usb_wwan`/`usbserial` for the
  AT ports, and `usbnet` with `rndis_host` (+`cdc_ether`) and `qmi_wwan`
  (+`cdc-wdm`) for the data interface;
- no PPP stack and no `usb_modeswitch` in the image — add them only if the
  modem turns out to need PPP or a mode switch;
- DHCP for usb0 is busybox `udhcpc`, already in the image;
- `/etc/wireless/modem` with the modem profiles is the firmware overlay's
  own file — the profile does not duplicate it.

`wlandev` stays `rtl8188fu-generic`: Wi-Fi is the primary channel. To bring
the modem up, point `wlandev` at one of the `/etc/wireless/modem` profiles,
e.g. `fw_setenv wlandev rndis-generic` — the `S40network` dispatch tries
`/etc/wireless/usb` and `/etc/wireless/sdio` first, then `modem`, so the two
paths do not collide.

## Pan/tilt head

The coils sit on a 74HC595 shift register:

| Signal | GPIO |
|---|---|
| 74HC595 SRCLK (sck) | 5 |
| 74HC595 SER (si) | 28 |
| 74HC595 RCLK (rck) | 27 |

On this head Q0-Q3 drive tilt and Q4-Q7 pan, the opposite of the module
default, so `/etc/modules` asks for `pan_bits=4,5,6,7 tilt_bits=0,1,2,3`.

Calibrated on hardware (2026-12-09): pan travels 1030 steps end to end,
tilt 156; `gpiostep.conf` keeps 978/149 (5% margin), step delays 1000/1500 us
(36/26 steps per second — the fastest clean pair; the kernel's 10 ms tick
flattens anything above ~2500 us) and homing left off, because it runs once
per boot and a long session can lose steps to supply sag.

The WebUI PTZ pad needs a `majestic-webui` that knows `gpiostep` (the rolling
`dist` release does; images older than late 2025 do not, and their pad only
recognises motorsd/anjoy).

`/etc/modules` loads `gpiostep sr_gpios=5,28,27`; `/etc/gpiostep.conf` holds
the values measured on this head (see above).

## Other pins

| Function | GPIO |
|---|---|
| IR lamp — `nightMode.backlightPin` | 23 |
| White lamp — `nightMode.whiteLightPin` | 24 |
| IR-cut coil, night — `nightMode.irCutPin1` | 14 |
| IR-cut coil, day — `nightMode.irCutPin2` | 17 |
| Speaker — `audio.speakerPin` | 12 |

The light sensor is a CDS cell on an ADC, not a GPIO — it has no
`nightMode.lightSensorPin`. Majestic is enabled in the defconfig
(`BR2_PACKAGE_MAJESTIC`, `MAJESTIC_FONTS`, `MAJESTIC_AF`), and the
`.ptz.*`/night-mode `cli` lines in `customizer.sh` are active — first boot
pins the board's night-mode/audio/codec settings and the PTZ keys. The
gk710x majestic binary is on the S3 now, so the package downloads it and
`majestic-af` provides the gk710x PTZ engine.

## To calibrate on hardware

- `pan_travel` / `tilt_travel` in `/etc/gpiostep.conf` — steps between the
  gearbox stops;
- `pan_left` / `tilt_up` — direction signs against the sensor orientation;
- `pan_delay_us` / `tilt_delay_us` — step rate headroom (20000 is a slow
  placeholder);
- `pan_frame_steps` / `tilt_frame_steps` — steps per frame at 1080p;
- `home` — enable homing once travel is measured.
