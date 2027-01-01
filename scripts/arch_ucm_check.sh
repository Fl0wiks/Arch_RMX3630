#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'ls -la /usr/share/alsa/ucm2/ 2>&1 | head -20; echo ---; find /usr/share/alsa/ucm2 -maxdepth 2 -name "*mt6789*" -o -maxdepth 2 -name "*soc_sound*" 2>&1 | head; echo ---; ls -la /usr/share/alsa/ucm2/mt6789mt6366/ 2>&1; echo ---; head -40 /usr/share/alsa/ucm2/mt6789mt6366/mt6789mt6366.conf 2>&1; echo ---udev---; udevadm info -q all -p /sys/class/sound/card0 2>&1 | grep -iE "NAME|ID_|SERIAL|PRODUCT" | head -20; echo ---log---; tail -20 /run/rmx3630-pulse-sink.log 2>&1'
