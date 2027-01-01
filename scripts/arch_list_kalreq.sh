#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity/wlan/core/gen4m
grep -rn "kalRequestFirmware(\|_kalRequestFirmware(" "$C" --include=*.c | grep -v "int32_t kalRequestFirmware\|#define" | head -40
