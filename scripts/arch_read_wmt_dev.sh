#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity
sed -n '925,975p' "$C/common/common_main/linux/wmt_dev.c"
