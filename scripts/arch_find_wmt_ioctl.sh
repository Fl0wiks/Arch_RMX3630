#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity
grep -rn "LPBK_POWER_CTRL\|0x4004A007\|WMT_IOCTL_LPBK" "$C" --include=*.c --include=*.h | head -20
echo ==== 
K=~/rmx3630-build/kernel-pf
grep -rn "LPBK_POWER_CTRL\|0x4004A007" "$K/drivers/misc/mediatek" 2>/dev/null | head -20
