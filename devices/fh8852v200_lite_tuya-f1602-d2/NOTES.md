![OpenIPC logo][logo]

## OpenIPC Builder
_Experimental system for building OpenIPC firmware for known devices_


### Release notes for the device

Tuya / Smart Life indoor pan/tilt camera on board F1602-D2: FH8852V200, MIS4001 4 MP MIPI sensor, 8 MB NOR, RTL8733BU USB Wi-Fi. Device page: [device-tuya-f1602-d2-fh8852v200](https://github.com/OpenIPC/wiki/blob/master/en/device-tuya-f1602-d2-fh8852v200.md).

#### MIS4001 sensor library (binary, from the stock firmware)

`general/overlay/usr/lib/sensors/libmis4001_mipi.so` is the vendor's MIS4001 driver, not built from source. It ships as a binary until OpenIPC has a MIS4001 driver built from source to replace it (OpenIPC/firmware#3027).

- **Where it came from:** the stock firmware, version `8.37.200` (from the sticker on the microSD slot). The driver code was taken from the Tuya SDK application `dgiot` (platform "HC1702") and repackaged as the standard 31-slot `sensor_if` library that majestic loads, like the other libraries in `fullhan-osdrv-fh8852v200`.
- **One fix in it: the mirror/flip Bayer table.** sensor_if slot 27 is indexed `mirror << 1 | flip` and holds four 32-bit values at file offset `0x6e08`. As extracted it was `(1, 2, 0, 3)`; it is patched to `(1, 2, 1, 0)`: normal 1, flip 2, mirror 1, mirror + flip 0. Each of the four was checked on this camera from a fresh majestic start, and every other value was tried for the normal and mirror entries: a wrong one gives a magenta picture, or with red and blue swapped a warm, sepia-like one. This camera hangs upside down and runs with `image.flip` and `image.mirror` both on (this SoC can't rotate).
- **Switching live:** majestic applies `image.flip` and `image.mirror` without restarting the pipeline, and that sometimes leaves the picture magenta even with the right table: the same switch works on one try and not the next. Switching again, or restarting majestic, brings the colours back.

#### MIS4001 tuning

`general/overlay/etc/sensors/mis4001_mipi_attr.hex` and `mis4001_mipi_night_attr.hex` are the OVOS05 tuning from `fullhan-osdrv-fh8852v200`, with changes measured on this camera. The stock MIS4001 tuning could not be recovered.

- **Black level** (`0x2bc`, 12 x u16): scaled to 50 %. The OVOS05 values are about 2x too high for this sensor and turned shadows green; checked on a ColorChecker shown on a monitor (dark greys neutral; 30 % goes magenta).
- **CCMs** (`0x238`, 4 x 24 bytes, 3x3 int13 with rows summing to 512): replaced by a gentle fitted matrix, `[[561, -76, 27], [-178, 721, -31], [-8, -26, 546]]`.
- **3D noise reduction:** the coefficient-index nibbles at `0x334` set to 0, and the strength curve at `0x33c` halved. This removes ghosting trails behind dark objects moving against a dark background.


[logo]: https://openipc.org/assets/openipc-logo-black.svg
