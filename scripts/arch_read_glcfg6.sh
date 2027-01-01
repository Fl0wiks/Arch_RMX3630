#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity/wlan/core/gen4m
grep -rn "get_active_channel_cfg\|get_passive_channel_cfg" "$C" --include=*.c --include=*.h | head -20
echo ====
grep -rn "oplus_rlm_domain_init\|rlmDomainInit\|domain_init" "$C" --include=*.c | head -20
