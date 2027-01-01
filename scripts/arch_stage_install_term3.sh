#!/usr/bin/env bash
set -uo pipefail
base="$HOME/rmx3630-arch"
tools="$base/tools/root"
export LD_LIBRARY_PATH="$tools/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export PROOT_NO_SECCOMP=1
PROOT="$tools/usr/bin/proot"
QEMU="$tools/usr/bin/qemu-aarch64"
R="$base/rootfs"
ap="$base/work/askpass.sh"
export SSH_ASKPASS="$ap" SSH_ASKPASS_REQUIRE=force DISPLAY=:0
SCP="scp -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR -o PreferredAuthentications=password -o PubkeyAuthentication=no"
rm -f "$R/var/cache/pacman/pkg/"*.part
$SCP "root@192.168.0.105:/var/cache/pacman/pkg/vte-common-0.84.2-1-aarch64.pkg.tar.xz" "$R/var/cache/pacman/pkg/vte-common-0.84.2-1-aarch64.pkg.tar.xz" 2>&1
run() { "$PROOT" -0 -r "$R" -q "$QEMU" -b /proc -b /sys -b /dev -w / "$@"; }
rm -f "$R/var/lib/pacman/db.lck"
echo "=== pacman -U ==="
run /usr/bin/pacman -U --noconfirm \
  /var/cache/pacman/pkg/libgtop-2.41.5-1-aarch64.pkg.tar.xz \
  /var/cache/pacman/pkg/simdutf-9.3.3-1-aarch64.pkg.tar.xz \
  /var/cache/pacman/pkg/vte-common-0.84.2-1-aarch64.pkg.tar.xz \
  /var/cache/pacman/pkg/vte4-0.84.2-1-aarch64.pkg.tar.xz \
  /var/cache/pacman/pkg/gnome-console-51.0-1-aarch64.pkg.tar.xz \
  /var/cache/pacman/pkg/wireless-regdb-2026.09.03-1-any.pkg.tar.xz 2>&1 | tail -30
echo "=== verify ==="
run /usr/bin/pacman -Q gnome-console wireless-regdb vte4 libgtop 2>&1
ls -la "$R/usr/lib/firmware/" 2>&1 | head -6
ls -la "$R/usr/share/applications/" | grep -i -E "console|kgx|terminal"
