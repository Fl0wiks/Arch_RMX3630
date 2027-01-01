#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity/wlan/core/gen4m
grep -rn "kalRequestFirmware" "$C" --include=*.c --include=*.h | head -10
echo ====
F=$(grep -rln "int.*kalRequestFirmware\|kalRequestFirmware(" "$C" --include=*.c | head -1)
echo "file=$F"
grep -n "kalRequestFirmware" -A 60 "$F" | head -90
