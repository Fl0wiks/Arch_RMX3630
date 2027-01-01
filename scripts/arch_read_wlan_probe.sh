#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity/wlan/core/gen4m
sed -n '5696,5800p' "$C/os/linux/gl_init.c"
echo ==== hifAxiProbe
grep -rn "hifAxiProbe\|pfWlanProbe" "$C" --include=*.c | head -10
