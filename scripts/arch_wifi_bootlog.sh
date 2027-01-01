#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'journalctl -b -u rmx3630-wifi --no-pager 2>&1 | head -80'
