
![OpenIPC logo][logo]

## OpenIPC Builder
_Experimental system for building OpenIPC firmware for known devices_


### Release notes for the device

Wansview Q5 1080p with a MediaTek MT7601U radio. Units with an RTL8188FU use `t21_lite_wansview-q5-1080p` instead. The label on the camera says only `Model:Q5`, so tell them apart by the radio: `lsusb` shows `148f:7601` here, and the stock boot log has `STA Driver version-JEDI.MP1.mt7601u.v1.12`. Everything here comes from one unit.

Main board `25-0636JBU104`, `20190726`; IR LED board `25-0IPC001302`, `2018-11-15`. T21N, 64 MB RAM, OV2735B, 16 MB SPI NOR (XT25F128B), MT7601U on a soldered module.

#### Serial console

J10, at the curved edge of the main board, 115200 8N1, 3.3 V. Do not connect 3V3.

| Pin | Signal |
|---|---|
| 1 (square pad) | TX |
| 2 | GND |
| 3 | RX |
| 4 | 3V3 |

#### Pan/tilt

Up and down are swapped compared with `t21_lite_wansview-q5-1080p`, hence `ptz_invert tilt`. If they are the wrong way round on yours, clear it with `fw_setenv ptz_invert`.

#### Status LED

One two-colour LED, both colours active low: blue on GPIO 73, red on GPIO 72. `S39leds` shows red until `wlan0` is connected and has an address, then blue, and red again if the connection is lost. To keep it dark:

```
fw_setenv led_disabled 1
/etc/init.d/S39leds restart
```


[logo]: https://openipc.org/assets/openipc-logo-black.svg
