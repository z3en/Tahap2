################################################################################
#
# medicos-procmem-test
#
################################################################################

MEDICOS_PROCMEM_TEST_VERSION = 1.0
MEDICOS_PROCMEM_TEST_SITE = $(BR2_EXTERNAL_MEDICOS_PATH)/package/medicos-procmem-test/src
MEDICOS_PROCMEM_TEST_SITE_METHOD = local
MEDICOS_PROCMEM_TEST_LICENSE = GPL-2.0
MEDICOS_PROCMEM_TEST_DEPENDENCIES = medicos-procmem

define MEDICOS_PROCMEM_TEST_BUILD_CMDS
	$(TARGET_CC) $(TARGET_CFLAGS) $(TARGET_LDFLAGS) \
		-o $(@D)/procmem_test $(@D)/procmem_test.c
endef

define MEDICOS_PROCMEM_TEST_INSTALL_TARGET_CMDS
	$(INSTALL) -D -m 0755 $(@D)/procmem_test $(TARGET_DIR)/usr/bin/procmem_test
endef

$(eval $(generic-package))
