#
# Copyright (C) 2026 The Android Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from these configurations
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)

# Inherit from device configuration
$(call inherit-product, device/hiby/m500miku/device.mk)

# Inherit from TWRP common configuration
$(call inherit-product, vendor/twrp/config/common.mk)

# Device identifier
PRODUCT_DEVICE := m500miku
PRODUCT_NAME := twrp_m500miku
PRODUCT_BRAND := HiBy
PRODUCT_MODEL := M500 MIKU
PRODUCT_MANUFACTURER := HiBy

PRODUCT_GMS_CLIENTID_BASE := android-hiby
