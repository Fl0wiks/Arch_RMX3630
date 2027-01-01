#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
LOCAL="$HOME/rmx3630-build/testmod/gpufreq_test2.ko"
timeout 15 $R 'echo alive; uptime; lsmod | grep -E "gpufreq_test|panfrost"' || { echo "phone not reachable"; exit 1; }
cat "$LOCAL" | $R 'cat > /root/gpufreq_test2.ko && ls -la /root/gpufreq_test2.ko'
echo "===== power off then power on (no commit), read GPU_ID ====="
timeout 20 $R 'rmmod gpufreq_test 2>/dev/null; rmmod gpufreq_test2 2>/dev/null; echo power_off > /proc/gpufreqv2/mfgsys_power_control 2>/dev/null; echo power_on > /proc/gpufreqv2/mfgsys_power_control; cat /proc/gpufreqv2/mfgsys_power_control; timeout 10 insmod /root/gpufreq_test2.ko; echo insmod_rc=$?; sleep 1; dmesg | tail -15' || echo "hung (phone may reboot)"
echo "===== done ====="
