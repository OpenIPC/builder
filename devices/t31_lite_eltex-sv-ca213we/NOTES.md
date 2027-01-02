# Eltex SV-CA213-WE RTK

Ingenic T31X with 128 MiB of DDR2, FMSH FM25Q256I3 (JEDEC `a14019`, 32 MiB),
MIS4001 at I²C address `0x30`, Ethernet, RTL8188FU USB and microSD. Tested
hardware information comes from the RTK board revision 3v2 and the factory
boot log. [Board photos and factory log](https://openipc.org/cameras/boards/rostelecom-sv-ca213-we)

The kernel needs the FM25Q256I3 entry on its Ingenic T31 branch for the factory
32 KiB erase geometry. Use an Ingenic U-Boot build for T31X with the
FM25Q256I3 entry and 128 MiB DDR2. The board keeps the OpenIPC split NOR
layout at `0x50000`, with the 64 KiB U-Boot environment at `0x40000`.
The vendor memory split is `osmem=70M`, `rmem=58M@0x4600000`.

The GPIO and Majestic settings are based on Alexander B's work on this model.
The Wi-Fi module is powered by GPIO 9. Wired DHCP works before Wi-Fi
provisioning. OpenIPC's network service prefers Ethernet when both interfaces
are configured. Each camera keeps its own factory Ethernet and Wi-Fi MACs.
Set `ethaddr` and `wlanmac` in the OpenIPC environment when migrating.

The LDR is on Ingenic AUX ADC channel 0, with higher readings in daylight.
The default night and day thresholds are 40 and 150. Tune them in the camera's
installed lighting. The IR-cut actuator uses GPIOs 52/53 and the IR LEDs use
GPIO 49. The speaker enable is GPIO 14 and reset is GPIO 10, active-low.

The pan and tilt coil ordering is from the community profile. The WebUI uses
`gpio-motors`. Check both axes from a central position with short jogs. The
factory limit counts alone do not establish closed-loop positioning with this
backend.

For bring-up, check the detected flash and split partitions, both video
streams, microphone and audio playback, ADC-driven switching, both motor axes,
microSD and Ethernet/Wi-Fi handoff. Test a profile-to-profile sysupgrade with
settings preserved on the first unit before copying the setup to the others.
Compare the published OpenIPC ISP tuning with the factory tuning from your
own backup, if image quality is a concern.
