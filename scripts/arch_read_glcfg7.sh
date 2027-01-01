#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity/wlan/core/gen4m
echo "=== rlm_domain.c 1500-1640"; sed -n '1500,1640p' "$C/mgmt/rlm_domain.c"
echo "=== callers of enclosing function"; awk 'NR>=1400 && NR<=1560 && /^[a-zA-Z_].*\(/ {print NR": "$0}' "$C/mgmt/rlm_domain.c"
