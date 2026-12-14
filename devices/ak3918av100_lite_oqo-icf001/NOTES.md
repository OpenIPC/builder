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
  EVB drives as mmc2's SDIO card power; with mmc2 disabled nothing raises it,
  and it cannot be a gpio-hog (the pinctrl registers its gpiochip before its
  pinctrl device, so a request made at chip registration fails). The board's
  `rtl8733bu-oqo-icf001` arm of `/etc/wireless/usb` (OpenIPC/firmware) raises
  the rail from userspace and loads the driver, as the stock firmware does;
  `customizer.sh` points `wlandev` at it, so S40network runs it. The rail
  does not have to be up before the `ak_hcd` USB host probes: that host is
  in `/etc/modules`, so S35modules brings it up first, and the camera raises
  the rail one script later today (its S36wifipower) with Wi-Fi coming up --
  the host picks the dongle up as a hot-plug, its connect event seen seconds
  after the hub is registered, and the arm waits for wlan0 before
  S40network's MAC and ifup.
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
  `<soc>-<sensor>` once the U-Boot env carries both `soc` and `sensor`, the
  build default `openipc-ak3918av100` (`BR2_TARGET_GENERIC_HOSTNAME` in
  `general/openipc.fragment`) before that — and keeps `/etc/hosts` in sync
  without overwriting a name the user has set. `mdnsd` (upstream) advertises
  the A record, so the camera is found as `<name>.local`: on this camera
  `ak3918av100-mis4001.local` once `sensor` is in the env, and the build
  default `openipc-ak3918av100.local` until then. The current name is always
  in `/etc/hostname`.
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
