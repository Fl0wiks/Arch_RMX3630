#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
echo "===== userdata head hash ====="
$R 'dd if=/dev/sdc71 bs=1M count=16 status=none | sha256sum'
echo "===== fs label / created ====="
$R 'dumpe2fs -h /dev/sdc71 2>/dev/null | grep -E "volume name|Filesystem created|Block count|Free blocks"'
echo "===== by-name ====="
$R 'ls -la /dev/block/by-name/ 2>&1 | head -30'
echo "===== partitions ====="
$R 'grep -E "sdc(1|34|70|71) " /proc/partitions 2>&1'
echo "===== usb modules ====="
$R 'lsmod | grep -E "musb|composite|configfs|udc" 2>&1; ls /sys/class/udc/ 2>&1; cat /sys/class/udc/*/state 2>&1'
echo "===== done ====="
