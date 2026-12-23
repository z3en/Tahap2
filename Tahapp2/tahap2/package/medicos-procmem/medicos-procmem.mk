################################################################################
#
# medicos-procmem
#
################################################################################

MEDICOS_PROCMEM_VERSION = 1.0
MEDICOS_PROCMEM_SITE = $(BR2_EXTERNAL_MEDICOS_PATH)/package/medicos-procmem/src
MEDICOS_PROCMEM_SITE_METHOD = local
MEDICOS_PROCMEM_LICENSE = GPL-2.0

$(eval $(kernel-module))
$(eval $(generic-package))
