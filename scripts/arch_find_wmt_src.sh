#!/usr/bin/env bash
echo "=== kernel-pf ==="
grep -rn "wmt_func_wifi_off\|wmtWifi\|wmt_chrdev_wifi" ~/rmx3630-build/kernel-pf/drivers/misc/mediatek/connectivity 2>/dev/null | head -20
echo "=== vendor-src dirs ==="
ls ~/rmx3630-build/vendor-src/ 2>&1 | head
find ~/rmx3630-build/vendor-src -maxdepth 3 -iname "*wmt*" -o -maxdepth 3 -iname "*wlan*" 2>/dev/null | head -20
