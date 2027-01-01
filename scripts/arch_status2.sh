#!/usr/bin/env bash
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
$R 'echo ---gpu-service---; cat /etc/systemd/system/rmx3630-gpu.service; echo ---phosh-service---; cat /etc/systemd/system/rmx3630-phosh-direct.service; echo ---load-script---; cat /usr/local/sbin/rmx3630-load-gpu; echo ---proc---; ls -la /proc/gpufreqv2/ 2>&1; cat /proc/gpufreqv2/mfgsys_power_control 2>&1'
