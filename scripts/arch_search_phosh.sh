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
echo "=== phosh search ==="
run /usr/bin/pacman -Ss phosh | head -40
echo "=== squeekboard search ==="
run /usr/bin/pacman -Ss squeekboard | head -20
echo "=== phosh-osk-provider provides ==="
run /usr/bin/pacman -Ss 'osk' | head -20
echo "=== phosh dry run ==="
run /usr/bin/pacman -S --print --noconfirm phosh squeekboard 2>&1 | head -60
