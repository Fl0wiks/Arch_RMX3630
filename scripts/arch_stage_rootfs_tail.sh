#!/usr/bin/env bash
set -euo pipefail
img=/mnt/a/LinuxRMX3630/dist/arch/rootfs.img
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
echo "start $(date)"
cat "$img" | $R "dd of=/dev/sdc71 bs=4M seek=4096 conv=fsync"
echo "dd done $(date)"
$R "sync; dd if=/dev/sdc71 bs=4M skip=4096 count=1088 status=none | sha256sum"
echo "verify done $(date)"
