################################################################################
#
# i2cstep
#
################################################################################

I2CSTEP_VERSION = 1.0
I2CSTEP_SITE_METHOD = local
I2CSTEP_SITE = $(I2CSTEP_PKGDIR)/src
I2CSTEP_LICENSE = GPL-2.0

define I2CSTEP_INSTALL_TARGET_CMDS
	$(INSTALL) -m 0755 -D $(I2CSTEP_PKGDIR)/files/S94i2cstep $(TARGET_DIR)/etc/init.d/S94i2cstep
endef

$(eval $(kernel-module))
$(eval $(generic-package))
