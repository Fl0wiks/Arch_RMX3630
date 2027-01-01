#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
echo "===== clk summary gpu/mali ====="
$R 'grep -iE "mali|gpu|mfgsys|mfg" /sys/kernel/debug/clk/clk_summary 2>&1 | head -30'
echo "===== clkdev / devices ====="
$R 'ls /sys/kernel/debug/clk/ 2>&1 | head; cat /sys/kernel/debug/devices_deferred 2>&1 | head -20'
echo "===== opp table in DT ====="
$R 'ls /sys/firmware/devicetree/base/soc/mali@13000000/operating-points-v2 2>&1; find /sys/firmware/devicetree/base -maxdepth 3 -name "opp-table*" 2>/dev/null | head'
echo "===== gpufreq module params ====="
$R 'ls /sys/module/mtk_gpufreq_mt6789/parameters/ 2>&1; dmesg | grep -iE "gpufreq|mali|ged" | tail -30'
echo "===== done ====="
