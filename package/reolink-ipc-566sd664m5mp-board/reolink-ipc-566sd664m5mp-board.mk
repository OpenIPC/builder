################################################################################
#
# reolink-ipc-566sd664m5mp-board
#
################################################################################

REOLINK_IPC_566SD664M5MP_BOARD_SITE_METHOD = local
REOLINK_IPC_566SD664M5MP_BOARD_SITE = $(REOLINK_IPC_566SD664M5MP_BOARD_PKGDIR)/src
REOLINK_IPC_566SD664M5MP_BOARD_LICENSE = GPL-2.0

$(eval $(kernel-module))
$(eval $(generic-package))
