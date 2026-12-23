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
  (OpenIPC/linux#427), selected by the one-line kernel config fragment
  `CONFIG_AK_OPENIPC_DTB="ak3918av100-oqo-icf001"`: microSD card detect on
  GPIO 4 (the EVB uses GPIO 9), no inverted slot power, no SDIO host, no
  Ethernet PHY, sensor reset on GPIO 23, MIPI lanes 0 1 4 2 3 5.
- **Wi-Fi power rail** — GPIO 98 (the EVB's mmc2 SDIO card power); with
  mmc2 disabled nothing raises it, and it can't be a gpio-hog. The board's
  `rtl8733bu-oqo-icf001` arm of `/etc/wireless/usb` raises the rail, loads
  the driver and waits for wlan0; `customizer.sh` sets `wlandev` to it.
  `ak_hcd` comes from `/etc/modules`; the dongle enumerates as a hot-plug.
- **Onboarding** — `openipc-wifi-ap` setup AP (`OpenIPC_<last4mac>`,
  192.168.42.1), 900 s per power-up while the camera is unclaimed.
- **Status LEDs** — red on GPIO 2, blue on GPIO 3, both active-high (the
  vendor U-Boot drives the same pair as `red_led`/`blue_led`; the mapping is
  confirmed on hardware by eye). The board DTS describes them as standard
  `gpio-leds` — the EVB's vendor `leds` node stays disabled, the OpenIPC
  kernel has no driver for that binding — and the kernel fragment enables
  `CONFIG_LEDS_GPIO` with the heartbeat trigger. `S99oqo-leds` in the overlay
  takes the pair over once it runs: blue heartbeat while `wlan0` does not
  exist (boot), red slow blink with no radio, blue fast blink while waiting
  for DHCP, blue solid online, red/blue alternating in the onboarding setup
  AP (192.168.42.x).
- **Hostname** — not pinned: `customizer.sh` sets `sensor=mis4001` and the
  loader env has `soc=ak3918av100`, so `S31hostname` names the camera
  `ak3918av100-mis4001`. mDNS comes from majestic (`<name>.local` and
  `openipc.local`).
- **Night mode** — the image ships no `majestic.yaml`; `customizer.sh` sets
  the IR-cut pins 58/66 and the IR LED on GPIO 10 with `cli -s`. Automatic
  day/night stays off on purpose: `nightMode.lightMonitor` keeps its default
  `false`; day/night is switched manually through the WebUI/API.
- **Sensor and tuning** — `open_sensor_mis4001` with the factory ISP conf
  `/etc/sensor/isp_mis4001_mipi_2lane_av100.conf` plus one measured 10-byte
  WB override (the factory tuning gives a blue cast); module options in
  `/etc/modprobe.d/mis4001.conf` (`mode=1 lane_mbps=675`). Sensor drivers
  and ISP tunings of the other chips are excluded from the image.
- **Updates** stay on this profile — `customizer.sh` sets `upgrade` to
  `ak3918av100_lite_oqo-icf001-nor.tgz`; `sysupgrade` resolves the published
  `-nor-split.tgz` beside it.

#### Verified on hardware

Boot, microSD, Wi-Fi 2.4/5 GHz, WebUI and onboarding; 1080p and 1440p
main; 1080p + sub + JPEG. The red/blue LED wiring (both blink through the
GPIO sysfs).

#### TODO

- Video: the 2-D picture is still row-flat — OpenIPC/firmware#3185.
- 5 GHz access points set to 802.11ac-only need the VHT change from
  OpenIPC/realtek-wlan#11.
- Speaker audibility by ear: the microphone path works, the speaker path is
  initialized, but nobody has listened to it yet; an amplifier enable GPIO may
  still need `audio.speakerPin`.
- OSD text on screen: fonts are installed and `osd.enabled` is set, but the
  rendered OSD has not been checked.
- Reset button held actions: press readout on GPIO 5 works, but the 5 s reboot
  and 15 s factory-reset holds have not been exercised.
- IR-cut direction and IR LED at night: pins 58/66 produce the filter click
  on a day/night switch (58/67 does not); majestic pulses 58 for night and 66
  for day and drives GPIO 10 as the backlight, but the filter direction and
  the IR lamp have not been confirmed visually yet. Measured remotely
  (1080p JPEG luma): neither the 58/66 filter pulses nor GPIO 10/65/68 held
  high change the picture in either filter position, so the check needs eyes
  on the camera — the day/night luma step itself comes from the night-mode
  pipeline, not from the filter.
- LED state script: `S99oqo-leds` is syntax- and logic-tested against a mock
  sysfs/ip only; the real `/sys/class/leds/{red,blue}` path needs the next
  image build (the current test image kernel has no leds-gpio).

[logo]: https://raw.githubusercontent.com/OpenIPC/.github/refs/heads/main/assets/openipc-logo-black.svg
