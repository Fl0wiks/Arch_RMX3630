#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'cat /usr/local/sbin/rmx3630-start-pulse-sink; echo ---; aplay -l 2>&1 | head; echo ---; ls /sys/class/sound/ 2>&1; cat /proc/asound/cards 2>&1'
