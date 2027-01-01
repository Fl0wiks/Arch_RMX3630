#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
echo "===== gpufreqv2 files ====="
$R 'for f in /proc/gpufreqv2/*; do echo "== $f =="; cat "$f" 2>&1 | head -20; done'
echo "===== ged hal ====="
$R 'ls -la /sys/kernel/debug/ged/hal/ 2>&1; for f in /sys/kernel/debug/ged/hal/*; do echo "== $f =="; head -c 500 "$f" 2>&1; echo; done'
echo "===== done ====="
