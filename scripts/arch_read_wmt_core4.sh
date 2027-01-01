#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity
sed -n '125,175p' "$C/common/common_main/core/include/wmt_core.h"
echo ==== MAX_FUNC_ON_TIME
grep -rn "MAX_FUNC_ON_TIME" "$C/common" | head
echo ==== trigger_assert
sed -n '400,470p' "$C/common/common_main/core/wmt_exp.c"
