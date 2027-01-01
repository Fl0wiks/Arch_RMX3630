#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity
echo "===== wmt_core.c 2052-2165 hw_rst"
sed -n '2052,2165p' "$C/common/common_main/core/wmt_core.c"
echo "===== wmt_core.c 3395-3460 wlan_probe"
sed -n '3395,3460p' "$C/common/common_main/core/wmt_core.c"
echo "===== wmt_core.c 3540-3600"
sed -n '3540,3600p' "$C/common/common_main/core/wmt_core.c"
