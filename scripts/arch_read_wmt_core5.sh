#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity
sed -n '85,130p' "$C/common/common_main/core/include/wmt_core.h"
echo ==== wmt_lib_trigger_assert
grep -n "wmt_lib_trigger_assert\b\|wmt_lib_trigger_assert(" "$C/common/common_main/core/wmt_lib.c" | head
sed -n '/^INT32 wmt_lib_trigger_assert(/,/^}/p' "$C/common/common_main/core/wmt_lib.c" | head -80
echo ==== trigger_assert_keyword
sed -n '/^INT32 wmt_lib_trigger_assert_keyword(/,/^}/p' "$C/common/common_main/core/wmt_lib.c" | head -80
