#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
echo "===== kallsyms mtk_gpufreq ====="
$R 'grep -E " (T|t) (mtk_gpufreq|ged_|mtk_gpu_hal|mtk_gpu_qos|gpufreq_)" /proc/kallsyms 2>/dev/null | head -80'
echo "===== kallsyms mfg power ====="
$R 'grep -iE " (T|t) .*(mfg|gpu).*(power|on|off|enable|disable|clk)" /proc/kallsyms 2>/dev/null | head -60'
echo "===== proc/sys gpu interfaces ====="
$R 'ls -la /proc/gpufreq* /sys/kernel/debug/ged* /sys/kernel/debug/gpufreq* /sys/module/ged/parameters 2>&1 | head -40; echo ---; ls /sys/kernel/debug/ | grep -iE "ged|gpu|mali|pm"'
echo "===== gpufreq device attrs ====="
$R 'ls /sys/devices/platform/soc/13fbf000.gpufreq/ 2>&1; echo ---; ls /sys/devices/platform/soc/soc:ged/ 2>&1'
echo "===== done ====="
