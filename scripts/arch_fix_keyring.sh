#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch"
tools="$base/tools/root"
export LD_LIBRARY_PATH="$tools/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export PROOT_NO_SECCOMP=1
PROOT="$tools/usr/bin/proot"
QEMU="$tools/usr/bin/qemu-aarch64"
R="$base/rootfs"
run() {
    "$PROOT" -0 -r "$R" -q "$QEMU" -b /proc -b /sys -b /dev -b /run -w / "$@"
}
echo "=== gnupg dir ==="
ls -la "$R/etc/pacman.d/" "$R/etc/pacman.d/gnupg" 2>&1 | head -30
echo "=== keyrings ==="
ls -la "$R/usr/share/pacman/keyrings/" 2>&1
echo "=== pacman-key --init ==="
run /usr/bin/pacman-key --init 2>&1 | tail -5
echo "=== populate archlinuxarm ==="
run /usr/bin/pacman-key --populate archlinuxarm 2>&1 | tail -5
echo "=== populate archlinux ==="
run /usr/bin/pacman-key --populate archlinux 2>&1 | tail -5
echo "=== list keys ==="
run /usr/bin/pacman-key --list-keys 2>&1 | grep -E 'pub|uid' | head -10
