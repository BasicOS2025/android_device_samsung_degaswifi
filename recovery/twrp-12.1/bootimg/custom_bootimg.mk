# SPDX-License-Identifier: GPL-3.0-or-later
# Samsung SM-T230 custom S-Boot image packer.
# The stock boot header is not Android's normal v0 header: it contains a
# 327680-byte DT area with six PXA1088 DTBs. Keep the stock template and
# replace only the kernel, ramdisk and DTB slots.

LT02_MKBOOTIMG := device/samsung/degaswifi/bootimg/pack_degas_boot.py
LT02_TEMPLATE := device/samsung/degaswifi/prebuilt/boot-template.img
LT02_DTB_DIR := device/samsung/degaswifi/prebuilt
LT02_DTBS := \
    $(LT02_DTB_DIR)/pxa1088-degaswifi-r01.dtb \
    $(LT02_DTB_DIR)/pxa1088-degaswifi-r02.dtb \
    $(LT02_DTB_DIR)/pxa1088-degaswifi-r03.dtb \
    $(LT02_DTB_DIR)/pxa1088-degaswifiusa-r01.dtb \
    $(LT02_DTB_DIR)/pxa1088-degaswifiusa-r02.dtb \
    $(LT02_DTB_DIR)/pxa1088-degaswifiusa-r03.dtb

# A17's installed kernel/ramdisk paths are already compressed payloads.
define build-degaswifi-bootimg
    $(hide) python3 $(abspath $(LT02_MKBOOTIMG)) \
        --template $(abspath $(LT02_TEMPLATE)) \
        --kernel $(1) \
        --ramdisk $(2) \
        --out $(3) \
        --cmdline "$(INTERNAL_KERNEL_CMDLINE)$(4)" \
        $(foreach d,$(LT02_DTBS),--dtb $(abspath $(d)))
endef

$(INSTALLED_BOOTIMAGE_TARGET): $(INSTALLED_KERNEL_TARGET) $(INSTALLED_RAMDISK_TARGET) $(LT02_MKBOOTIMG) $(LT02_TEMPLATE) $(LT02_DTBS)
	$(call pretty,"Target boot image: $@")
	$(call build-degaswifi-bootimg,$(INSTALLED_KERNEL_TARGET),$(INSTALLED_RAMDISK_TARGET),$@)
	$(hide) $(call assert-max-image-size,$@,$(BOARD_BOOTIMAGE_PARTITION_SIZE),raw)

.PHONY: bootimage-nodeps
bootimage-nodeps: $(LT02_MKBOOTIMG) $(LT02_TEMPLATE) $(LT02_DTBS)
	@echo "make $@: ignoring dependencies"
	$(call build-degaswifi-bootimg,$(INSTALLED_KERNEL_TARGET),$(INSTALLED_RAMDISK_TARGET),$(INSTALLED_BOOTIMAGE_TARGET))
	$(hide) $(call assert-max-image-size,$(INSTALLED_BOOTIMAGE_TARGET),$(BOARD_BOOTIMAGE_PARTITION_SIZE),raw)

$(INSTALLED_RECOVERYIMAGE_TARGET): $(recovery_ramdisk) $(recovery_kernel) $(LT02_MKBOOTIMG) $(LT02_TEMPLATE) $(LT02_DTBS)
	@echo "----- Making recovery image ------"
	$(call build-degaswifi-bootimg,$(recovery_kernel),$(recovery_ramdisk),$@, androidboot.verifiedbootstate=orange)
	$(hide) $(call assert-max-image-size,$@,$(BOARD_RECOVERYIMAGE_PARTITION_SIZE),raw)
