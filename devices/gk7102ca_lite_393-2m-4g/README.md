# 393-2M-4G — Goke GK7102C-A

Outdoor pan/tilt camera: dual light (IR + white LEDs), two antennas, SIM slot,
Ethernet on an RJ45 pigtail.

| | |
|---|---|
| SoC | Goke GK7102C-A (ARM1176), 64 MiB RAM |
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

The Wi-Fi module has its own **u.FL connector, but nothing is plugged into it**:
both case antennas are connected to the 4G module, so Wi-Fi is weak. The
antenna cables have slack coiled under the SIM module, so one can be moved to
the RTL8188FU's u.FL. That should improve reception noticeably (the wideband
LTE antennas cover 2.4 GHz as well), but it has not been measured on this board
yet — check `iwconfig wlan0` and `wpa_cli signal_poll` before and after, and
move the cable back if it does not help. `wlandev` is set to
`rtl8188fu-generic` on first boot; change the network with
`fw_setenv wlanssid` / `fw_setenv wlanpass` and reboot.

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
mode, so the WebUI owns it instead of motion detection.

## Status

Verified on hardware: 1080p15 video, sensor binding, Wi-Fi and Ethernet,
PTZ through both the WebUI pad and `/ptz`, IR-cut/LEDs, `sysupgrade`.
Not verified: the 4G link and audio (the SoC's majestic build has no audio
backend yet).
