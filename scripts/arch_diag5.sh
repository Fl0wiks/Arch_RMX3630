#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
echo "===== block devices ====="
$R 'ls -la /dev/sdc* 2>&1 | head -20; echo ---; for d in /dev/sdc1 /dev/sdc34 /dev/sdc70 /dev/sdc71; do [ -b $d ] && echo "$d size=$(blockdev --getsize64 $d 2>/dev/null)"; done'
echo "===== boot_a magic ====="
$R 'dd if=/dev/sdc34 bs=8 count=1 status=none 2>/dev/null | od -An -c; echo; dd if=/dev/sdc34 bs=4096 count=1 status=none 2>/dev/null | strings | head -5'
echo "===== misc magic ====="
$R 'dd if=/dev/sdc1 bs=64 skip=32 count=1 status=none 2>/dev/null | od -An -c | head -4'
echo "===== new image markers ====="
$R 'ls -la /usr/lib/modules/5.10.209-android12-9-o-gae960139474e/extra/rmx3630-panfrost/panfrost.ko /usr/lib/modules/5.10.209-android12-9-o-gae960139474e/extra/rmx3630-gpu/ 2>&1 | head -8; ls /etc/systemd/system/rmx3630-gpu.service 2>&1'
echo "===== done ====="
