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
echo "=== pacman-key --list-keys ==="
run /usr/bin/pacman-key --list-keys 2>&1 | head -20
echo "=== gpg --list-keys ==="
run /usr/bin/gpg --homedir /etc/pacman.d/gnupg --list-keys 2>&1 | head -20
echo "=== gnupg dir ==="
ls -la "$R/etc/pacman.d/gnupg" | head -20
