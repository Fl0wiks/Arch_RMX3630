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
echo "=== installed rel ==="
run /usr/bin/pacman -Q | grep -i -E "kgx|console|terminal|foot|vte|adwaita|wireless|regdb|samba|smb|avahi|umtp|mtp|gvfs|nautilus|xdg|mesa|wayland" | head -40
echo "=== search kgx ==="
run /usr/bin/pacman -Ss '^kgx$' 2>&1 | head -5
echo "=== search foot ==="
run /usr/bin/pacman -Ss '^foot$' 2>&1 | head -5
echo "=== search gnome-terminal ==="
run /usr/bin/pacman -Ss '^gnome-terminal$' 2>&1 | head -5
echo "=== search umtp ==="
run /usr/bin/pacman -Ss 'umtp|mtp' 2>&1 | head -20
echo "=== search samba ==="
run /usr/bin/pacman -Ss '^samba$' 2>&1 | head -5
echo "=== search wireless-regdb ==="
run /usr/bin/pacman -Ss 'wireless-regdb' 2>&1 | head -5
echo "=== pacman.conf repos ==="
grep -v '^#' "$R/etc/pacman.conf" | grep -v '^$' | head -30
