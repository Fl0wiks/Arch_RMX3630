#!/usr/bin/env bash
V=~/rmx3630-build/vendor-src/vendor
grep -rln "hifAxiProbe" "$V" 2>/dev/null | head
echo ====
grep -rn "hifAxiProbe" "$V" 2>/dev/null | head -10
echo ==== wlan dirs
ls ~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity/wlan/core/gen4m/os/linux/hif/ 2>&1
