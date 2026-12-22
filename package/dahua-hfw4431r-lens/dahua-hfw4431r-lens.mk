################################################################################
#
# dahua-hfw4431r-lens
#
################################################################################

DAHUA_HFW4431R_LENS_SITE_METHOD = local
DAHUA_HFW4431R_LENS_SITE = $(DAHUA_HFW4431R_LENS_PKGDIR)/src
DAHUA_HFW4431R_LENS_LICENSE = MIT

define DAHUA_HFW4431R_LENS_BUILD_CMDS
	$(MAKE) CC="$(TARGET_CC)" CFLAGS="$(TARGET_CFLAGS)" -C $(@D)
endef

define DAHUA_HFW4431R_LENS_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/lensctl $(TARGET_DIR)/usr/bin/lensctl
	$(INSTALL) -D -m 0755 $(DAHUA_HFW4431R_LENS_PKGDIR)/files/usr/bin/lensaf $(TARGET_DIR)/usr/bin/lensaf
	$(INSTALL) -D -m 0755 $(DAHUA_HFW4431R_LENS_PKGDIR)/files/etc/init.d/S96lens $(TARGET_DIR)/etc/init.d/S96lens
endef

$(eval $(generic-package))
