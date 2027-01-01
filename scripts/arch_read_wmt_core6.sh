#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity
sed -n '70,95p' "$C/common/common_main/core/include/wmt_lib.h"
echo ==== opid enum
grep -n "WMT_OPID_FUNC_ON\|WMT_OPID_FUNC_OFF\|WMT_OPID_WLAN_PROBE\|WMT_OPID_WLAN_REMOVE\|WMT_OPID_HW_RST" "$C/common/common_main/core/include/wmt_core.h"
sed -n '/typedef enum _ENUM_WMT_OPID_T/,/} ENUM_WMT_OPID_T/p' "$C/common/common_main/core/include/wmt_core.h" | head -60
echo ==== wmt_ctrl trg assert
grep -n "WMT_CTRL_TRG_ASSERT" "$C/common/common_main/core/wmt_ctrl.c" "$C/common/common_main/core/wmt_core.c" | head
sed -n '/WMT_CTRL_TRG_ASSERT/,/break/p' "$C/common/common_main/core/wmt_ctrl.c" | head -40
