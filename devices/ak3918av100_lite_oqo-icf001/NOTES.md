![OpenIPC logo][logo]

## OpenIPC Builder
_Experimental system for building OpenIPC firmware for known devices_


### Release notes for the device

**oQo ICF001** — AnyCloud39AV100 / AK3918AV100N, ImageDesign MIS5001
(reports MIS4001's chip id, hence the mis4001 names; OpenIPC/firmware#3147)
on 2-lane MIPI RAW10, RTL8733BU on USB, 64 MB RAM, 8 MB SPI NOR (XM25QH64C),
microSD on mmc1.

#### Board specifics

- **Devicetree** `arch/arm/boot/dts/ak3918av100-oqo-icf001.dts`
  (OpenIPC/linux#427), selected by the kernel config fragment line
  `CONFIG_AK_OPENIPC_DTB="ak3918av100-oqo-icf001"`: microSD card detect on
  GPIO 4 (the EVB uses GPIO 9), no inverted slot power, no SDIO host, no
  Ethernet PHY, sensor reset on GPIO 23, MIPI lanes 0 1 4 2 3 5.
- **Wi-Fi power rail** — GPIO 98 (the EVB's mmc2 SDIO card power); with
  mmc2 disabled nothing raises it, and it can't be a gpio-hog. The board's
  `rtl8733bu-oqo-icf001` arm of `/etc/wireless/usb` raises the rail, loads
  the driver and waits for wlan0; `customizer.sh` sets `wlandev` to it.
  `ak_hcd` comes from `/etc/modules`; the dongle enumerates as a hot-plug.
  `/etc/wireless/adapters` declares `rtl8733bu-oqo-icf001` as this board's
  only adapter, so the Network page does not offer the generic arm (no pad)
  or the cellular arms (OpenIPC/majestic-webui#817).
- **Onboarding** — `openipc-wifi-ap` setup AP (`OpenIPC_<last4mac>`,
  192.168.42.1), 900 s per power-up while the camera is unclaimed.
- **Status LEDs** — red on GPIO 2, blue on GPIO 3, both active-high (the
  vendor U-Boot drives the same pair as `red_led`/`blue_led`; the mapping is
  confirmed on hardware by eye). The board DTS describes them as standard
  `gpio-leds` — the EVB's vendor `leds` node stays disabled, the OpenIPC
  kernel has no driver for that binding — and the kernel fragment enables
  `CONFIG_LEDS_GPIO` with the heartbeat trigger. `S99oqo-leds` in the overlay
  checks the state once a second and takes the pair over at its first real
  state (both triggers go to `none`, afterwards only brightness changes):
  blue heartbeat while `wlan0` does not exist and uptime is under 30 s
  (boot; the driver may still be loading), red slow blink — 4 s period,
  2 s on / 2 s off — when there is no carrier (not associated: wrong
  credentials, the onboarding AP has expired, no radio; or `wlan0` is gone
  after the grace period), blue blink — 2 s period — when associated but
  still waiting for DHCP, blue solid once `wlan0` has an IPv4 address, and
  red/blue alternating every second while the onboarding setup AP is up,
  detected by `/var/run/wlanap/state` (whichever interface serves it —
  `wlan1` in concurrent mode — and removed by `S41wlanap` when the AP
  stops).
- **Hostname** — not pinned: `customizer.sh` sets `sensor=mis4001` and the
  loader env has `soc=ak3918av100`, so `S31hostname` names the camera
  `ak3918av100-mis4001`. mDNS comes from majestic (`<name>.local` and
  `openipc.local`).
- **Night mode** — the image ships no `majestic.yaml`; `customizer.sh` sets
  the IR-cut pins 58/66 and the IR LED on GPIO 65 with `cli -s`, and turns
  the automatic day/night on. The board has no photoresistor, so majestic
  reads the scene from the sensor's own AE gain: night when the gain asks
  for 4x or more (`autoNightGain 4`), day again when it drops to 2x
  (`autoDayGain 2`), checked every 5 s (`monitorDelay 5`). Manual switching
  through the WebUI / `/night/toggle` stays available. The four automatic
  values live twice on purpose: the customizer writes them on a fresh
  install, and `S31oqo-nightmode` in the overlay applies the same bundle
  once to a camera upgraded from the manual-only image — an upgrade keeps
  the settings overlay and its `/etc/custom.ok`, so the customizer never
  runs again there. The migration only fills keys the camera does not
  have yet and marks itself done with `/etc/.oqo-nightmode-v1`: a
  `lightMonitor` that already reads anything — `true` or `false`, the key
  exists only where somebody wrote it — means night mode is the
  operator's and nothing is touched (the marker is still stamped, so the
  check does not repeat on every boot), and an owner-set
  `monitorDelay`/`autoNightGain`/`autoDayGain` survives. A boot that
  fails part-way leaves the marker unwritten and the next boot fills in
  only the keys still missing; the `lightMonitor true` switch goes last.
- **Sensor and tuning** — `open_sensor_mis4001` with the vendor ISP conf
  `/etc/sensor/isp_mis4001_mipi_2lane_av100.conf` shipped unchanged (the
  vendor auto-white-balance record, md5 `6722247a…`); module options in
  `/etc/modprobe.d/mis4001.conf` (`mode=1 lane_mbps=675`). Sensor drivers
  and ISP tunings of the other chips are excluded from the image. The
  10-byte manual WB record this profile carried before (`wb_type=0`, gains
  2048/256/128 at `+0x1405C`) was a static calibration for the cold light it
  was measured in on 2026-12-08 and turned the picture orange under warm
  light (R/G 5.23, B/G 0.23); the vendor auto-WB record gives a picture
  much closer to neutral under that warm light (R/G 1.39, B/G 0.90 — a
  slight warm tint remains; 2026-12-25, OpenIPC/firmware#3185). Colour
  across illuminants is not settled yet: the same vendor conf looked blue
  under the colder December light — a 2026-12-08 measurement, taken before
  the driver fixes in OpenIPC/firmware#3242, i.e. on the picture as it was
  before them — so it needs re-measuring (and possibly retuning) on the
  current picture when the lighting changes.
- **Updates** stay on this profile — `customizer.sh` sets `upgrade` to
  `ak3918av100_lite_oqo-icf001-nor.tgz`; `sysupgrade` resolves the published
  `-nor-split.tgz` beside it.

#### Verified on hardware

Boot, microSD, Wi-Fi 2.4/5 GHz, WebUI and onboarding; 1080p and 1440p
main; 1080p + sub + JPEG. The red/blue LED wiring (both blink through the
GPIO sysfs).

Night mode: the IR-cut filter clicks and moves the right way on pins 58/66 —
with majestic's night position the reflection seen on the lens in day
disappears (filter out of the optical path), and it comes back for day. The IR
LED is on GPIO 65 (confirmed by eye; GPIO 10 and 68 held high do not light
it). The automatic day/night switch is verified in the dark (2026-12-25):
night in ~18 s of arming with the IR LED up, and no flapping — majestic
refuses the day return while the camera's own IR lamp is what lights the
scene ("day refused: with the lamp down the gain is 15972 — the lamp was the
daylight").

Speaker: the amplifier enable is GPIO 37, active low; with `audio.speakerPin
37` and `audio.speakerPinInvert true` a tone sent to `/play_audio` is audible
at the default volume and gain (confirmed by ear).

#### TODO

- Video: the 2-D picture is still row-flat — OpenIPC/firmware#3185.
- 5 GHz access points set to 802.11ac-only need the VHT change from
  OpenIPC/realtek-wlan#11.
- OSD text on screen: fonts are installed and `osd.enabled` is set, but the
  rendered OSD has not been checked.
- Reset button held actions: press readout on GPIO 5 works, but the 5 s reboot
  and 15 s factory-reset holds have not been exercised.
- LED state script: `S99oqo-leds` is syntax- and logic-tested against a mock
  sysfs/ip only; the real `/sys/class/leds/{red,blue}` path needs the next
  image build (the current test image kernel has no leds-gpio).
- Night-mode migration: `S31oqo-nightmode` is mock-tested (69 assertions:
  upgraded/fresh/false-preserved/operator-preserved/per-key-fill/failure-
  on-first-middle-and-last-write/read-only-marker/missing-cli paths; each
  bundle key is written only while its own read is empty and the switch
  goes last, so an interrupted boot fills in the rest instead of
  half-applying); the real path — an upgrade that keeps the overlay, then
  one boot — has not been run on the camera yet.

[logo]: https://raw.githubusercontent.com/OpenIPC/.github/refs/heads/main/assets/openipc-logo-black.svg
