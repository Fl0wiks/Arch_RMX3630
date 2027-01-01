#!/usr/bin/env bash
find ~/rmx3630-arch/stock -iname "wifi*.cfg" 2>/dev/null | head -20
echo ==== /etc/wifi/wifi.cfg
cat ~/rmx3630-arch/rootfs/etc/wifi/wifi.cfg 2>&1
echo ==== wifisar
head -30 ~/rmx3630-arch/rootfs/etc/wifi/wifisar.cfg 2>&1
