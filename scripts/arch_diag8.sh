#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
echo "===== mali device state ====="
$R 'cat /sys/bus/platform/devices/13000000.mali/waiting_for_supplier 2>&1; ls -la /sys/bus/platform/devices/13000000.mali/driver 2>&1; echo ---; ls -la /sys/bus/platform/drivers/panfrost/ 2>&1; echo ---; ls -la /sys/bus/platform/drivers/ | grep -iE "mali|panfrost|ged|kbase"'
echo "===== ged device state ====="
$R 'ls -la /sys/bus/platform/devices/soc:ged/ 2>&1 | head -20; echo ---; cat /sys/bus/platform/devices/soc:ged/waiting_for_supplier 2>&1; ls -la /sys/bus/platform/devices/soc:ged/driver 2>&1; echo ---; ls -la /sys/bus/platform/drivers/ | grep -iE "ged|gpueb|mali"'
echo "===== dmesg ged/mali ====="
$R 'dmesg 2>/dev/null | grep -iE "ged|gpueb|mali|panfrost|deferred|supplier|13000000" | tail -80'
echo "===== debugfs deferred ====="
$R 'mount -t debugfs none /sys/kernel/debug 2>/dev/null; cat /sys/kernel/debug/devices_deferred 2>&1 | head -20'
echo "===== done ====="
