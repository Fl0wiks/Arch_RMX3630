#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity
sed -n '640,800p' "$C/common/common_main/core/wmt_func.c"
