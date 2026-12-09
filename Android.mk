# SPDX-License-Identifier: GPL-3.0-or-later
LOCAL_PATH := $(call my-dir)
ifeq ($(TARGET_DEVICE),degaswifi)
include $(call all-makefiles-under,$(LOCAL_PATH))
endif
