#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'echo ---by-name---; ls -la /dev/block/by-name/ 2>&1 | head -40; echo ---sdc34---; ls -la /dev/sdc34 /dev/sdc33 /dev/sdc35 2>&1; echo ---sizes---; cat /sys/block/sdc/sdc34/size /sys/block/sdc/sdc71/size 2>&1; echo ---flag---; ls -la /rmx3630-apply-tail-image 2>&1; echo ---cmdline---; cat /proc/cmdline'
