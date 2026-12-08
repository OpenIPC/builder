################################################################################
#
# goke-osdrv-gk710x
#
################################################################################

# The per-device part of this package: which vendor firmware blob and which
# sensor ISP tables go into the image. The kernel modules, the libs and the
# load script are the firmware tree's own copies -- files/ is not duplicated
# here, this .mk is the only file the profile copies over the package.
#
# The firmware package ships only gk_fw_710x.bin and gk_fw_710xs.bin (the
# gk7102c/gk7102ca blobs of the umea-qc01x profile are its device-local
# copies). The GK7102C-A runs the gk710xs blob -- the one this camera has
# been exercised with (vendor v2.0.0 r10973, "[PRI] firmware version:72").
#
# /etc/sensors carries the jxf37 ISP tables only: jxf37_hw.bin is what
# load_goke -i binds through the "sensor" U-Boot env (firmware #3137). The
# color_matrix/color_reg/lens_shading/sensor_detect tables the umea-qc01x
# profile pins are not in the firmware package either, and the vendor
# sensordetect table is not shipped (firmware #3130) -- ipctool is the
# detection path.

GOKE_OSDRV_GK710X_VERSION =
GOKE_OSDRV_GK710X_SITE =
GOKE_OSDRV_GK710X_LICENSE = MIT
GOKE_OSDRV_GK710X_LICENSE_FILES = LICENSE

ifeq ($(OPENIPC_SOC_MODEL),gk7102)
	GOKE_OSDRV_GK710X_FIRMWARE = gk_fw_710x.bin
else ifeq ($(OPENIPC_SOC_MODEL),gk7102s)
	GOKE_OSDRV_GK710X_FIRMWARE = gk_fw_710xs.bin
else ifeq ($(OPENIPC_SOC_MODEL),gk7102ca)
	GOKE_OSDRV_GK710X_FIRMWARE = gk_fw_710xs.bin
endif

define GOKE_OSDRV_GK710X_INSTALL_TARGET_CMDS
	$(INSTALL) -m 755 -d $(TARGET_DIR)/etc/sensors
	$(INSTALL) -m 644 -t $(TARGET_DIR)/etc/sensors $(GOKE_OSDRV_GK710X_PKGDIR)/files/sensor/config/jxf37.bin
	$(INSTALL) -m 644 -t $(TARGET_DIR)/etc/sensors $(GOKE_OSDRV_GK710X_PKGDIR)/files/sensor/config/jxf37_hw.bin

	$(INSTALL) -m 755 -d $(TARGET_DIR)/lib/firmware
	cp $(GOKE_OSDRV_GK710X_PKGDIR)/files/sensor/fw/$(GOKE_OSDRV_GK710X_FIRMWARE) $(TARGET_DIR)/lib/firmware/gk_fw.bin

	$(INSTALL) -m 755 -d $(TARGET_DIR)/lib/modules/3.4.43-Goke/goke
	$(INSTALL) -m 644 -t $(TARGET_DIR)/lib/modules/3.4.43-Goke/goke $(GOKE_OSDRV_GK710X_PKGDIR)/files/kmod/*.ko
	# $(INSTALL) -m 644 -t $(TARGET_DIR)/lib/modules/3.4.43-Goke/goke $(GOKE_OSDRV_GK710X_PKGDIR)/files/sensor/*.ko

	$(INSTALL) -m 755 -d $(TARGET_DIR)/usr/bin
	$(INSTALL) -m 755 -t $(TARGET_DIR)/usr/bin $(GOKE_OSDRV_GK710X_PKGDIR)/files/script/load*

	$(INSTALL) -m 755 -d $(TARGET_DIR)/usr/lib
	$(INSTALL) -m 644 -t $(TARGET_DIR)/usr/lib/ $(GOKE_OSDRV_GK710X_PKGDIR)/files/lib/*.so
endef

$(eval $(generic-package))
