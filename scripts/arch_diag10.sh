#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
echo "===== modinfo panfrost ====="
$R 'modinfo panfrost 2>&1 | head -20'
echo "===== modinfo mali ====="
$R 'modinfo mali_kbase_mt6789 2>&1 | head -20'
echo "===== dt compatible ====="
$R 'tr "\0" " " < /sys/firmware/devicetree/base/soc/mali@13000000/compatible 2>&1; echo; cat /sys/bus/platform/devices/13000000.mali/modalias 2>&1'
echo "===== try manual bind ====="
$R 'echo 13000000.mali > /sys/bus/platform/drivers/panfrost/bind 2>&1; echo "bind rc=$?"; dmesg 2>/dev/null | tail -15; ls -la /sys/bus/platform/devices/13000000.mali/driver 2>&1; ls -la /sys/class/drm/ 2>&1 | grep -E "render|card"'
echo "===== done ====="
