#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity/wlan/core/gen4m
echo "=== rlm_domain.c 1690-1760"; sed -n '1690,1760p' "$C/mgmt/rlm_domain.c"
echo "=== rlm_domain.c 2300-2370"; sed -n '2300,2370p' "$C/mgmt/rlm_domain.c"
echo "=== callers"; grep -rn "rlmDomainInit\|rlmDomainSendCmd\|rlmDomainSetDomain\|rlmDomainSendPassive" "$C" --include=*.c | head -20
