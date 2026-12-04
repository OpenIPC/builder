![OpenIPC logo][logo]

## OpenIPC Builder
_Experimental system for building OpenIPC firmware for known devices_


### Release notes for the device

Tuya / Smart Life indoor pan/tilt camera on board F1602-D2: FH8852V200, MIS4001 4 MP MIPI sensor, 8 MB NOR, RTL8733BU USB Wi-Fi. Device page: [device-tuya-f1602-d2-fh8852v200](https://github.com/OpenIPC/wiki/blob/master/en/device-tuya-f1602-d2-fh8852v200.md).

#### MIS4001 sensor library and tuning

Built from source in [OpenIPC/openfullhan](https://github.com/OpenIPC/openfullhan)
(`libraries/sensor/fh8852v200/imagedesign_mis4001`), through the firmware's
`fullhan-opensdk` package, which installs `/usr/lib/sensors/libmis4001_mipi.so`
and the `/etc/sensors/mis4001_mipi*_attr.hex` tuning. It replaces the library
this profile used to carry from the stock firmware (OpenIPC/firmware#3027),
keeping its register values; its README has where they came from, the tuning
measurements, and what changed:

- `image.flip` and `image.mirror` now give the right colours when switched live
  too (OpenIPC/majestic#416). The stock library could leave a magenta picture
  until the next switch.
- The Bayer table is the one measured on this camera (OpenIPC/builder#292):
  all four orientations are right from a fresh start. The profile sets both
  off, for the camera standing upright. Hung upside down it needs both on (this
  SoC can't rotate), and the pan/tilt directions in `/etc/gpiostep.conf`
  swapped, as its comments say.


[logo]: https://openipc.org/assets/openipc-logo-black.svg
