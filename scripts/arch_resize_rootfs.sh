#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'echo before:; df -h /; which resize2fs; resize2fs /dev/sdc71 2>&1 | tail -10; echo after:; df -h /; cat /proc/loadavg'
