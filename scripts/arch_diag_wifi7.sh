#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'journalctl -b -k --no-pager 2>&1 | grep "MTK-WIFI" | tail -40; echo ====; journalctl -b -k --no-pager 2>&1 | grep -E "19:37:10" | grep -nE "wmt_func_wifi_off|wmt_func_wifi_on|MTK-WIFI|wlanProbe|wlanRemove|WIFI_write|WMT turn" | head -30; echo ====; journalctl -b -k --no-pager 2>&1 | grep -B5 -A2 "wmt_func_wifi_off" | head -40'
