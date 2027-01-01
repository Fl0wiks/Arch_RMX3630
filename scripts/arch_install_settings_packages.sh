#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch"
R="$base/rootfs"
tools="$base/tools/root"
export LD_LIBRARY_PATH="$tools/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export PROOT_NO_SECCOMP=1
rm -f "$R/var/lib/pacman/db.lck"
rm -rf "$R/host-rootfs"
run() {
    "$tools/usr/bin/proot" -0 -r "$R" -q "$tools/usr/bin/qemu-aarch64" \
        -b /proc -b /sys -b /dev -b /run -b /etc/resolv.conf:/etc/resolv.conf -w / "$@"
}
echo "=== installing Settings packages into staging rootfs ==="
run /usr/bin/pacman -S --noconfirm --needed gnome-control-center bluez-utils modemmanager wlr-randr
rc=$?
echo "pacman_rc=$rc"
run /usr/bin/pacman -Q gnome-control-center bluez-utils modemmanager wlr-randr
run /usr/bin/pacman -Q | wc -l
exit "$rc"
