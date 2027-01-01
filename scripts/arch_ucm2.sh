#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'ls -la /usr/share/alsa/ucm2/conf.d/ /usr/share/alsa/ucm2/conf.d/mt6789-mt6366 2>&1; echo ---hifi---; cat /usr/share/alsa/ucm2/mt6789mt6366/HiFi.conf; echo ---alsaucm1---; alsaucm -c mt6789mt6366 list 2>&1 | head -20; echo ---alsaucm2---; alsaucm -c platform-soc_sound list 2>&1 | head -10; echo ---pulse-proc---; ps aux | grep -E "pulseaudio|pipewire" | grep -v grep; echo ---sink-svc---; systemctl show rmx3630-pulse-sink -p ActiveState,SubState,NRestarts,ExecMainStatus 2>&1'
