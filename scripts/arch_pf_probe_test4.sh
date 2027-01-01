#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
MODDIR=/lib/modules/5.10.209-android12-9-o-gae960139474e/extra/rmx3630-panfrost
LOCAL="$HOME/rmx3630-build/out-pf61/drivers/gpu/drm/panfrost/panfrost.ko"
echo "===== upload new panfrost.ko ====="
cat "$LOCAL" | $R "cat > $MODDIR/panfrost.ko.new && mv $MODDIR/panfrost.ko.new $MODDIR/panfrost.ko && sha256sum $MODDIR/panfrost.ko"
cat /mnt/a/LinuxRMX3630/scripts/pf_test_phone3.sh | $R 'cat > /root/pf_test3.sh && chmod +x /root/pf_test3.sh && wc -c /root/pf_test3.sh'
echo "===== run test ====="
$R 'rm -f /root/pf_test3.log /root/pf_dmesg.log; setsid sh /root/pf_test3.sh < /dev/null > /dev/null 2>&1 & echo started'
sleep 8
timeout 15 $R 'echo alive; uptime; echo ---testlog---; cat /root/pf_test3.log 2>&1; echo ---dmesglog---; tail -60 /root/pf_dmesg.log 2>&1; echo ---state---; lsmod | grep -E "panfrost|gpu_sched"; ls -la /sys/class/drm/ | grep -E "render|card"; ls -la /sys/bus/platform/devices/13000000.mali/driver 2>&1' || echo "check failed (phone may be rebooting)"
