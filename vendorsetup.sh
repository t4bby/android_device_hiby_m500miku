#
# Copyright (C) 2026 The OrangeFox Recovery Project
#
# OrangeFox build settings for the HiBy M500 / Miku Edition (m500miku)
# Qualcomm SM6225 (bengal), virtual A/B with dedicated recovery partition
#

# ---------------------------------------------------------------------------
# device identity
# ---------------------------------------------------------------------------
export FOX_BUILD_DEVICE=m500miku
export FOX_DEVICE_MODEL="HiBy M500 Miku Edition"
export FOX_TARGET_DEVICES=m500miku
export FOX_BUILD_TYPE="Unofficial"
export OF_MAINTAINER="t4bby (unofficial)"
export FOX_MAINTAINER_PATCH_VERSION=1

# ---------------------------------------------------------------------------
# partition layout: virtual A/B + dedicated recovery partition (exactly our case)
# ---------------------------------------------------------------------------
export FOX_AB_DEVICE=1
export OF_AB_DEVICE_WITH_RECOVERY_PARTITION=1
export FOX_VIRTUAL_AB_DEVICE=1
export FOX_BUGGED_AOSP_ARB_WORKAROUND=0

# ---------------------------------------------------------------------------
# platform behaviour: not a xiaomi/miui device, no treble checks, no flashlight
# ---------------------------------------------------------------------------
export OF_DISABLE_MIUI_SPECIFIC_FEATURES=1
export OF_NO_TREBLE_COMPATIBILITY_CHECK=1
export OF_FLASHLIGHT_ENABLE=0
export OF_USE_GREEN_LED=0
export OF_ENABLE_LPTOOLS=0

# ---------------------------------------------------------------------------
# build composition: vanilla build - no addons/magisk/initd extras.
# keeps the ramdisk lean (oversized ramdisks fail to boot on this device).
# ---------------------------------------------------------------------------
export FOX_VANILLA_BUILD=1
export FOX_DELETE_MAGISK_ADDON=1
export FOX_DELETE_INITD_ADDON=1
export FOX_EXCLUDE_ZIP=1
export OF_SKIP_ORANGEFOX_PROCESS=1

# ---------------------------------------------------------------------------
# compression: stock recovery ramdisk is LZ4-legacy; OrangeFox default gzip
# also works, but keep sizes small either way (see notes in README)
# ---------------------------------------------------------------------------
# export FOX_USE_LZMA_COMPRESSION=1   # smaller but slower; enable only if needed

# ---------------------------------------------------------------------------
# Coordinates for the 1080x1920 portrait_hdpi theme. Minui scales to 720x1280.
# ---------------------------------------------------------------------------
export OF_SCREEN_H=1920
export OF_STATUS_H=72
export OF_STATUS_INDENT_LEFT=48
export OF_STATUS_INDENT_RIGHT=48
export OF_HIDE_NOTCH=0
export OF_CLOCK_POS=1

# ---------------------------------------------------------------------------
# recovery behaviour
# ---------------------------------------------------------------------------
export OF_NO_REFLASH_CURRENT_ORANGEFOX=1
export OF_NO_SPLASH_CHANGE=1
export OF_ALLOW_DISABLE_NAVBAR=0
export OF_USE_SYSTEM_ENDIANNESS=1

# data/media handling: this device uses /data/media emulated storage
export FOX_USE_DATA_RECOVERY_FOR_SETTINGS=1
