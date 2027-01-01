#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity
grep -rn "wmt_func_wifi_off" "$C" --include=*.c --include=*.h 2>/dev/null | head -20
echo ==== wmtWifi write
grep -rn "wmtWifi" "$C" --include=*.c 2>/dev/null | head -30
echo ==== dirs
ls "$C/wlan" 2>&1 | head
