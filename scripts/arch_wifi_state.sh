#!/usr/bin/env bash
S=/mnt/a/LinuxRMX3630/scripts/arch_rssh.sh
bash "$S" 'echo == lsmod; lsmod | grep -E "wlan|wmt|conn|btif|mddp|cfg80211|oplus"; echo == svc; systemctl status rmx3630-wifi --no-pager -l 2>&1 | head -25; echo == ps; ps aux | grep -E "wmt|wifi" | grep -v grep; echo == nodes; ls -l /dev/wmt* /dev/stpwmt 2>&1; echo == fwlog; tail -20 /run/rmx3630-wmt-launcher.log 2>&1' 2>&1
