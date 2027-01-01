#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity/wlan/core/gen4m
echo "=== gl_init.c 3920-4010"; sed -n '3920,4010p' "$C/os/linux/gl_init.c"
echo "=== gl_init.c 4050-4100"; sed -n '4050,4100p' "$C/os/linux/gl_init.c"
echo "=== gl_init.c 4200-4240"; sed -n '4200,4240p' "$C/os/linux/gl_init.c"
echo "=== oplus_rlm_domain.c 100-200"; sed -n '100,200p' "$C/mgmt/oplus_rlm_domain.c"
echo "=== wlan_lib.c 12340-12380"; sed -n '12340,12380p' "$C/common/wlan_lib.c"
echo "=== rlm_domain.c 7000-7050"; sed -n '7000,7050p' "$C/mgmt/rlm_domain.c"
