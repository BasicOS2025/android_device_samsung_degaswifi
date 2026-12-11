# SPDX-License-Identifier: GPL-3.0-or-later
# Samsung SM-T230 PXA1088 boot image packer.
# Follows the public PXA-DT table and Android boot-header layout used by the
# XDA SM-T230NU bring-up. No stock boot image template is needed.

LT02_MKBOOTIMG := device/samsung/degaswifi/bootimg/pack_degas_boot.py
ifeq ($(DEGASWIFI_KERNEL_419),true)
LT02_DTB_DIR := device/samsung/degaswifi/prebuilt-4.19
else
LT02_DTB_DIR := device/samsung/degaswifi/prebuilt
endif
LT02_DTBS := \
    $(LT02_DTB_DIR)/pxa1088-degaswifi-r01.dtb \
    $(LT02_DTB_DIR)/pxa1088-degaswifi-r02.dtb \
    $(LT02_DTB_DIR)/pxa1088-degaswifi-r03.dtb \
    $(LT02_DTB_DIR)/pxa1088-degaswifiusa-r01.dtb \
    $(LT02_DTB_DIR)/pxa1088-degaswifiusa-r02.dtb \
    $(LT02_DTB_DIR)/pxa1088-degaswifiusa-r03.dtb

# Kernel and ramdisk paths are the compressed build outputs.
define build-degaswifi-bootimg
    $(hide) python3 $(abspath $(LT02_MKBOOTIMG)) \
        --kernel $(1) \
        --ramdisk $(2) \
        --out $(3) \
        --cmdline "$(INTERNAL_KERNEL_CMDLINE)$(4)" \
        $(foreach d,$(LT02_DTBS),--dtb $(abspath $(d)))
endef

$(INSTALLED_BOOTIMAGE_TARGET): $(INSTALLED_KERNEL_TARGET) $(INSTALLED_RAMDISK_TARGET) $(LT02_MKBOOTIMG) $(LT02_DTBS)
	$(call pretty,"Target boot image: $@")
	$(call build-degaswifi-bootimg,$(INSTALLED_KERNEL_TARGET),$(INSTALLED_RAMDISK_TARGET),$@)
	$(hide) $(call assert-max-image-size,$@,$(BOARD_BOOTIMAGE_PARTITION_SIZE),raw)

.PHONY: bootimage-nodeps
bootimage-nodeps: $(LT02_MKBOOTIMG) $(LT02_DTBS)
	@echo "make $@: ignoring dependencies"
	$(call build-degaswifi-bootimg,$(INSTALLED_KERNEL_TARGET),$(INSTALLED_RAMDISK_TARGET),$(INSTALLED_BOOTIMAGE_TARGET))
	$(hide) $(call assert-max-image-size,$(INSTALLED_BOOTIMAGE_TARGET),$(BOARD_BOOTIMAGE_PARTITION_SIZE),raw)

$(INSTALLED_RECOVERYIMAGE_TARGET): $(recovery_ramdisk) $(recovery_kernel) $(LT02_MKBOOTIMG) $(LT02_DTBS)
	@echo "----- Making recovery image ------"
	$(call build-degaswifi-bootimg,$(recovery_kernel),$(recovery_ramdisk),$@, androidboot.verifiedbootstate=orange)
	$(hide) $(call assert-max-image-size,$@,$(BOARD_RECOVERYIMAGE_PARTITION_SIZE),raw)
