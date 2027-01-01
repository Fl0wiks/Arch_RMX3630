#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
echo "===== gpufreq module strings ====="
$R 'M=/lib/modules/5.10.209-android12-9-o-gae960139474e/extra/rmx3630-gpu/mtk_gpufreq_mt6789.ko; ls -la $M; strings $M 2>/dev/null | grep -iE "clk|mali|mfg|13000000" | head -40'
echo "===== clkdev debugfs ====="
$R 'ls /sys/kernel/debug/clk/ | grep -iE "dev|lookup|clkdev"; cat /sys/kernel/debug/clk/clk_summary 2>/dev/null | grep -i "mfgcfg_bg3d"'
echo "===== done ====="
