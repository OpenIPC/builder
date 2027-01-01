#!/bin/sh

# GPIO 4 low powers the RDA5995. S30customizer runs this on every boot, before
# S40network loads the driver, which finds no device otherwise.
gpio clear 4
