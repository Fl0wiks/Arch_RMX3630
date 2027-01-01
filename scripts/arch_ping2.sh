#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
timeout 20 $R 'echo alive; uptime; cat /proc/loadavg; dmesg | tail -5'
echo "ssh_rc=$?"
