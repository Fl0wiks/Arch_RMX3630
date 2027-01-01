#!/usr/bin/env bash
set -euo pipefail
R="bash /mnt/a/LinuxRMX3630/scripts/arch_rssh.sh"
img=/home/ssbul/rmx3630-arch/out/boot_a_flasher.img
echo "=== create flag ==="
$R "touch /rmx3630-apply-tail-image && ls -la /rmx3630-apply-tail-image"
echo "=== write flasher boot_a ==="
cat "$img" | $R "dd of=/dev/sdc34 bs=4M conv=fsync"
echo "=== verify boot_a ==="
$R "sync; dd if=/dev/sdc34 bs=4M count=16 status=none | sha256sum"
echo "=== reboot ==="
$R "sync; reboot -f" || true
echo "=== done ==="
