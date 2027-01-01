#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity/wlan/core/gen4m
echo "=== wlan_lib 7895-7920"; sed -n '7895,7920p' "$C/common/wlan_lib.c"
echo "=== EfuseBufferModeCal default"; grep -rn "EfuseBufferModeCal\|EfuseBufferMode" "$C" --include=*.c --include=*.h | grep -i -E "default|cfg|wifi" | head -20
echo "=== soc2_2x2 chip info"; grep -rn "downloadBufferBin\|chip_id\|mt6789\|MT6789" "$C/chips/soc2_2x2"* -r 2>/dev/null | head -20
ls "$C/chips/soc2_2x2" "$C/chips/soc2_1x1" 2>/dev/null | head -30
