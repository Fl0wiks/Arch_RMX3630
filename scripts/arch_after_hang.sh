#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'echo ---uptime---; uptime; echo ---ps---; ps aux | grep -E "phosh|phoc|grim|squeek" | grep -v grep; echo ---screen---; ls -la /tmp/screen.png 2>&1; echo ---dmesg-panfrost---; dmesg | grep -iE "panfrost|mali|gpu|drm" | tail -40; echo ---gpu-log---; cat /run/rmx3630-gpu.log; echo ---gpufreq---; cat /proc/gpufreqv2/mfgsys_power_control; echo ---load---; cat /proc/loadavg'
