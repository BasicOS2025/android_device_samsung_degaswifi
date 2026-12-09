# SPDX-License-Identifier: GPL-3.0-or-later
#
# Bring-up switch for Samsung Galaxy Tab 3 Lite 7.0 (SM-T230 / degaswifi)
#
# Included by both BoardConfig.mk (kernel command line) and device.mk
# (properties), because product makefiles are evaluated before BoardConfig.mk.
#
# LT02_BRINGUP := true  (default while the port is in bring-up)
#   - SELinux permissive (androidboot.selinux=permissive; only honoured by
#     init on eng/userdebug builds)
#   - unauthenticated ADB (ro.adb.secure=0), ADB enabled on USB by default
#     and re-enabled on every boot of a debuggable build
#
# LT02_BRINGUP := false
#   - SELinux enforcing (the sepolicy is NOT complete yet, expect denials)
#   - ADB authentication as configured by the LineageOS build type
#   - ADB on USB only as the build system and the user's settings decide
#
# To leave bring-up mode, flip this one line (or export LT02_BRINGUP=false).
LT02_BRINGUP ?= true

# Camera: pxa-common builds the HAL3 camera (camera3) and the 2.4 provider when true.
PXA_COMMON_HAS_CAMERA ?= true
