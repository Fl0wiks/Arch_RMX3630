#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch"
R="$base/rootfs"
tools="$base/tools/root"
export LD_LIBRARY_PATH="$tools/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export PROOT_NO_SECCOMP=1
echo "=== gnome-shell --help ==="
timeout 60 "$tools/usr/bin/proot" -0 -r "$R" -q "$tools/usr/bin/qemu-aarch64" -b /proc -b /sys -b /dev -w / /usr/bin/gnome-shell --help 2>&1 | head -40
echo "=== mutter --help ==="
timeout 60 "$tools/usr/bin/proot" -0 -r "$R" -q "$tools/usr/bin/qemu-aarch64" -b /proc -b /sys -b /dev -w / /usr/bin/mutter --help 2>&1 | head -40
echo "=== done ==="
