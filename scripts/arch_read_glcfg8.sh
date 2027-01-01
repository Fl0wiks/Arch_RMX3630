#!/usr/bin/env bash
C=~/rmx3630-build/vendor-src/vendor/mediatek/kernel_modules/connectivity/wlan/core/gen4m
grep -rn "oplusGetActiveDomainInfo\|oplusSendPassiveDomainInfo" "$C" --include=*.c --include=*.h | head -20
echo ==== stock files?
find ~/rmx3630-arch/stock -iname "*channel*.cfg" -o -iname "wifisar.cfg" -o -iname "txpowerctrl.cfg" -o -iname "wifi.cfg" 2>/dev/null | head -20
echo ==== pmos
find ~/rmx3630-arch /mnt/a/rmx3630_work -iname "wifi_active_channel.cfg" -o -iname "wifi_passive_channel.cfg" 2>/dev/null | head
