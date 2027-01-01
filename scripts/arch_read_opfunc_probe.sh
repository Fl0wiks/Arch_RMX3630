#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity/common/common_main/core/wmt_core.c
sed -n '3409,3545p' "$C"
