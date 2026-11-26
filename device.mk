#
# Copyright (C) 2026 The Android Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/hiby/m500miku

# Configure Virtual A/B
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/launch_with_vendor_ramdisk.mk)

# Enable updating of APEXes
$(call inherit-product, $(SRC_TARGET_DIR)/product/updatable_apex.mk)

# Enable developer GSI keys
$(call inherit-product, $(SRC_TARGET_DIR)/product/developer_gsi_keys.mk)

# Configure emulated storage
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)

TARGET_OTA_ASSERT_DEVICE := m500miku,M500_MIKU,khaje

# Boot control
PRODUCT_PACKAGES += \
    android.hardware.boot@1.2-impl-qti.recovery

# FastbootD support
PRODUCT_PACKAGES += \
    android.hardware.fastboot@1.1-impl-mock \
    fastbootd

# Update engine
PRODUCT_PACKAGES += \
    update_engine \
    update_engine_sideload \
    update_verifier

PRODUCT_PACKAGES_DEBUG += \
    update_engine_client

PRODUCT_PACKAGES += \
    otapreopt_script \
    checkpoint_gc

# API level. The Android 12.1 TWRP build system cannot declare shipping
# API 33, so use the same API-31 compatibility value as other SM6225 TWRP
# trees while retaining the actual VNDK 33 target.
PRODUCT_SHIPPING_API_LEVEL  := 31
PRODUCT_TARGET_VNDK_VERSION := 33
BOARD_SHIPPING_API_LEVEL    := 31
SHIPPING_API_LEVEL          := 31

# Display
TARGET_SCREEN_WIDTH   := 720
TARGET_SCREEN_HEIGHT  := 1280
TARGET_SCREEN_DENSITY := 320

# Dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_BUILD_SUPER_PARTITION  := false

# Stock ro.product.ab_ota_partitions.
AB_OTA_UPDATER := true
AB_OTA_PARTITIONS += \
    abl \
    bluetooth \
    boot \
    dtbo \
    hyp \
    init_boot \
    keymaster \
    modem \
    odm \
    recovery \
    rpm \
    system_dlkm \
    tz \
    vbmeta \
    vendor \
    vendor_boot \
    vendor_dlkm

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_system=true \
    POSTINSTALL_PATH_system=system/bin/otapreopt_script \
    FILESYSTEM_TYPE_system=ext4 \
    POSTINSTALL_OPTIONAL_system=true

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_vendor=true \
    POSTINSTALL_PATH_vendor=bin/checkpoint_gc \
    FILESYSTEM_TYPE_vendor=ext4 \
    POSTINSTALL_OPTIONAL_vendor=true

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(DEVICE_PATH)

# TWRP configuration
TW_DEVICE_VERSION       := m500miku-1
TW_THEME                := portrait_hdpi
TW_DEFAULT_LANGUAGE     := en
TW_USE_TOOLBOX          := true
TW_INCLUDE_NTFS_3G      := true
TW_INCLUDE_RESETPROP    := true
TW_INCLUDE_LIBRESETPROP := true
TW_INCLUDE_REPACKTOOLS  := true
TW_ENABLE_ALL_PARTITION_TOOLS := true
TW_EXTRA_LANGUAGES      := true
TW_EXCLUDE_APEX         := true
TW_EXCLUDE_TWRPAPP      := true
TW_INCLUDE_FASTBOOTD    := true
TWRP_INCLUDE_LOGCAT     := true
TW_NO_SCREEN_BLANK      := true
TW_NO_HAPTICS           := true
TW_FRAMERATE            := 60

# 720x1280 ST7703 panel. Android uses a 0-255 brightness range here;
# stock recovery writes 200 during init.
TW_MAX_BRIGHTNESS     := 255
TW_DEFAULT_BRIGHTNESS := 200
TW_BRIGHTNESS_PATH    := "/sys/class/backlight/panel0-backlight/brightness"

# Input: power=qpnp_pon, rotary ring=ring-keys, media keys=gpio-keys-hiby,
# touchscreen=Goodix-CTP (GT911). Do not blacklist the real input devices.
TW_INPUT_BLACKLIST := "hbtp_vm"

# Kernel modules needed for buttons, panel, touch, battery, USB and haptics.
# Names are exact matches from firmware/vendor_boot.img and vendor_dlkm.img;
# dependencies are resolved through the modules.dep metadata in those images.
TW_LOAD_VENDOR_MODULES := "qcom-pon.ko gpio_keys_hiby.ko ring_keys.ko msm_drm.ko gt9xx.ko timed_output.ko timed_gpio.ko qti_battery_charger.ko cw2015_battery.ko mp2731_charger.ko dwc3-msm.ko fusb302.ko qseecom_dlkm.ko smcinvoke_dlkm.ko hdcp_qseecom_dlkm.ko"
TW_LOAD_VENDOR_MODULES_EXCLUDE_GKI := true
TW_LOAD_VENDOR_BOOT_MODULES := true

# Read the CW2015 fuel gauge directly. Recovery has no working health HAL.
TW_USE_LEGACY_BATTERY_SERVICES := true
TW_CUSTOM_BATTERY_PATH        := "/sys/class/power_supply/cw2015"
TW_BATTERY_SYSFS_WAIT_SECONDS := 6
TW_USE_SERIALNO_PROPERTY_FOR_DEVICE_ID := true

# Crypto. Runtime FBE decryption uses the stock KeyMint, gatekeeper,
# qseecomd, and QSEE listener blobs included under recovery/root/vendor/.
TW_INCLUDE_CRYPTO               := true
TW_INCLUDE_CRYPTO_FBE           := true
TW_INCLUDE_FBE_METADATA_DECRYPT := true
# removed for OrangeFox: KeyMint device, TW_FORCE_KEYMASTER_VER not applicable
BOARD_USES_QCOM_FBE_DECRYPTION  := true
PLATFORM_VERSION                := 99.87.36
PLATFORM_VERSION_LAST_STABLE    := $(PLATFORM_VERSION)
PLATFORM_SECURITY_PATCH         := 2127-12-31
VENDOR_SECURITY_PATCH           := $(PLATFORM_SECURITY_PATCH)
BOOT_SECURITY_PATCH             := $(PLATFORM_SECURITY_PATCH)
