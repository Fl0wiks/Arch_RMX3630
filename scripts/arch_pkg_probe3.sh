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
echo "=== search console ==="
run /usr/bin/pacman -Ss 'console' 2>&1 | grep -E "^[a-z]+/|    " | head -20
echo "=== search terminal ==="
run /usr/bin/pacman -Ss 'terminal' 2>&1 | grep -E "^[a-z]+/" | head -20
echo "=== aur repo section ==="
awk '/\[aur\]/,0' "$R/etc/pacman.conf" | head -10
echo "=== mirrorlist ==="
cat "$R/etc/pacman.d/mirrorlist" | grep -v '^#' | grep -v '^$' | head
echo "=== cross gcc ==="
which aarch64-linux-gnu-gcc gcc make git curl 2>&1
echo "=== net ==="
curl -sI -m 10 https://github.com 2>&1 | head -3
echo "=== staging vendor firmware ==="
ls -la "$R/vendor/firmware/" 2>&1 | head -8
ls -la "$R/usr/lib/firmware/" 2>&1 | head -5
echo "=== staging fstab / mount ==="
cat "$R/etc/fstab" 2>&1
