#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity/wlan/core/gen4m
echo "=== parse_cfg_file callers"; grep -rn "parse_cfg_file\|domaingrouptable\|\.cfg\"" "$C/mgmt/oplus_rlm_domain.c" | head -30
echo "=== gl_init 4000-4045 (function header)"; sed -n '4000,4050p' "$C/os/linux/gl_init.c"
echo "=== gl_init 4150-4200"; sed -n '4150,4200p' "$C/os/linux/gl_init.c"
echo "=== glLoadNvram"; grep -rn "glLoadNvram" "$C/os/linux/gl_init.c" | head
echo "=== wlan_lib 1100-1160"; sed -n '1100,1160p' "$C/common/wlan_lib.c"
