#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'alsaucm -h 2>&1 | head -30; echo ---; alsaucm -c mt6789mt6366 list _verbs 2>&1; echo ---; alsaucm -c mt6789mt6366 dump 2>&1 | head -20; echo ---; cat /usr/share/alsa/ucm2/conf.d/mt6789-mt6366/mt6789-mt6366.conf'
