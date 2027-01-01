#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
LOCAL="$HOME/rmx3630-build/testmod/gpufreq_test.ko"
echo "===== check phone ====="
timeout 15 $R 'echo alive; uptime; lsmod | grep -E "panfrost|gpu_sched"' || { echo "phone not reachable"; exit 1; }
echo "===== upload test module ====="
cat "$LOCAL" | $R 'cat > /root/gpufreq_test.ko && ls -la /root/gpufreq_test.ko && sha256sum /root/gpufreq_test.ko'
echo "===== insmod test ====="
timeout 20 $R 'rmmod panfrost 2>/dev/null; echo 0 > /proc/sys/kernel/panic_on_oops; echo 0 > /proc/sys/kernel/panic; timeout 10 insmod /root/gpufreq_test.ko; echo insmod_rc=$?; sleep 1; dmesg | tail -30' || echo "insmod command hung (phone may reboot)"
echo "===== done ====="
