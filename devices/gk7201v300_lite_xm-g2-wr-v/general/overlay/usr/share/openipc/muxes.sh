#!/bin/sh
#
# XM G2-WR-V pads, run by S30customizer at every boot, before S71spilcd and
# S96mx2208a. The stock firmware muxes these at run time (XmDemux), so
# nothing earlier has done it.
#
# Written whole, as the vendor's XMSERVICES_MGR.json "Gpios2Env" lists them
# (function select in bits 3:0, drive strength above):
#   0x112c006c 0x1a07  GPIO6_6 pad -> SPI0_SDO       LCD
#   0x112c0068 0x1007  GPIO6_7 pad -> SPI0_CSN       LCD ("cs": 67)
#   0x112c0074 0x1067  GPIO6_4 pad -> SPI0_SCLK      LCD
#   0x112c0070 0x1000  GPIO6_5     -> gpio53, D/C    LCD ("rs": 65)
#   0x120c0010 0x1e02  GPIO1_4     -> gpio12, TE     LCD ("te": 14)
#   0x120c0018 0x1d02  GPIO1_6     -> gpio14, reset  LCD ("rst": 16)
#   0x112c0050 0x1000  GPIO8_6     -> gpio70, SD card power   ("SdPowerPin", on low)
#
# Function only, from the vendor's XmDemux pad table and its JSON:
#   0x120c0020 4  GPIO2_0 pad -> PWM3, LCD backlight ("pwmNo": -3)
#   0x112c003c 0  GPIO6_3     -> gpio51, MX2208A clock   (XmMotor gpio_pin)
#   0x112c0040 0  GPIO5_0     -> gpio40, MX2208A data
#   0x120c001c 2  GPIO1_7     -> gpio15, MX2208A latch
#   0x120c0014 2  GPIO1_5     -> gpio13, IR LEDs         ("IRCtrlGpio")
#   0x112c0038 0  GPIO6_2     -> gpio50, light sensor    ("IRStatusGpio")
#   0x100c0010 0  GPIO0_4     -> gpio4, white light      (PWM1's pad, "UsePWMNo": 1;
#                                switched as a GPIO, the kernel has no PWM)
#   0x112c0054 0  GPIO8_4     -> gpio68, speaker amp     ("AudioPowerCtrlGpio")
#   0x120c0000 0  GPIO1_0     -> gpio8, Wi-Fi power      ("PowerGpio")
#   0x100c0008 0  GPIO0_0     -> gpio0, reset button     (FrontBoard "ResetGpio";
#                                UPDATE_MODE is function 1)
#
# The panel table: /etc/lcd_cfg.json links to the NV3030B one the unit this
# was taken from carries. Units ship their own in the stock firmware's
# /mnt/mtd/Log/lcd_cfg.json; if the screen stays white, replace the link
# with that file (rm it first, then copy).

fn() {
	v=$(devmem "$1" 32)
	devmem "$1" 32 $(( (v & ~0xf) | $2 ))
}

devmem 0x112c006c 32 0x1a07
devmem 0x112c0068 32 0x1007
devmem 0x112c0074 32 0x1067
devmem 0x112c0070 32 0x1000
devmem 0x120c0010 32 0x1e02
devmem 0x120c0018 32 0x1d02
devmem 0x112c0050 32 0x1000

fn 0x120c0020 4
fn 0x112c003c 0
fn 0x112c0040 0
fn 0x120c001c 2
fn 0x120c0014 2
fn 0x112c0038 0
fn 0x100c0010 0
fn 0x112c0054 0
fn 0x120c0000 0
fn 0x100c0008 0

# The SD slot is powered from gpio70, active low ("SdActiveLevel": 0)
[ -d /sys/class/gpio/gpio70 ] || echo 70 >/sys/class/gpio/export
echo low >/sys/class/gpio/gpio70/direction
