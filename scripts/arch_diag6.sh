#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
echo "===== gpu service ====="
$R 'systemctl status rmx3630-gpu --no-pager -l 2>&1 | head -30'
echo "===== gpu log ====="
$R 'cat /run/rmx3630-gpu.log 2>&1 | tail -40'
echo "===== journal gpu ====="
$R 'journalctl -b -u rmx3630-gpu --no-pager 2>&1 | tail -40'
echo "===== dmesg gpu/panfrost ====="
$R 'dmesg 2>/dev/null | grep -iE "panfrost|gpu-sched|gpu_sched|mali|mediatek-drm|mtk_drm|drm" | tail -60'
echo "===== lsmod gpu ====="
$R 'lsmod | grep -iE "panfrost|gpu|mali|ged|tinysys|ssc|mcupm|fhctl|gpueb" 2>&1'
echo "===== failed ====="
$R 'systemctl --failed --no-pager 2>&1'
echo "===== done ====="
