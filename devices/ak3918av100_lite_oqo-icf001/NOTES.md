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
  (upstream) serves a setup AP (`OpenIPC_<last4mac>`, 192.168.42.1) for 15
  minutes on unclaimed cameras — empty root password, no `wlanssid` — and
  returns after a power cycle until the STA has connected once. It rides on
  wpa_supplicant's built-in AP mode (`select WPA_SUPPLICANT_AP_SUPPORT`) and
  BusyBox udhcpd, both already in the family image's toolchain reach.
- **The camera answers to `openipc`.** The overlay pins `/etc/hostname` to
  `openipc` and freezes it with an empty `/etc/hostname.auto`, so
  `S31hostname` never renames it to `<soc>-<sensor>` — which for this camera
  would actually never fire (the sensor is not detected, so `sensor` never
  reaches the U-Boot env), but pinning it keeps the name independent of that
  accident. `mdnsd` (upstream) advertises the A record, so the camera is
  found as `openipc.local`.
- **Updates stay on this profile** (`fw_setenv upgrade` in `customizer.sh`):
  the family image has the EVB devicetree and would undo both of the above.

What the family image also cannot do for this camera yet: the sensor and its
tuning are not in the tree. The part is an ImageDesign MIS5001 (it reports
MIS4001's chip id, hence the names in the port — OpenIPC/firmware#3147), and
the verified boots ran `sensor_mis4001.ko` (the public GPL MIS4001 driver,
`mode=1 lane_mbps=675 reset_gpio=23`) with the factory ISP conf
(`isp_mis4001_mipi_2lane_av100.conf`) installed by hand. Until a driver and a
conf land — the opensdk package's `open_sensor_*` route is the natural home
for the driver, `/etc/sensor/` for the conf — a clean image of this profile
boots, mounts, and has Wi-Fi, but no video. The excludes list prunes every
sensor driver and ISP conf the family image does carry: none of them can bind
this chip.

The row-flat picture this sensor produces under OpenIPC is tracked in
OpenIPC/firmware#3185 and is not addressed here.

[logo]: https://openipc.org/assets/openipc-logo-black.svg
