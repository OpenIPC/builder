![OpenIPC logo][logo]

## OpenIPC Builder
_Experimental system for building OpenIPC firmware for known devices_


### Release notes for the device

**oQo ICF001**: AnyCloud39AV100 / AK3918AV100N with an ImageDesign MIS5001
sensor. The board has RTL8733BU Wi-Fi on USB. It also has 64 MB RAM, 8 MB SPI
NOR (XM25QH64C) and a microSD slot on mmc1. The sensor reports the MIS4001 chip
id. The driver and the tuning therefore carry the mis4001 names
(OpenIPC/firmware#3147). The sensor runs on 2-lane MIPI RAW10.

#### Board specifics

- **Devicetree**: `arch/arm/boot/dts/ak3918av100-oqo-icf001.dts`
  (OpenIPC/linux#427). The kernel config fragment selects it with
  `CONFIG_AK_OPENIPC_DTB="ak3918av100-oqo-icf001"`. It moves the microSD card
  detect to GPIO 4 (the EVB uses GPIO 9). It sets no inverted slot power, no
  SDIO host and no Ethernet PHY. The sensor reset pin is GPIO 23. The MIPI
  lanes are 0 1 4 2 3 5.
- **Wi-Fi power rail**: GPIO 98. On the EVB this pin is the mmc2 SDIO card
  power. This board has no SDIO device, so nothing else raises the rail, and
  the pin cannot be a gpio-hog. The `rtl8733bu-oqo-icf001` arm of
  `/etc/wireless/usb` raises the rail, loads the driver and waits for wlan0.
  `customizer.sh` sets `wlandev` to that arm. `ak_hcd` comes from
  `/etc/modules`, and the dongle enumerates as a hot-plug.
  `/etc/wireless/adapters` declares `rtl8733bu-oqo-icf001` as the only
  adapter of this board. The Network page therefore hides the generic arm
  (it does not raise GPIO 98) and the cellular arms
  (OpenIPC/majestic-webui#817).
- **Onboarding**: the `openipc-wifi-ap` setup AP (`OpenIPC_<last4mac>`,
  192.168.42.1) runs 900 s per power-up while the camera is unclaimed.
- **Status LEDs**: red on GPIO 2, blue on GPIO 3, both active-high. The
  vendor U-Boot drives the same pair as `red_led`/`blue_led`. The mapping is
  confirmed on hardware by eye. The board DTS describes the pair as
  standard `gpio-leds`. The EVB's vendor `leds` node stays disabled, because
  the OpenIPC kernel has no driver for that binding. The kernel fragment
  enables `CONFIG_LEDS_GPIO` with the heartbeat trigger. `S99oqo-leds` in the
  overlay checks the state once per second. It takes the pair over at its
  first real state. Both triggers go to `none`, and afterwards the script
  changes only brightness.
  - Blue heartbeat: `wlan0` does not exist and uptime is under 30 s. This
    state covers boot, while the driver may still load.
  - Red slow blink, 4 s period, 2 s on / 2 s off: there is no carrier. No
    carrier means no association or a missing `wlan0` after the grace
    period. The usual causes are wrong credentials, an expired onboarding AP
    or no radio.
  - Blue blink, 2 s period: the camera is associated but waits for DHCP.
  - Blue solid: `wlan0` has an IPv4 address.
  - Red and blue alternate every second while the onboarding setup AP is up.
    The script detects the AP by `/var/run/wlanap/state`. Any interface can
    serve the AP (`wlan1` in concurrent mode), and `S41wlanap` removes the
    file when the AP stops.
- **Hostname**: not pinned. `customizer.sh` sets `sensor=mis4001`, and the
  loader env has `soc=ak3918av100`. `S31hostname` therefore names the camera
  `ak3918av100-mis4001`. Majestic serves mDNS as `<name>.local` and
  `openipc.local`.
- **Night mode**: the image ships no `majestic.yaml`. `customizer.sh` sets
  the IR-cut filter pins 58/66 and the IR LED on GPIO 65 (`backlightPin 65`)
  with `cli -s`. It also turns the automatic day/night on. The board has no
  photoresistor, so majestic reads the scene from the sensor's own AE gain.
  The camera enters night mode when the gain asks for 4x or more
  (`autoNightGain 4`). It returns to day when the gain drops to 2x
  (`autoDayGain 2`). `lightMonitor true` enables the check, and
  `monitorDelay 5` sets it to every 5 s. The manual override through the
  WebUI or `/night/toggle` stays available.
- **Sensor and tuning**: `open_sensor_mis4001` with the vendor ISP config
  `/etc/sensor/isp_mis4001_mipi_2lane_av100.conf`, shipped unchanged. That
  config carries the vendor auto-WB record (md5
  `6722247a5ae054e5803fdf5450f36ac3`). Module options live in
  `/etc/modprobe.d/mis4001.conf` (`mode=1 lane_mbps=675`). Drivers and ISP
  tunings of the other chips are excluded from the image.

  The profile earlier carried a 10-byte manual WB record at `+0x1405C`
  (`wb_type=0`, gains 2048/256/128). That record was a static calibration,
  measured in the cold light of 2026-12-08. Under warm light it turned the
  picture orange (R/G 5.23, B/G 0.23). The vendor auto-WB record differs
  from it only in those 10 bytes: `wb_type=1` and gains 450/256/460. With
  the auto-WB record the picture under the same warm light is much closer
  to neutral: R/G 1.39, B/G 0.90, with a slight warm tint (2026-12-25,
  OpenIPC/firmware#3185).

  Colour across different illuminants is not settled yet. The same vendor
  ISP config looked blue under the colder December light. That 2026-12-08
  measurement came before the driver fixes in OpenIPC/firmware#3242, so it
  describes the picture without them. The auto-WB behaviour needs a new
  measurement on the current picture when the lighting changes. It may also
  need per-scene tuning.
- **Updates** stay on this profile. `customizer.sh` sets `upgrade` to
  `ak3918av100_lite_oqo-icf001-nor.tgz`, and `sysupgrade` resolves the
  published `-nor-split.tgz` beside it.

#### Verified on hardware

Boot, microSD, Wi-Fi 2.4 and 5 GHz, WebUI and onboarding. Video modes: 1080p
and 1440p main, and 1080p + sub + JPEG. The 2-D picture is fixed
(OpenIPC/firmware#3242; OpenIPC/firmware#3185 closed). OSD text renders on
the main and sub streams and in `/image.jpg`; the on/off toggle was checked.
The real LED path works: `S99oqo-leds` sets both triggers to `none` and
shows solid blue with an IPv4 address on `wlan0` (2027-01-02).

Night mode: the IR-cut filter clicks, and it moves the right way on pins
58/66. In night mode the reflection on the lens disappears, because the
filter leaves the optical path. The reflection comes back for day. The IR
LED is on GPIO 65 (confirmed by eye). GPIO 10 and 68 held high do not light
it. The automatic day/night switch is verified in the dark on 2026-12-25.
Night comes in about 18 s of arming with the IR LED up, and there is no
flapping. Majestic refuses the day return while the camera's own IR lamp
lights the scene. The log message is: "day refused: with the lamp down the
gain is 15972 — the lamp was the daylight". The day return works with the
lamp down: "day confirmed with the lamp down: gain 1088" (2026-12-29,
default `autoDayGain 2`).

Speaker: the amplifier enable is GPIO 37, active low. With
`audio.speakerPin 37` and `audio.speakerPinInvert true`, a tone sent to
`/play_audio` is audible at the default volume and gain (confirmed by ear).

Reset button: GPIO 5 reads presses. A 5 to 15 s hold reboots the camera. This
was verified on 2027-01-02. The overlay stays intact.

#### TODO

- 5 GHz access points set to 802.11ac-only need the VHT change from
  OpenIPC/realtek-wlan#11.
- Reset button factory-reset hold: the 15 s hold has not been exercised.

[logo]: https://raw.githubusercontent.com/OpenIPC/.github/refs/heads/main/assets/openipc-logo-black.svg
