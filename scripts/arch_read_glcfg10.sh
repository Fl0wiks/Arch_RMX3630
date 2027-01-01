#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity/wlan/core/gen4m
echo "=== wlan_lib 6915-6955"; sed -n '6915,6955p' "$C/common/wlan_lib.c"
echo "=== mt6789 chip"; ls "$C/chips/" | head -30; find "$C/chips" -iname "*6789*" -o -iname "*6889*" -o -iname "*6895*" | head
echo "=== ucEfuseBufferModeCal default"; grep -rn "ucEfuseBufferModeCal" "$C" --include=*.c --include=*.h | head -20
echo "=== downloadBufferBin in mt6789"; grep -rn "downloadBufferBin" "$C/chips/mt6789"* 2>/dev/null | head
