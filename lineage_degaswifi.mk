# SPDX-License-Identifier: GPL-3.0-or-later
# LineageOS 24 for Samsung Galaxy Tab 3 Lite Wi-Fi (SM-T230 / degaswifi).
PRODUCT_ENABLE_UFFD_GC := false
TARGET_EXCLUDES_AUDIOFX := true
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base.mk)
$(call inherit-product, device/samsung/degaswifi/device.mk)
$(call inherit-product, vendor/lineage/config/common_full_tablet_wifionly.mk)
PRODUCT_NAME := lineage_degaswifi
PRODUCT_DEVICE := degaswifi
PRODUCT_BRAND := samsung
PRODUCT_MANUFACTURER := samsung
PRODUCT_MODEL := SM-T230
PRODUCT_CHARACTERISTICS := tablet
PRODUCT_BUILD_PROP_OVERRIDES += \
    DeviceProduct=degaswifi \
    DeviceName=degaswifi
