$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)
$(call inherit-product, vendor/twrp/config/common.mk)

PRODUCT_DEVICE := degaswifi
PRODUCT_NAME := twrp_degaswifi
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-T230
PRODUCT_MANUFACTURER := samsung
PRODUCT_RELEASE_NAME := Galaxy Tab 4 7.0 Wi-Fi
PRODUCT_PACKAGES += twrp
