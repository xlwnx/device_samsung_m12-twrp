#
# Copyright (C) 2024 The TeamWin Recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := device/samsung/m12

# Shipping API level (ro.product.first_api_level=30)
PRODUCT_SHIPPING_API_LEVEL := 30

# VNDK
PRODUCT_TARGET_VNDK_VERSION := 33

# Dynamic Partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Fastbootd
PRODUCT_PACKAGES += \
    fastbootd

# Logical partition tools
PRODUCT_PACKAGES += \
    lptools

# USB / ConfigFS
PRODUCT_PROPERTY_OVERRIDES += \
    ro.usb.mtp=1
