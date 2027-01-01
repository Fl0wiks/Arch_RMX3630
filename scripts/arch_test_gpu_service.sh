#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'rmmod panfrost 2>/dev/null; echo power_off > /proc/gpufreqv2/mfgsys_power_control 2>/dev/null; : > /run/rmx3630-gpu.log; systemctl restart rmx3630-gpu; sleep 2; systemctl status rmx3630-gpu --no-pager -l | head -15; echo ---log---; cat /run/rmx3630-gpu.log; echo ---drm---; ls -la /sys/class/drm/ | grep -E "render|card1"; ls -la /dev/dri/'
