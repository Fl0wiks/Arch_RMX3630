#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
cat /mnt/a/LinuxRMX3630/scripts/pf_test_phone.sh | $R 'cat > /root/pf_test.sh && chmod +x /root/pf_test.sh && wc -c /root/pf_test.sh'
echo "===== start background test ====="
$R 'rm -f /root/pf_test.log /root/pf_dmesg.log; setsid sh /root/pf_test.sh < /dev/null > /dev/null 2>&1 & echo started'
sleep 8
echo "===== check after 8s ====="
timeout 15 $R 'echo alive; uptime; echo ---testlog---; cat /root/pf_test.log 2>&1; echo ---dmesglog---; tail -40 /root/pf_dmesg.log 2>&1; echo ---state---; lsmod | grep -E "panfrost|gpu_sched"; ls -la /sys/class/drm/ | grep -E "render|card"; ls -la /sys/bus/platform/devices/13000000.mali/driver 2>&1; cat /proc/gpufreqv2/gpufreq_status | grep -E "GPU-Power"' || echo "check failed (phone may be rebooting)"
echo "===== done ====="
