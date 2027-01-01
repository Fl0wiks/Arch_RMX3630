#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity
echo "===== wmt_func.c wifi_off/on ====="
sed -n '760,880p' "$C/common/common_main/core/wmt_func.c"
echo "===== wmt_cdev_wifi.c write ====="
grep -n "wmtWifi_write\|static ssize_t\|wmt_func_ctrl\|wmt_func_wifi\|power_on\|power_off\|\.write" "$C/wlan/adaptor/wmt_cdev_wifi.c" | head -40
sed -n '1,120p' "$C/wlan/adaptor/wmt_cdev_wifi.c" | head -120
