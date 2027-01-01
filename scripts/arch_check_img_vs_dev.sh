#!/usr/bin/env bash
set -uo pipefail
img=/mnt/a/LinuxRMX3630/dist/arch/rootfs.img
echo "=== image paths ==="
for f in /etc/machine-id /etc/ssh/ssh_host_rsa_key /usr/local/bin/run-phosh-headless.sh /etc/systemd/system/rmx3630-phosh-direct.service /etc/systemd/system/rmx3630-gpu.service /etc/systemd/system/rmx3630-wifi.service /etc/ld.so.preload; do
    out=$(debugfs -R "stat $f" "$img" 2>&1)
    if echo "$out" | grep -q 'File not found'; then echo "MISSING $f"; else echo "OK $f: $(echo "$out" | grep -E 'Type:|Mode:|User:|Fast link dest' | tr '\n' ' ')"; fi
done
echo "=== image ls /etc/systemd/system rmx3630 ==="
debugfs -R 'ls -l /etc/systemd/system' "$img" 2>/dev/null | grep rmx3630
echo "=== image ls /usr/local/bin ==="
debugfs -R 'ls -l /usr/local/bin' "$img" 2>/dev/null
echo "=== host rootfs paths ==="
R="$HOME/rmx3630-arch/rootfs"
ls -la "$R/etc/machine-id" "$R/usr/local/bin/run-phosh-headless.sh" "$R/etc/systemd/system/rmx3630-phosh-direct.service" "$R/etc/systemd/system/rmx3630-gpu.service" 2>&1
