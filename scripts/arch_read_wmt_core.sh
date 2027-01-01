#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity
grep -rn "opfunc_hw_rst\|wmtd_worker_thread\|opid: 0x\|0x20" "$C/common/common_main/core/"*.c "$C/common/common_main/"*.c 2>/dev/null | head -40
echo ==== 
grep -rn "opfunc_wlan_probe\|WMTDRV_TYPE_WIFI\|func(3)" "$C/common/common_main/core/"*.c 2>/dev/null | head -30
