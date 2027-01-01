#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'timeout 3 aplay -D hw:0,0 --dump-hw-params /dev/zero 2>&1 | head -30; echo ---; ls /proc/asound/card0/pcm0p/sub0/ 2>&1; echo ---; cat /proc/asound/card0/pcm0p/sub0/hw_params 2>&1; echo ---; grep -n "mt6789\|sound" /proc/asound/cards'
