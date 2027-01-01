#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity/wlan/core/gen4m/os/linux/gl_init.c
sed -n '3900,4030p' "$C"
