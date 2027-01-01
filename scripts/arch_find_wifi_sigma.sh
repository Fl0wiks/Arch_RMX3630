#!/usr/bin/env bash
echo "=== workspace / stock ==="
find ~/rmx3630-arch/stock ~/rmx3630-arch/src /mnt/a/rmx3630_work -iname "*wifi_sigma*" 2>/dev/null | head -20
echo "=== grep in stock configs ==="
grep -rn "wifi_sigma" ~/rmx3630-arch/stock /mnt/a/rmx3630_work 2>/dev/null | head -20
echo "=== vendor-src ==="
grep -rn "wifi_sigma" ~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity/wlan/core/gen4m 2>/dev/null | head -20
