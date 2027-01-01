#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity
sed -n '405,520p' "$C/wlan/adaptor/wmt_cdev_wifi.c"
