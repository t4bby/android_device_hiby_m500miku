#
# Copyright (C) 2026 The Android Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/hiby/m500miku

# Architecture
TARGET_ARCH                := arm64
TARGET_ARCH_VARIANT        := armv8-a
TARGET_CPU_ABI             := arm64-v8a
TARGET_CPU_ABI2            :=
TARGET_CPU_VARIANT         := cortex-a73
TARGET_CPU_VARIANT_RUNTIME := cortex-a73

TARGET_2ND_ARCH                := arm
TARGET_2ND_ARCH_VARIANT        := armv8-a
TARGET_2ND_CPU_ABI             := armeabi-v7a
TARGET_2ND_CPU_ABI2            := armeabi
TARGET_2ND_CPU_VARIANT         := cortex-a53
TARGET_2ND_CPU_VARIANT_RUNTIME := cortex-a53

# Bootloader
TARGET_NO_BOOTLOADER          := true
TARGET_USES_UEFI              := true
TARGET_BOOTLOADER_BOARD_NAME  := khaje

# Platform
TARGET_BOARD_PLATFORM         := bengal
TARGET_BOARD_PLATFORM_GPU     := qcom-adreno610
BOARD_USES_QCOM_HARDWARE      := true

# Kernel / recovery image format
# Android 13 GKI devices keep the kernel in boot.img and only the recovery
# ramdisk in recovery.img. The stock recovery image has kernel_size=0.
TARGET_KERNEL_ARCH            := arm64
TARGET_KERNEL_HEADER_ARCH     := arm64
TARGET_PREBUILT_KERNEL        := /dev/null
BOARD_KERNEL_IMAGE_NAME       := Image
BOARD_KERNEL_PAGESIZE         := 4096
BOARD_BOOT_HEADER_VERSION     := 4
BOARD_MKBOOTIMG_ARGS          += --header_version $(BOARD_BOOT_HEADER_VERSION)
BOARD_MKBOOTIMG_ARGS          += --pagesize $(BOARD_KERNEL_PAGESIZE)

# GKI / generic kernel image layout
BOARD_USES_GENERIC_KERNEL_IMAGE          := true
BOARD_MOVE_GSI_AVB_KEYS_TO_VENDOR_BOOT   := true
BOARD_EXCLUDE_KERNEL_FROM_RECOVERY_IMAGE := true

# This device uses virtual A/B but still has a dedicated slotted recovery partition.
BOARD_USES_RECOVERY_AS_BOOT :=
BOARD_MOVE_RECOVERY_RESOURCES_TO_VENDOR_BOOT :=

# Stock uses LZ4 legacy compression for the recovery ramdisk.
BOARD_RAMDISK_USE_LZ4 := true

# Power
ENABLE_CPUSETS    := true
ENABLE_SCHEDBOOST := true

# Verified boot
BOARD_AVB_ENABLE := true
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3
BOARD_AVB_VBMETA_SYSTEM := system
BOARD_AVB_VBMETA_SYSTEM_KEY_PATH := external/avb/test/data/testkey_rsa2048.pem
BOARD_AVB_VBMETA_SYSTEM_ALGORITHM := SHA256_RSA2048
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX := $(PLATFORM_SECURITY_PATCH_TIMESTAMP)
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX_LOCATION := 1

# Allow building with the minimal TWRP manifest
ALLOW_MISSING_DEPENDENCIES := true
BUILD_BROKEN_USES_NETWORK := true
BUILD_BROKEN_DUP_RULES := true
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true
BUILD_BROKEN_MISSING_REQUIRED_MODULES := true

# Partition sizes verified from the stock dumps / fastboot data
BOARD_FLASH_BLOCK_SIZE                := 262144
BOARD_BOOTIMAGE_PARTITION_SIZE        := 100663296
BOARD_RECOVERYIMAGE_PARTITION_SIZE    := 100663296
BOARD_INIT_BOOT_IMAGE_PARTITION_SIZE  := 8388608
BOARD_VENDOR_BOOTIMAGE_PARTITION_SIZE := 100663296
BOARD_DTBOIMG_PARTITION_SIZE          := 8388608

BOARD_USES_METADATA_PARTITION := true
BOARD_USES_VENDOR_DLKMIMAGE   := true
BOARD_USES_SYSTEM_DLKMIMAGE   := true
BOARD_USES_SYSTEM_EXTIMAGE    := true

# Dynamic partitions. fastboot reports partition-size:super = 0x1402a0000.
BOARD_SUPER_PARTITION_SIZE   := 5371461632
BOARD_SUPER_PARTITION_GROUPS := qti_dynamic_partitions
# Reserve 4 MiB for lpmetadata/metadata growth.
BOARD_QTI_DYNAMIC_PARTITIONS_SIZE := 5367267328
BOARD_QTI_DYNAMIC_PARTITIONS_PARTITION_LIST += \
    system \
    system_ext \
    product \
    vendor \
    odm \
    vendor_dlkm

BOARD_PARTITION_LIST := $(call to-upper,$(BOARD_QTI_DYNAMIC_PARTITIONS_PARTITION_LIST))
$(foreach p,$(BOARD_PARTITION_LIST),$(eval BOARD_$(p)IMAGE_FILE_SYSTEM_TYPE := ext4))
$(foreach p,$(BOARD_PARTITION_LIST),$(eval TARGET_COPY_OUT_$(p) := $(call to-lower,$(p))))

# Android 12.1 does not accept system_dlkm in the group list, but the device
# still has that logical partition. Track it separately like the reference
# SM6225 trees do.
BOARD_PARTITION_LIST += SYSTEM_DLKM
BOARD_SYSTEM_DLKMIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_COPY_OUT_SYSTEM_DLKM := system_dlkm

# Filesystems
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
TARGET_USES_MKE2FS         := true
BOARD_HAS_LARGE_FILESYSTEM := true

# Properties
TARGET_SYSTEM_PROP := $(DEVICE_PATH)/system.prop

# Recovery
TARGET_RECOVERY_FSTAB        := $(DEVICE_PATH)/recovery/root/system/etc/recovery.fstab
TARGET_BOARD_INFO_FILE       := $(DEVICE_PATH)/board-info.txt
TARGET_RECOVERY_PIXEL_FORMAT := "RGBX_8888"
TARGET_RECOVERY_QCOM_RTC_FIX := true
TARGET_USES_LOGD             := true
