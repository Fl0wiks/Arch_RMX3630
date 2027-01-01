#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
echo "===== drivers dirs ====="
$R 'echo "mali:"; ls -la /sys/bus/platform/drivers/mali/ 2>&1; echo "panfrost:"; ls -la /sys/bus/platform/drivers/panfrost/ 2>&1; echo "ged:"; ls -la /sys/bus/platform/drivers/ged/ 2>&1'
echo "===== mali device ====="
$R 'cat /sys/bus/platform/devices/13000000.mali/driver_override 2>&1; echo; ls -la /sys/bus/platform/devices/13000000.mali/ 2>&1 | grep -E "driver|supplier|consumer"'
echo "===== dmesg mali_kbase/panfrost full ====="
$R 'dmesg 2>/dev/null | grep -iE "mali_kbase|kbase|panfrost|mali " | tail -40'
echo "===== lsmod mali/panfrost ====="
$R 'lsmod | grep -E "^(mali|panfrost|gpu_sched|ged)"'
echo "===== done ====="
