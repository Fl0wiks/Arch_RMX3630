#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'journalctl -b -k --no-pager 2>&1 | grep -E "19:34:0[7-9]|19:34:1[0-2]" | grep -E "wlan|WMT|wmt|WIFI" | grep -vE "asicFillCmdTxdInfo|secPrivacy|nicActivate|nicDeactivate|rlmReset" | head -80'
