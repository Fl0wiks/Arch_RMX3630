#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
timeout 15 $R 'echo alive; uptime; dmesg | tail -20'
