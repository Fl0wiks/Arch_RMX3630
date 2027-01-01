#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
cat > /tmp/pf_test.sh <<'EOF'
#!/bin/sh
exec >/root/pf_test.log 2>&1
echo "start $(date)"
echo "power state: $(cat /proc/gpufreqv2/mfgsys_power_control)"
echo power_on > /proc/gpufreqv2/mfgsys_power_control
echo "after power_on: $(cat /proc/gpufreqv2/mfgsys_power_control)"
rm -f /root/pf_dmesg.log
(while true; do dmesg | tail -8 >> /root/pf_dmesg.log; sync; sleep 0.5; done) &
LOG=$!
echo "modprobe start $(date)"
modprobe panfrost
echo "modprobe rc=$? $(date)"
sleep 3
dmesg | tail -80 >> /root/pf_dmesg.log
sync
kill $LOG
echo "done $(date)"
EOF
cat /tmp/pf_test.sh | $R 'cat > /root/pf_test.sh && chmod +x /root/pf_test.sh && echo uploaded'
echo "===== run test (timeout 25s) ====="
$R 'timeout 25 sh /root/pf_test.sh; echo outer_rc=$?; echo ---testlog---; cat /root/pf_test.log; echo ---dmesglog---; tail -60 /root/pf_dmesg.log 2>&1; echo ---state---; lsmod | grep -E "panfrost|gpu_sched"; ls -la /sys/class/drm/ | grep -E "render|card"; ls -la /sys/bus/platform/devices/13000000.mali/driver 2>&1; cat /proc/gpufreqv2/gpufreq_status | grep -E "GPU-Power"'
echo "===== done ====="
