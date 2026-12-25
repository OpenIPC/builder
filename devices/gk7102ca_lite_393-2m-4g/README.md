# 393-2M-4G — Goke GK7102C

Outdoor pan/tilt camera: dual light (IR + white LEDs), two antennas, SIM slot,
Ethernet on an RJ45 pigtail.

| | |
|---|---|
| SoC | Goke GK7102C (ARM1176), 64 MiB RAM. The die reads `GK7102C 7GKP32 1745`; the SDK reports chip id 5 |
| Flash | 8 MiB SPI NOR |
| Sensor | GalaxyCore JXF37 |
| Wi-Fi | RTL8188FU (USB) |
| Pan/tilt | 74HC595 shift register |
| 4G | separate RNAF380-V1.01 module with its own antennas |

## Firmware

Built on the firmware tree's `gk7102ca_lite` stack: the `openipc/linux`
`goke-gk710x` kernel with `gk710xs.generic.config`, the GK710X SDK v2.1.0 set
(`media.ko` r17085, `libadi` R17041, `gk_fw_7102c_a.bin` as `gk_fw.bin`) and
the jxf37 ISP tables. The profile carries no kernel or vendor-SDK overrides.

## Wi-Fi

The Wi-Fi module has its own **u.FL connector and nothing is plugged into it**
from the factory: both case antennas go to the 4G module. There is enough slack
in the antenna cables under the SIM module to move one of them to the
RTL8188FU's u.FL, and that was verified on this board: one antenna now feeds
Wi-Fi, the other stays on 4G. Measured after the swap: `iwconfig` quality
85-100/100, 65 Mbit/s PHY, ~25 Mbit/s real TCP from a laptop, 4-6 ms to the
router without loss. The driver does not expose dBm — `wpa_cli signal_poll`,
`iwconfig` and `/proc/net/wireless` all report a 0-100 scale. `wlandev` is set
to `rtl8188fu-generic` on first boot; change the network with
`fw_setenv wlanssid` / `fw_setenv wlanpass` and reboot.

Two pitfalls on this SoC:

- **Unaligned access.** Binaries built by GCC 13 for armv6 occasionally lose
  the last byte of an unaligned word/halfword store (reproduced on a GK7102C:
  one byte of a 6-byte MAC copy came back wrong once in 2000 iterations). In
  `wpa_supplicant` that corrupts the PTK and WPA2 never passes the 4-way
  handshake — association succeeds, then `4-Way Handshake failed` /
  `reason=15` with a correct password; the same defect also breaks `dropbear`
  (no common cipher). The profile sets `BR2_TARGET_OPTIMIZATION=
  "-mno-unaligned-access"` for that reason.
- **wext does not work.** `rtw_wx_set_wap` returns EPERM on this driver, so
  `wpa_supplicant` must use `-D nl80211`; the stock `-D nl80211,wext` is fine.

## 4G

The RNAF380-V1.01 modem board is present and powered, with a SIM slot and two
u.FL outputs. The image carries the RNDIS minimum — `option`, `usb_wwan`,
`usbserial`, `usbnet` with `rndis_host`/`cdc_ether`, `qmi_wwan` — and no PPP
stack or `usb_modeswitch`. The modem path has **not** been exercised on
hardware yet; bring it up with `fw_setenv wlandev <profile>` from
`/etc/wireless/modem`.

## Pan/tilt

The coils sit on a 74HC595: CLK 5, DATA 28, LATCH 27. On this head Q0-Q3 drive
**tilt** and Q4-Q7 **pan**, the opposite of the module default, so
`/etc/modules` names both windows (`pan_bits=4,5,6,7 tilt_bits=0,1,2,3`).

Calibrated on hardware: pan 978 steps and tilt 149 (5% margin off the measured
1030/156), step delays 1000/1500 us — 36/26 steps per second, the fastest clean
pair, since the kernel's 10 ms tick flattens anything above ~2500 us — frame
steps 370/56. Homing is off: it runs once per boot, and long continuous
stepping can lose steps to supply sag (the head recovers after a pause; worth
checking the head's power rail).

## Other pins

IR LED 23, white LED 24, IR-cut 14/17, speaker 12. The white lamp is in manual
mode, so the WebUI owns it instead of motion detection. White LED 24 is
active-low, the profile sets `nightMode.whiteLightInvert`.

## Status

Verified on hardware: 1080p15 video, sensor binding, Wi-Fi and Ethernet,
PTZ through both the WebUI pad and `/ptz`, IR-cut/LEDs, `sysupgrade`.
Not verified: the 4G link and audio (the SoC's majestic build has no audio
backend yet).

## First install from the stock firmware (no UART)

The stock firmware of this board runs `/mnt/debug_cmd.sh` from an SD card as root
(`/bak/start.sh`), so kernel + rootfs can be written from a FAT32 card with two
`flashcp` calls and no UART. The stock system cannot set `bootargs` (no
`fw_setenv`), so the image carries the command line in the kernel instead:

* `br-ext-chip-goke/board/gk710x/gk7102ca_393_2m_4g_cmdline.config` — kernel
  config fragment with `CONFIG_CMDLINE` + `CONFIG_CMDLINE_FORCE`:

  ```
  console=ttySGK0,115200 mem=35M rootfstype=squashfs root=/dev/mtdblock3
  mtdparts=gk_flash:320K(uboot),1664K(kernel),1472K(rootfs_data),4672K(rootfs),64K(misc)
  init=/init
  ```

* `general/overlay/etc/fw_env.config` — `mtd0 0x40000 0x10000 0x10000`, so the
  bootargs can be normalised with `fw_setenv` from OpenIPC after the first boot;
  later images may drop the fragment.

The flash layout keeps the vendor U-Boot (320K) untouched and puts the rootfs
into the stock `mtd`/`bak` area at `0x360000`. Sizes on 2026-12-12: kernel
1 406 024 B (slot 1664K), rootfs 4 780 032 B (partition 4672K).

`general/scripts/excludes/gk7102ca_lite.list` trims what this board never uses:
the sc1135/gc1034 ISP blobs (the camera has a JXF37 only) and the USB-gadget
modules (no gadget port). Without them the squashfs does not fit the 4672K
rootfs partition.

The card also needs `uImage.gk7102ca`, `rootfs.gk7102ca` and the flashing
`debug_cmd.sh`; the full procedure and the SD-hook details are in
`docs/flash-openipc-without-uart.md` §6 and
`docs/stock-access-uart-wifi-2026-12-12.md`.
