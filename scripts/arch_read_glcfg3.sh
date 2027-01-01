#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity/wlan/core/gen4m
echo "=== oplus_rlm_domain.c 300-380"; sed -n '300,380p' "$C/mgmt/oplus_rlm_domain.c"
echo "=== gl_init.c 185-200"; sed -n '185,200p' "$C/os/linux/gl_init.c"
echo "=== gl_init.c 4800-4900"; sed -n '4800,4900p' "$C/os/linux/gl_init.c"
echo "=== txPwrCtrlLoadConfig callers"; grep -rn "txPwrCtrlLoadConfig\|txPwrCtrlCfgFileToList" "$C" --include=*.c | head
