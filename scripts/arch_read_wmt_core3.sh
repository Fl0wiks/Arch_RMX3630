#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity
grep -rn "WMT_OPID_HW_RST\|wmt_lib_trigger_assert\|trigger_assert" "$C/common" --include=*.c --include=*.h | head -40
echo ==== timeout handler
sed -n '1410,1500p' "$C/common/common_main/core/wmt_lib.c"
