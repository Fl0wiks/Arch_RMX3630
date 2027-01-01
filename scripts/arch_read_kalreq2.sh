#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity/wlan/core/gen4m
grep -rn "kalRequestFirmware(const" "$C/os/linux" --include=*.c | head
F=$(grep -rln "kalRequestFirmware(const" "$C/os/linux" --include=*.c | head -1)
echo "file=$F"
grep -n "kalRequestFirmware" -A 70 "$F" | head -100
