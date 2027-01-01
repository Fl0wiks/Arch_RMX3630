#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity/wlan/core/gen4m/os/linux/hif/axi/axi.c
sed -n '250,430p' "$C"
echo ==== 880-960
sed -n '880,960p' "$C"
