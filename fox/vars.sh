#!/bin/bash
# OrangeFox build variables for Galaxy Tab S9+ (gts9p = SM-X816B 5G, gts9pwifi = SM-X810 Wi-Fi)
# Sourced by the workflow BEFORE `source build/envsetup.sh` and `lunch`.
# Exported as environment variables so both the make build and OrangeFox_A12.sh see them.

: "${FOX_BUILD_DEVICE:?FOX_BUILD_DEVICE must be set (gts9p or gts9pwifi)}"
export FOX_BUILD_DEVICE
export TARGET_DEVICE_ALT="gts9p,gts9pwifi"
export FOX_TARGET_DEVICES="gts9p,gts9pwifi"

# --- build identity ---
export FOX_BUILD_TYPE="${FOX_BUILD_TYPE:-Unofficial}"
export OF_MAINTAINER="${OF_MAINTAINER:-unofficial}"
export FOX_VARIANT="${FOX_VARIANT:-A14-16}"

# --- Samsung specifics ---
# FOX_SAMSUNG_DEVICE=1 makes OrangeFox produce an Odin-flashable recovery.tar.
export FOX_SAMSUNG_DEVICE=1
# DO NOT set FOX_USE_SAMSUNG_SPECIAL=1 here: the sm8550-common bootimg.mk already appends
# "SEANDROIDENFORCE" BEFORE the AVB footer. OrangeFox would append it a second time AFTER the
# footer, which breaks the AVB footer at the end of the image.
unset FOX_USE_SAMSUNG_SPECIAL

# Tab S9 series has a dedicated (non-A/B) recovery partition with a v2 boot header.
export FOX_RECOVERY_INSTALL_PARTITION="/dev/block/by-name/recovery"
export FOX_RECOVERY_SYSTEM_PARTITION="/dev/block/mapper/system"
export FOX_RECOVERY_VENDOR_PARTITION="/dev/block/mapper/vendor"

# --- tools ---
export FOX_USE_BASH_SHELL=1
export FOX_ASH_IS_BASH=1
export FOX_USE_TAR_BINARY=1
export FOX_USE_SED_BINARY=1
export FOX_USE_XZ_UTILS=1
export FOX_USE_NANO_EDITOR=1
export FOX_DELETE_AROMAFM=1
export OF_ENABLE_LPTOOLS=1

# --- behaviour ---
# The base TWRP tree builds WITHOUT decryption (TW_INCLUDE_CRYPTO := false), so /data
# must be formatted + encryption disabled on the device to be readable in recovery.
export OF_DONT_PATCH_ENCRYPTED_DEVICE=1
export OF_NO_TREBLE_COMPATIBILITY_CHECK=1
export OF_USE_GREEN_LED=0
export OF_QUICK_BACKUP_LIST="/boot;/dtbo;/vendor_boot;"

# --- display (2800x1752 panel; base tree rotates the UI 270 degrees) ---
# Tune these after the first boot if the status bar / UI is cut off.
# export OF_SCREEN_H=2800
# export OF_STATUS_H=100
# export OF_STATUS_INDENT_LEFT=48
# export OF_STATUS_INDENT_RIGHT=48
