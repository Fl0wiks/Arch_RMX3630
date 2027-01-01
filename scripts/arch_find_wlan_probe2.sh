#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity/wlan/core/gen4m
grep -rn "wlanProbe\b\|wlanRemove\b" "$C" --include=*.c | head -20
echo ==== wmt func
grep -rn "wmt_func_on\|WMTDRV_TYPE_WIFI\|mtk_wcn_wmt_func" "$C" --include=*.c | head -20
