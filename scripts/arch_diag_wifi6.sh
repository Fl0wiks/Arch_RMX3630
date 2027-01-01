#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'journalctl -b -k --no-pager 2>&1 | grep -E "MTK-WIFI|WIFI_write|WMT turn|WMT-FUNC|wmt_func_wifi|wlanRemove|wlanProbe:|opfunc_wlan_probe|wmt_func_ctrl|func_on|func_off" | tail -80'
