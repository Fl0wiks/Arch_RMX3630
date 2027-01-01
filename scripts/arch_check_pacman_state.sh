#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch"
tools="$base/tools/root"
export LD_LIBRARY_PATH="$tools/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export PROOT_NO_SECCOMP=1
PROOT="$tools/usr/bin/proot"
QEMU="$tools/usr/bin/qemu-aarch64"
R="$base/rootfs"
rm -f "$R/var/lib/pacman/db.lck"
rm -rf "$R/host-rootfs"
run() {
    "$PROOT" -0 -r "$R" -q "$QEMU" -b /proc -b /sys -b /dev -w / "$@"
}
echo "=== pacman -Q count ==="
run /usr/bin/pacman -Q | wc -l
echo "=== pacman -Dk ==="
run /usr/bin/pacman -Dk 2>&1 | tail -10
echo "=== pacman -Q systemd ==="
run /usr/bin/pacman -Q systemd pacman glibc 2>&1
echo "=== /run dir ==="
ls -la "$R/run" | head
