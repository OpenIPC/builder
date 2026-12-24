![OpenIPC logo][logo]

## OpenIPC Builder
_Experimental system for building OpenIPC firmware for known devices_


### Release notes for the device

Pan/tilt camera on board `JRS_P08GM1SXN_MB0825` (silkscreen, 2016-09-03); the retail model is not known. Stock software is Gwell's, with cloud access. GM8135S, 64 MB RAM, SC1045 1280x720, 8 MB SPI NOR, MT7601UN on USB, IP101GR Ethernet, 8002B speaker amplifier, microSD. Everything here comes from one unit: compare the silkscreen, the sensor and the U-Boot prompt (`Gwelltimes#`) with yours first.

#### Serial console

J5, next to the SoC, 115200 8N1, 3.3 V. Do not connect VCC.

| Pin | Signal |
|---|---|
| 1 (square pad) | camera TX |
| 2 | GND |
| 3 | camera RX |

With the adapter's GND connected, the camera does not come out of reset, a warm `reboot` included. The TX pin is also a boot strap (low at reset: SPI flash, high: parallel NAND), and the adapter probably holds it high. Unplug the adapter's GND, power-cycle or reboot, and plug GND back at once.

#### GPIO map

GPIO number = bank * 32 + bit; data registers `0x91000004` (bank 0) and `0x91900004` (bank 1).

| Function | GPIO | Notes |
|---|---|---|
| Sensor power-down | 16 | high = off, and it floats high |
| Pan motor | 28 29 30 31 | through a ULN2803 |
| Tilt motor | 52 53 54 57 | through a ULN2803; the pads need their mux bits cleared (`S97ptzhead`) |
| Reset button | 51 | low while pressed |
| IR-cut | 60 | held at a level, low = day, high = night |
| IR LEDs | - | switched by the board's own light sensor |
| Light sensor | SAR ADC | two levels: 0 in bright light, about 180 otherwise |

#### Flashing

**This can brick the camera, and recovery with an external programmer has not been tried on this board.** Read the whole flash twice and compare the copies before anything else.

- **Keep the vendor U-Boot.** OpenIPC's GM8135 U-Boot image has a different first-stage loader (DDR and flash clock settings) and has never run on this board. Never write below `0x50000`.
- **Do not run `saveenv` on the stock firmware.** The environment sector, `0x50000`-`0x60000`, is in the middle of the stock kernel.
- `firmware.bin` goes to `0x60000`. Fill the rest of the chip with `0xFF`, or old JFFS2 data is mounted as settings.
- The vendor U-Boot's built-in settings cannot boot OpenIPC. After writing the image, and before its first boot, set these at `Gwelltimes#`, compare them with `printenv` (the console drops characters), then `saveenv`. Do not set `bootargs`, it overrides `cmd1`:

```
setenv lm sf read 0x02000000 0x60000 0x1f0000
setenv cmd1 mem=64M gmmem=30M console=ttyS0,115200 user_debug=31 init=/init
```

- `customizer.sh` writes to that environment on the first boot. If it was not saved before that boot, save it, then `rm /etc/custom.ok` and reboot. If the environment is ever lost, set the two variables again over serial.

#### What does not work

- **The picture is mirrored.** majestic's `image.mirror` does nothing on this SoC, and the sensor's own mirror gives a purple line and noise. The capture unit can flip it: `pif_set_cap_flip(0, 2)` of `libgm.so`, called after `gm_apply()`, gives a clean picture on this camera. That call belongs in majestic.
- **Audio.** The microphone and the speaker work through gmlib, but majestic does not use them on this SoC (OpenIPC/firmware#3348).
- **Automatic day/night** is off, see `customizer.sh`.


[logo]: https://openipc.org/assets/openipc-logo-black.svg
