#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
MODDIR=/lib/modules/5.10.209-android12-9-o-gae960139474e/extra/rmx3630-panfrost
LOCAL="$HOME/rmx3630-build/out-pf61/drivers/gpu/drm/panfrost/panfrost.ko"
echo "===== stop services and unload old panfrost ====="
$R "systemctl stop rmx3630-gpu.service rmx3630-phosh-direct.service 2>&1; rmmod panfrost 2>&1; rmmod gpu_sched 2>&1; lsmod | grep -E 'panfrost|gpu_sched' || echo 'unloaded'"
echo "===== backup and upload new panfrost.ko ====="
$R "cp -f $MODDIR/panfrost.ko $MODDIR/panfrost.ko.old 2>&1; ls -la $MODDIR"
cat "$LOCAL" | $R "cat > $MODDIR/panfrost.ko.new && mv $MODDIR/panfrost.ko.new $MODDIR/panfrost.ko && ls -la $MODDIR/panfrost.ko && sha256sum $MODDIR/panfrost.ko"
echo "===== run load-gpu ====="
$R "timeout 40 /usr/local/sbin/rmx3630-load-gpu; echo rc=\$?; echo ---log---; cat /run/rmx3630-gpu.log | tail -10; echo ---drm---; ls -la /sys/class/drm/ 2>&1 | grep -E 'render|card'; echo ---driver---; ls -la /sys/bus/platform/devices/13000000.mali/driver 2>&1; echo ---dmesg---; dmesg | tail -60"
echo "===== done ====="
