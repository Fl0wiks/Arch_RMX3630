#!/usr/bin/env bash
set -uo pipefail
export LD_LIBRARY_PATH="$HOME/rmx3630-arch/tools/root/usr/lib/x86_64-linux-gnu"
Q="$HOME/rmx3630-arch/tools/root/usr/bin/qemu-aarch64"
B="$HOME/rmx3630-build/qemu-test/bin/busybox.static"
"$Q" "$B" --help 2>&1 | head -3
echo "=== applets ==="
"$Q" "$B" --list | tr '\n' ' ' | head -c 3000
echo
echo "=== needed ==="
"$Q" "$B" --list | grep -E '^(switch_root|insmod|mdev|modprobe|mount|sh|nc|ip|sleep|reboot|awk|grep|cat|mknod|chmod|chown|mkdir|rm|printf|echo|dmesg|setsid|cttyhack)$' | tr '\n' ' '
echo
