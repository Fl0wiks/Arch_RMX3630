#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
echo "===== power on MFGSYS ====="
$R 'echo power_on > /proc/gpufreqv2/mfgsys_power_control; echo rc=$?; cat /proc/gpufreqv2/mfgsys_power_control; grep -E "GPU-Power|GPU-OPP" /proc/gpufreqv2/gpufreq_status'
echo "===== reload panfrost ====="
$R 'rmmod panfrost 2>&1; modprobe panfrost 2>&1; echo modprobe_rc=$?; sleep 2; echo ---dmesg---; dmesg | tail -40; echo ---drm---; ls -la /sys/class/drm/ | grep -E "render|card"; echo ---driver---; ls -la /sys/bus/platform/devices/13000000.mali/driver 2>&1'
echo "===== done ====="
