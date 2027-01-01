#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch"
tools="$base/tools/root"
export LD_LIBRARY_PATH="$tools/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export PROOT_NO_SECCOMP=1
PROOT="$tools/usr/bin/proot"
QEMU="$tools/usr/bin/qemu-aarch64"
R="$base/rootfs"
run() { "$PROOT" -0 -r "$R" -q "$QEMU" -b /proc -b /sys -b /dev -w / "$@"; }
rm -f "$R/var/lib/pacman/db.lck"
echo "=== installed versions before ==="
run /usr/bin/pacman -Q gnome-console wireless-regdb vte4 libgtop 2>&1
echo "=== installing ==="
run /usr/bin/pacman -S --noconfirm --needed gnome-console wireless-regdb 2>&1 | tail -30
echo "rc=${PIPESTATUS[0]}"
echo "=== after ==="
run /usr/bin/pacman -Q gnome-console wireless-regdb vte4 libgtop 2>&1
ls -la "$R/usr/lib/firmware/" 2>&1 | head -6
ls -la "$R/usr/share/applications/" | grep -i -E "console|kgx|terminal"
