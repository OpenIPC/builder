![OpenIPC logo][logo]

## OpenIPC Builder
_Experimental system for building OpenIPC firmware for known devices_


### Release notes for the device

oQo ICF001 (AnyCloud39AV100 / AK3918AV100N): 64 MB RAM, 8 MB SPI NOR
(XM25QH64C), ImageDesign MIS5001 on 2-lane MIPI RAW10, RTL8733BU on USB,
microSD on mmc1.

What this profile adds to the AK3918AV100 family image:

- **Its own devicetree.** The family image appends the EVB's blob; this board
  needs microSD card detect on GPIO 4 (the EVB uses GPIO 9), no inverted slot
  power, no SDIO host, no Ethernet PHY, sensor reset on GPIO 23, and MIPI
  lanes in the order 0 1 4 2 3 5. The board file is
  `arch/arm/boot/dts/ak3918av100-oqo-icf001.dts` in OpenIPC/linux, and the
  profile's kernel config fragment
  (`br-ext-chip-anyka/board/ak3918av100/ak3918av100-oqo-icf001.config`, one
  line on the family config) names it in `CONFIG_AK_OPENIPC_DTB`.
- **The Wi-Fi power rail.** The RTL8733BU's 3.3 V switch is GPIO 98, which the
  EVB drives as mmc2's SDIO card power; with mmc2 disabled nothing raises it,
  and it cannot be a gpio-hog (the pinctrl registers its gpiochip before its
  pinctrl device, so a request made at chip registration fails). The board's
  `rtl8733bu-oqo-icf001` arm of `/etc/wireless/usb` (OpenIPC/firmware) raises
  the rail from userspace and loads the driver, as the stock firmware does;
  `customizer.sh` points `wlandev` at it, so S40network runs it. The rail
  does not have to be up before the `ak_hcd` USB host probes: that host is
  in `/etc/modules`, so S35modules brings it up first. This was verified
  with an earlier setup where the rail was raised from an S36wifipower
  init script, one script after S35: the host still picked the dongle up as
  a hot-plug, its connect event seen seconds after the hub is registered.
  The `rtl8733bu-oqo-icf001` arm waits for wlan0 before S40network sets the
  MAC and brings the interface up.
- **Wi-Fi onboarding.** The camera has no Ethernet port and the user has no
  UART, so a brand-new camera would be unreachable. `openipc-wifi-ap`
  (upstream) serves a setup AP (`OpenIPC_<last4mac>`, 192.168.42.1) for
  900 s per power-up while the camera is unclaimed — root password still
  empty; once the camera is claimed the AP stays for a short grace period and
  goes away, whether or not it has joined a network. It rides on
  wpa_supplicant's built-in AP mode (`select WPA_SUPPLICANT_AP_SUPPORT`) and
  BusyBox udhcpd, both already in the family image's toolchain reach.
- **The hostname follows the OpenIPC naming.** The profile does not pin it:
  the standard `S31hostname` (OpenIPC/firmware) sets the name —
  `<soc>-<sensor>`, the build default `openipc-ak3918av100`
  (`BR2_TARGET_GENERIC_HOSTNAME` in `general/openipc.fragment`) until both
  are in the U-Boot env — and keeps `/etc/hosts` in sync without
  overwriting a name the user has set. The bootloader's default env carries
  `soc=ak3918av100`, and `customizer.sh` sets `sensor=mis4001`, so the
  camera becomes `ak3918av100-mis4001` (and `load_anyka` loads
  `open_sensor_mis4001` by name). `majestic` ships mDNS and has it enabled
  by default (`mdns:` in `/etc/majestic.yaml`), so the camera is found as
  `<name>.local` — `ak3918av100-mis4001.local` — and it also answers to
  `openipc.local`. No second responder is installed; the current name is
  always in `/etc/hostname`.
- **Night mode pins.** The image ships no `/etc/majestic.yaml`, so
  `customizer.sh` names the board's IR-cut motor (GPIO 58/66) and IR LED
  (GPIO 10) with `cli -s .nightMode.irCutPin1 58`, `irCutPin2 66`,
  `backlightPin 10`, the way the other Anyka profiles do.
- **Updates stay on this profile** (`fw_setenv upgrade` in `customizer.sh`
  points at this device's `ak3918av100_lite_oqo-icf001-nor-split.tgz`): the
  family image has the EVB devicetree and would undo the above.

The part is an ImageDesign MIS5001 (it reports MIS4001's chip id, hence the
names in the port — OpenIPC/firmware#3147). The driver and the tuning are in
the image now, but the video is not done: the 2-D picture still comes out
row-flat (OpenIPC/firmware#3185). `open_sensor_mis4001.ko`, an open MIS4001
driver in the anyka-opensdk-ak3918av100 package, ships with the family
image, and this profile adds the two pieces that stay board-specific — the
factory ISP tuning (`/etc/sensor/isp_mis4001_mipi_2lane_av100.conf`) with
one manual white-balance record on top, and the verified module options
(`/etc/modprobe.d/mis4001.conf`, `mode=1 lane_mbps=675`;
`load_anyka` passes `check_id=1` itself, and the reset GPIO comes from the
device tree).

The WB record is a measured change, not a taste call. The factory record
leaves the picture blue at every brightness: mean R/G/B 74/80/128 (B/R
1.73), p95 168/180/230. The 10-byte override (`wb_type=0`,
`r/g/b=2048/256/128` at `0x1405C`; the rest of the blob is untouched, md5
`6722247a…` → `17bf9b3d…`) balances the channels: mean 84/91/97 (B/R 1.16),
p95 176/182/176, chroma (Cb/Cr std) 11.6/7.9 → 7.8/7.1 — measured on the
live camera on 2026-12-08 (/image.jpg before and after) and verified across
a reboot (ISP up, MJPEG and RTSP working). Forcing manual WB gives nothing
away: this ISP build's AWB does not run usefully — `wb_status=2` does not
converge (gains stay 450/256/460, `IsStable 0`, and the conf's
`awb_calib_info` is all zeros), and majestic's `isp.awbMode: auto` is
accepted and ignored on anyka/AV100, the same finding as upstream's
#378/#443 for other Anyka parts. It is a fixed calibration for the scene
the camera sees: a different illuminant needs a different record, and that
is a later change on top.

The excludes list still prunes every sensor driver and ISP conf the family
image carries for the other sensors: none of them can bind this chip.

[logo]: https://raw.githubusercontent.com/OpenIPC/.github/refs/heads/main/assets/openipc-logo-black.svg
