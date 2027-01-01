#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
echo "===== kallsyms gpu power symbols ====="
$R 'grep -iE "mtk_gpufreq|ged_|gpu_power|mfg|gpu_eb|gpueb" /proc/kallsyms 2>/dev/null | grep -iE " T | t " | head -60'
echo "===== pm genpd ====="
$R 'cat /sys/kernel/debug/pm_genpd/pm_genpd_summary 2>&1 | grep -iE "mfg|gpu|mali|domain" | head -30'
echo "===== clk summary ====="
$R 'grep -iE "mfg|gpu" /sys/kernel/debug/clk/clk_summary 2>&1 | head -20'
echo "===== gpufreq/ged devices ====="
$R 'ls -la /sys/bus/platform/devices/ | grep -iE "gpufreq|ged|mali|mfg"; echo ---; ls /sys/bus/platform/devices/13fbf000.gpufreq/ 2>&1 | head -30; echo ---; cat /sys/bus/platform/devices/13fbf000.gpufreq/power/runtime_status 2>&1; cat /sys/bus/platform/devices/soc:ged/power/runtime_status 2>&1'
echo "===== dmesg gpu boot ====="
$R 'dmesg | grep -iE "gpufreq|ged|mali|gpu" | head -80'
echo "===== done ====="
