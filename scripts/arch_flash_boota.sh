#!/usr/bin/env bash
set -uo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
IMG=/mnt/a/LinuxRMX3630/dist/arch/boot_a.img
echo "local hash: $(sha256sum "$IMG")"
timeout 15 $R 'echo alive; uptime' || { echo "phone not reachable"; exit 1; }
timeout 180 bash -c "cat '$IMG' | $R 'cat > /root/boot_a.img'"
timeout 30 $R 'ls -la /root/boot_a.img; sha256sum /root/boot_a.img'
timeout 60 $R 'dd if=/root/boot_a.img of=/dev/sdc34 bs=4M conv=fsync status=none && sync && echo dd_ok; sha256sum /dev/sdc34'
