#!/bin/sh

fw_setenv upgrade 'https://github.com/OpenIPC/builder/releases/download/latest/gk7102ca_lite_eyeplus-aj-gk7102c-nor.tgz'
fw_setenv sensor ov9732
fw_setenv wlandev rda5995-generic
fw_setenv netmode wifi

# The shipped Majestic configuration disables automatic day/night switching.
cli -s .nightMode.lightMonitor true
