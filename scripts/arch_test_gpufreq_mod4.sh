#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
LOCAL="$HOME/rmx3630-build/testmod/gpufreq_test4.ko"
timeout 15 $R 'echo alive; uptime' || { echo "phone not reachable"; exit 1; }
cat "$LOCAL" | $R 'cat > /root/gpufreq_test4.ko && ls -la /root/gpufreq_test4.ko'
echo "===== power on, read all feature regs ====="
timeout 25 $R 'rmmod gpufreq_test4 2>/dev/null; echo power_off > /proc/gpufreqv2/mfgsys_power_control 2>/dev/null; echo power_on > /proc/gpufreqv2/mfgsys_power_control; cat /proc/gpufreqv2/mfgsys_power_control; timeout 10 insmod /root/gpufreq_test4.ko; echo insmod_rc=$?; sleep 1; dmesg | grep -E "t4:" | tail -40' || echo "hung (phone may reboot)"
echo "===== done ====="
