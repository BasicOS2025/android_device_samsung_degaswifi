# SPDX-License-Identifier: GPL-3.0-or-later
#
# Bring-up switch for Samsung Galaxy Tab 4 7.0 (SM-T230 / degaswifi)
#
# Included by both BoardConfig.mk (kernel command line) and device.mk
# (properties), because product makefiles are evaluated before BoardConfig.mk.
#
# LT02_BRINGUP := true  (explicit opt-in for eng/userdebug builds)
#   - unauthenticated ADB (ro.adb.secure=0) and USB ADB enabled by default
#   - no effect on user builds
#
# LT02_BRINGUP := false
#   - ADB authentication as configured by the LineageOS build type
#   - ADB on USB only as the build system and the user's settings decide
#   - SELinux policy still needs hardware and CTS verification
#
# Enable bring-up explicitly with LT02_BRINGUP=true when debugging.
LT02_BRINGUP ?= false

# Camera: pxa-common builds the HAL3 camera (camera3) and the 2.4 provider when true.
PXA_COMMON_HAS_CAMERA ?= true

# Shared before product module selection and BoardConfig kernel selection.
DEGASWIFI_KERNEL_419 ?= false
ifneq ($(DEGASWIFI_KERNEL_419),true)
ifneq ($(DEGASWIFI_KERNEL_419),false)
$(error DEGASWIFI_KERNEL_419 must be true or false)
endif
endif
