PRODUCT_SHIPPING_API_LEVEL := 19
# SPDX-License-Identifier: GPL-3.0-or-later
#
# Device configuration for Samsung Galaxy Tab 4 7.0 (SM-T230 / degaswifi)

# Power hints (touch and launch boost)
PRODUCT_COPY_FILES += \
    device/samsung/degaswifi/configs/power/powerhint.json:$(TARGET_COPY_OUT_VENDOR)/etc/powerhint.json

# Screen & Density
PRODUCT_AAPT_CONFIG := normal large xlarge mdpi hdpi
PRODUCT_AAPT_PREF_CONFIG := mdpi
# PRODUCT_ (not DEVICE_) so that these win over the vendor/lineage tablet overlays
PRODUCT_PACKAGE_OVERLAYS += device/samsung/degaswifi/overlay

# Wi-Fi only tablet (no RIL / telephony)
PRODUCT_PROPERTY_OVERRIDES += \
    ro.radio.noril=true \
    ro.carrier=unknown

# Bring-up switch (LT02_BRINGUP), shared with BoardConfig.mk
include device/samsung/degaswifi/bringup.mk

# Bring-up only: unauthenticated ADB, enabled on USB by default. Otherwise the
# LineageOS build type decides ro.adb.secure, and the build system already
# enables ADB by default on debuggable (eng/userdebug) builds.
ifeq ($(LT02_BRINGUP),true)
ifneq ($(filter eng userdebug,$(TARGET_BUILD_VARIANT)),)
PRODUCT_DEFAULT_PROPERTY_OVERRIDES += \
    ro.adb.secure=0

PRODUCT_PROPERTY_OVERRIDES += \
    persist.sys.usb.config=adb
endif
endif

# System properties
PRODUCT_PROPERTY_OVERRIDES += \
    ro.sf.lcd_density=160 \
    ro.surface_flinger.primary_display_orientation=ORIENTATION_270 \
    ro.sf.hwrotation=270 \
    ro.minui.default_rotation=ROTATION_LEFT \
    ro.opengles.version=131072 \
    hwc.drm.device=/dev/dri/card1 \
    wifi.interface=wlan0 \
    ro.config.zram=true

# Low-RAM, ART/dexopt, LMKD, and Dalvik heap optimizations (~962 MiB usable RAM + 96 MiB CMA)
$(call inherit-product, device/samsung/degaswifi/lowram.mk)

# Health HAL & Off-mode charger (standard 4.19 power_supply; TODO(lt02): SMB358 charger + STC3115 gauge drivers)
PRODUCT_PACKAGES += \
    android.hardware.health-service.example \
    charger_res_images

# ConfigStore & Gatekeeper/Keymaster (software fallback for Non-Treble)
PRODUCT_PACKAGES += \
    android.hardware.gatekeeper@1.0-service.software \
    android.hardware.security.keymint-service

# USB ConfigFS
PRODUCT_PACKAGES += \
    android.hardware.usb-service.example

# Rootdir & Init scripts
PRODUCT_PACKAGES += \
    fstab.pxa1088 \
    init.pxa1088.rc \
    init.pxa1088.usb.rc \
    init.degaswifi.rc \
    init.recovery.pxa1088.rc \
    ueventd.pxa1088.rc \
    init.degaswifi.wifi_bt.sh

# Input keylayouts & touchscreen IDC
PRODUCT_COPY_FILES += \
    device/samsung/degaswifi/configs/keylayout/gpio-keys.kl:system/usr/keylayout/gpio-keys.kl \
    device/samsung/degaswifi/configs/keylayout/88pm80x_on.kl:system/usr/keylayout/88pm80x_on.kl \
    device/samsung/degaswifi/configs/keylayout/Zinitix_Capacitive_TouchScreen.kl:system/usr/keylayout/Zinitix_Capacitive_TouchScreen.kl \
    device/samsung/degaswifi/configs/idc/Zinitix_Capacitive_TouchScreen.idc:system/usr/idc/Zinitix_Capacitive_TouchScreen.idc

