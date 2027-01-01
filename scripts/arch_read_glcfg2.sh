#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity/wlan/core/gen4m
echo "=== kalReadToFile callers"; grep -rn "kalReadToFile\|wifisar" "$C" --include=*.c --include=*.h | head -20
echo "=== oplus_rlm_domain.c paths"; grep -n "\.cfg\|kalReadToFile" "$C/mgmt/oplus_rlm_domain.c" | head -30
echo "=== apucEepromName"; grep -rn "apucEepromName" "$C" --include=*.c --include=*.h | head -20
echo "=== rlm_domain 6980-7060"; sed -n '6980,7060p' "$C/mgmt/rlm_domain.c"
echo "=== gl_init wlanGetConfig callers"; grep -rn "wlanGetConfig\|wlanGetParseConfig" "$C" --include=*.c | head -20
