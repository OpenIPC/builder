![OpenIPC logo][logo]

## OpenIPC Builder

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
  board's kernel config — carried in OpenIPC/firmware at
  `br-ext-chip-anyka/board/ak3918av100/ak3918av100-oqo-icf001.config`, the one
  file this profile references but does not copy — names it in
  `CONFIG_AK_OPENIPC_DTB`.
- **The Wi-Fi power rail.** The RTL8733BU's 3.3 V switch is GPIO 98, which the
  EVB drives as mmc2's SDIO card power. With mmc2 off nothing raises it, so
  `S36wifipower` in the overlay does it before the USB host probes. It is
  guarded by `/proc/device-tree/model`, so the same rootfs stays safe on other
  Anyka boards.
- **Wi-Fi onboarding.** The camera has no Ethernet port and the user has no
  UART, so a brand-new camera would be unreachable. `openipc-wifi-ap`
  (upstream) serves a setup AP (`OpenIPC_<last4mac>`, 192.168.42.1) for
  900 s per power-up while the camera is unclaimed — root password still
  empty; once the camera is claimed the AP stays for a short grace period and
  goes away, whether or not it has joined a network. It rides on
  wpa_supplicant's built-in AP mode (`select WPA_SUPPLICANT_AP_SUPPORT`) and
  BusyBox udhcpd, both already in the family image's toolchain reach.
- **The camera answers to `openipc`.** The overlay pins `/etc/hostname` to
  `openipc` and freezes it with an empty `/etc/hostname.auto`, so
  `S31hostname` never renames it to `<soc>-<sensor>` — which for this camera
  would actually never fire (`sensor` stays out of the U-Boot env anyway),
  but pinning it keeps the name independent of that accident. `mdnsd`
  (upstream) advertises the A record, so the camera is found as
  `openipc.local`. The shared name is by design, not an oversight: the
  naming mechanism (`S31hostname`, OpenIPC/firmware,
  `general/overlay/etc/init.d/S31hostname`) has no per-unit source — it
  derives the name from the U-Boot env (`soc`, `sensor`) or keeps the build
  default, and `/etc/hostname.auto` is only a freeze marker whose content
  is never read (`[ -f "$MARK" ]`). The MAC for an `openipc-<last4mac>`
  suffix sits on wlan0, which on this board exists only after the S36
  Wi-Fi rail and the USB driver bind; a profile-local script racing mdnsd
  (S50) for it would be a second naming authority on a boot-time race, so
  the supported route is an upstream hook in `S31hostname`. Until then two
  cameras on one LAN share the name (as every OpenIPC camera without a
  `sensor` in the env does) and differ by address and by the onboarding
  SSID (`OpenIPC_<last4mac>`).
- **Updates stay on this profile** (`fw_setenv upgrade` in `customizer.sh`):
  the family image has the EVB devicetree and would undo both of the above.

The part is an ImageDesign MIS5001 (it reports MIS4001's chip id, hence the
names in the port — OpenIPC/firmware#3147). The driver and the tuning are in
the image now, but the video is not done: the 2-D picture still comes out
row-flat (OpenIPC/firmware#3185). `open_sensor_mis4001.ko`, an open MIS4001
driver in the anyka-opensdk-ak3918av100 package, ships with the family
image, and this profile adds the two pieces that stay board-specific — the
factory ISP tuning (`/etc/sensor/isp_mis4001_mipi_2lane_av100.conf`) with
one manual white-balance record on top (`wb_type=0`, `r/g/b=2048/256/128` at
`0x1405C`; the factory WB leaves the picture visibly blue under OpenIPC,
the rest of the blob is untouched, md5 `6722247a…` → `17bf9b3d…`), and the
verified module options (`/etc/modprobe.d/mis4001.conf`, `mode=1 lane_mbps=675`;
`load_anyka` passes `check_id=1` itself, and the reset GPIO comes from the
device tree). The excludes list still prunes every sensor driver and ISP
conf the family image carries for the other sensors: none of them can bind
this chip.

[logo]: https://openipc.org/assets/openipc-logo-black.svg