# Hardware feature permissions
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/tablet_core_hardware.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/tablet_core_hardware.xml \
    frameworks/native/data/etc/android.hardware.touchscreen.multitouch.jazzhand.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.touchscreen.multitouch.jazzhand.xml \
    frameworks/native/data/etc/android.hardware.wifi.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.wifi.xml \
    frameworks/native/data/etc/android.hardware.wifi.direct.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.wifi.direct.xml \
    frameworks/native/data/etc/android.hardware.bluetooth.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.bluetooth.xml \
    frameworks/native/data/etc/android.hardware.bluetooth_le.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.bluetooth_le.xml \
    frameworks/native/data/etc/android.hardware.sensor.accelerometer.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.accelerometer.xml \
    frameworks/native/data/etc/android.hardware.usb.accessory.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.accessory.xml \
    frameworks/native/data/etc/android.hardware.usb.host.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.host.xml \
    frameworks/native/data/etc/android.hardware.audio.output.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.audio.output.xml \
    frameworks/native/data/etc/android.software.app_widgets.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.app_widgets.xml

# Audio configuration
PRODUCT_COPY_FILES += \
    device/samsung/degaswifi/configs/audio/mixer_paths.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_paths.xml \
    device/samsung/degaswifi/configs/audio/audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_configuration.xml \
    frameworks/av/media/libeffects/data/audio_effects.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_effects.xml \
    frameworks/av/services/audiopolicy/config/r_submix_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/r_submix_audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/usb_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/usb_audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/audio_policy_volumes.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_volumes.xml \
    frameworks/av/services/audiopolicy/config/default_volume_tables.xml:$(TARGET_COPY_OUT_VENDOR)/etc/default_volume_tables.xml

# OMX service: CODA VPU codecs; without it MediaCodecList blocks forever (no shared storage, ANRs)
PRODUCT_PACKAGES += \
    android.hardware.media.omx@1.0-service \
    tinycap \
    tinymix \
    tinyplay

# Media & CODA7542 VPU codecs configuration
PRODUCT_COPY_FILES += \
    device/samsung/degaswifi/configs/media/media_codecs.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs.xml \
    device/samsung/degaswifi/configs/media/media_codecs_performance.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_performance.xml \
    device/samsung/degaswifi/configs/media/media_profiles_V1_0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_profiles_V1_0.xml \
    device/samsung/degaswifi/configs/media/media_profiles_V1_0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_profiles.xml \
    frameworks/av/media/libstagefright/data/media_codecs_google_audio.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_google_audio.xml \
    frameworks/av/media/libstagefright/data/media_codecs_google_telephony.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_google_telephony.xml \
    frameworks/av/media/libstagefright/data/media_codecs_google_video.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_google_video.xml \
    frameworks/av/media/libstagefright/data/media_codecs_google_video_le.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_google_video_le.xml

# Wi-Fi configuration
PRODUCT_COPY_FILES += \
    external/wpa_supplicant_8/wpa_supplicant/wpa_supplicant_template.conf:$(TARGET_COPY_OUT_VENDOR)/etc/wifi/wpa_supplicant.conf \
    external/wpa_supplicant_8/wpa_supplicant/wpa_supplicant_template.conf:$(TARGET_COPY_OUT_VENDOR)/etc/wifi/p2p_supplicant.conf \
    device/samsung/degaswifi/configs/wifi/wpa_supplicant_overlay.conf:$(TARGET_COPY_OUT_VENDOR)/etc/wifi/wpa_supplicant_overlay.conf \
    device/samsung/degaswifi/configs/wifi/p2p_supplicant_overlay.conf:$(TARGET_COPY_OUT_VENDOR)/etc/wifi/p2p_supplicant_overlay.conf

# Include firmware-only vendor tree & common Marvell PXA HALs
$(call inherit-product, vendor/samsung/degaswifi/degaswifi-vendor.mk)
$(call inherit-product-if-exists, hardware/marvell/pxa-common/pxa-common.mk)

