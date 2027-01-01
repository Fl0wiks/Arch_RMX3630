#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'journalctl -b -k --no-pager 2>&1 | sed -n "9740,10080p" | grep -vE "\[wlan\]" | head -120'
