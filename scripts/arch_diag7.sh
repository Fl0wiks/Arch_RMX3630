#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
echo "===== load-gpu script ====="
$R 'cat /usr/local/sbin/rmx3630-load-gpu 2>&1'
echo "===== gpu service unit ====="
$R 'cat /etc/systemd/system/rmx3630-gpu.service 2>&1'
echo "===== dmesg panfrost/mali ====="
$R 'dmesg 2>/dev/null | grep -iE "panfrost|mali|gpu_sched|gpu-sched|drm_dev|render" | tail -80'
echo "===== drm class ====="
$R 'ls -la /sys/class/drm/ 2>&1; echo ---; ls -la /dev/dri/ 2>&1; echo ---; cat /sys/class/drm/version 2>&1'
echo "===== platform devices ====="
$R 'ls -la /sys/bus/platform/devices/13000000.mali/ 2>&1 | head -20; echo ---; cat /sys/bus/platform/devices/13000000.mali/driver_override 2>&1; ls -la /sys/bus/platform/devices/13000000.mali/driver 2>&1'
echo "===== done ====="
