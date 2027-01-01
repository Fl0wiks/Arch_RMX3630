#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity/wlan
grep -rn "mtk_wcn_wlan_probe\|mtk_wcn_wlan_remove" "$C" --include=*.c --include=*.h | head -20
echo ==== 
grep -rn "wlanProbe(" "$C" --include=*.c | head -10