# Modules must match the selected 4.19 zImage (same build and modversions).
ifeq ($(DEGASWIFI_KERNEL_419),true)
PRODUCT_COPY_FILES += \
    device/samsung/degaswifi/prebuilt-4.19/modules/btmrvl.ko:$(TARGET_COPY_OUT_VENDOR)/lib/modules/btmrvl.ko \
    device/samsung/degaswifi/prebuilt-4.19/modules/btmrvl_sdio.ko:$(TARGET_COPY_OUT_VENDOR)/lib/modules/btmrvl_sdio.ko \
    device/samsung/degaswifi/prebuilt-4.19/modules/coda.ko:$(TARGET_COPY_OUT_VENDOR)/lib/modules/coda.ko \
    device/samsung/degaswifi/prebuilt-4.19/modules/v4l2-mem2mem.ko:$(TARGET_COPY_OUT_VENDOR)/lib/modules/v4l2-mem2mem.ko \
    device/samsung/degaswifi/prebuilt-4.19/modules/mwifiex.ko:$(TARGET_COPY_OUT_VENDOR)/lib/modules/mwifiex.ko \
    device/samsung/degaswifi/prebuilt-4.19/modules/mwifiex_sdio.ko:$(TARGET_COPY_OUT_VENDOR)/lib/modules/mwifiex_sdio.ko
endif

# Recovery init script (USB configfs/adb): installed into the recovery ramdisk
# root by the init.recovery.pxa1088.rc module (rootdir/Android.mk).

# Android 13: first-stage init mounts /system from the fstab in the ramdisk
PRODUCT_COPY_FILES += \
    device/samsung/degaswifi/rootdir/etc/fstab.pxa1088:$(TARGET_COPY_OUT_RAMDISK)/fstab.pxa1088

# Enforce the VINTF manifest: without it every getService() of an undeclared HIDL version waits ~1 s
# ("Potential race detected"); the Bluetooth stack asks for IBluetoothHci 1.1 first and aborts after 500 ms.
PRODUCT_ENFORCE_VINTF_MANIFEST_OVERRIDE := true

# FCM 3 requires a DRM HAL (checked once the VINTF manifest is enforced): software ClearKey
PRODUCT_PACKAGES += \
    android.hardware.drm-service.clearkey

# Android 13's Bluetooth app enables a profile only if its sysprop is set.
# No A2DP/AVRCP/HFP: no Bluetooth audio HAL (see STATUS.md).
PRODUCT_VENDOR_PROPERTIES += \
    bluetooth.profile.gatt.enabled=true \
    bluetooth.profile.hid.host.enabled=true \
    bluetooth.profile.hid.device.enabled=true \
    bluetooth.profile.opp.enabled=true \
    bluetooth.profile.pan.panu.enabled=true \
    bluetooth.profile.pan.nap.enabled=true \
    bluetooth.profile.bas.client.enabled=true

# Android 17: mandatory in the framework manifest, no longer pulled in for this product
PRODUCT_PACKAGES += \
    android.hidl.allocator@1.0-service

# The build extracts the kernel's config with the prebuilt xz, which cannot read our ARM-BCJ xz zImage.
# Skip the kernel-config part of the VINTF check (there is no FCM requirement file for 4.19 at level 7 here).
PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := false

# Android 17 ueventd only reads /system/etc/ueventd.rc and what it imports (/vendor/etc/ueventd.rc);
# /ueventd.pxa1088.rc in the root is no longer read, so install the device nodes' permissions there.
PRODUCT_COPY_FILES += \
    device/samsung/degaswifi/rootdir/etc/ueventd.pxa1088.rc:$(TARGET_COPY_OUT_VENDOR)/etc/ueventd.rc

# The HIDL HALs (audio, graphics, sensors, ...) need the service managers, which Android 17
# no longer installs by default.
PRODUCT_HIDL_ENABLED := true
PRODUCT_PACKAGES += \
    hwservicemanager \
    vndservicemanager

# libperfmgr (power HAL) needs these two namespaces exported: without them its libraries are
# built but not installed, and system_server hangs at boot waiting for IPower
PRODUCT_SOONG_NAMESPACES += \
    hardware/google/interfaces \
    hardware/google/pixel/power-libperfmgr

# 1 GB / Cortex-A7: SystemUI misses the startup deadline during boot
PRODUCT_PRODUCT_PROPERTIES += ro.hw_timeout_multiplier=3
