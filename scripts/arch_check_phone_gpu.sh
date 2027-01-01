#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
echo "===== services ====="
$R 'systemctl is-active rmx3630-gpu.service rmx3630-phosh-direct.service 2>&1; systemctl status rmx3630-gpu.service --no-pager -l 2>&1 | head -20'
echo "===== modules ====="
$R 'lsmod | grep -E "panfrost|gpu_sched|mali|ged"; echo ---; find /lib/modules -name "panfrost.ko" -o -name "gpu-sched.ko" 2>/dev/null; echo ---; cat /run/rmx3630-gpu.log 2>&1 | tail -20'
echo "===== done ====="
