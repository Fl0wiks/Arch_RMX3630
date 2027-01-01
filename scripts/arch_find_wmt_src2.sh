#!/usr/bin/env bash
ls ~/rmx3630-build/kernel-pf/drivers/misc/mediatek/connectivity/ 2>&1 | head -20
echo ====
ls ~/rmx3630-build/vendor-src/vendor/ 2>&1 | head -20
echo ====
find ~/rmx3630-build/vendor-src -maxdepth 5 -type d \( -iname "*wmt*" -o -iname "*wlan*" -o -iname "*connectivity*" \) 2>/dev/null | head -20
