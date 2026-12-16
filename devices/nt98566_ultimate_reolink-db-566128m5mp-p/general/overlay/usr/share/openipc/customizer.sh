#!/bin/sh
#
# Reolink DB_566128M5MP_P (Video Doorbell PoE, D340P), on first boot
#
fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/nt98566_ultimate_reolink-db-566128m5mp-p-nand.tgz'
fw_setenv sensor os05a10

# The lens is sealed. The WebUI leaves its manual focus aid off the Live page.
fw_setenv lens fixed

# The sensor's 2592x1944 frame, cropped to 4:3 at 2560x1920
cli -s .video0.size 2560x1920
cli -s .video0.crop 16x12x2560x1920
cli -s .video1.enabled true
cli -s .video1.size 640x480

# The IR-cut filter is a latching coil on S_GPIO 2 and 3. A pulse on S_GPIO 3
# puts the filter in front of the sensor, a pulse on S_GPIO 2 takes it away.
cli -s .nightMode.irCutPin1 66
cli -s .nightMode.irCutPin2 67

# The IR LEDs are on DSI_GPIO 10 and light while it is high.
cli -s .nightMode.lightMonitor true
cli -s .nightMode.backlightPin 234

# The microphones reach the SoC over I2S from the TH14, which clocks the bus
# at 16 kHz. The speaker amplifier is enabled by D_GPIO 6, high for on.
cli -s .audio.enabled true
cli -s .audio.srate 16000
cli -s .audio.inputSource i2s
cli -s .audio.volume 100
cli -s .audio.outputEnabled true
cli -s .audio.outputVolume 90
cli -s .audio.speakerPin 134

# The doorbell button is on C_GPIO 9 and pulls it low while pressed.
cli -s .doorbell.buttonPin 9
cli -s .doorbell.buttonActiveLow true

# majestic leaves motion detection off by default.
cli -s .motionDetect.enabled true
