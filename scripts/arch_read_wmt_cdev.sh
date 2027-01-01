#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity
grep -n "WIFI_write\|wmt_func_wifi_ctrl\|wmt_func_ctrl\|FUNC_ON\|FUNC_OFF\|powered\|mtk_wcn_wlan" "$C/wlan/adaptor/wmt_cdev_wifi.c" | head -60
