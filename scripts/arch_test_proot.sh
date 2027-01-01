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

echo "=== uname ==="
run /usr/bin/uname -a
echo "=== pacman -Q count ==="
run /usr/bin/pacman -Q | wc -l
echo "=== pacman -Q sample ==="
run /usr/bin/pacman -Q | head -20
echo "=== pacman -Sy ==="
run /usr/bin/pacman -Sy --noconfirm 2>&1 | tail -20
echo "=== pacman -Ss sway ==="
run /usr/bin/pacman -Ss '^sway$' 2>&1 | head -5
