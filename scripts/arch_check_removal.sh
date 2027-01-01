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
for p in linux-aarch64 linux-firmware linux-firmware-mediatek mkinitcpio mkinitcpio-busybox netctl dhcpcd net-tools; do
  echo "=== $p ==="
  run /usr/bin/pacman -Qi "$p" 2>/dev/null | grep -E '^(Name|Depends On|Required By|Installed Size)'
done
echo "=== stevia ==="
run /usr/bin/pacman -Si stevia | grep -E '^(Repository|Version|Depends|Provides|Conflicts)'
echo "=== squeekboard provides ==="
run /usr/bin/pacman -Si squeekboard | grep -E '^(Repository|Version|Depends|Provides)'
echo "=== phosh-osk-provider search ==="
run /usr/bin/pacman -F phosh-osk-provider 2>&1 | head -5
echo "=== libdrm files modetest ==="
run /usr/bin/pacman -Fl libdrm 2>/dev/null | grep -E 'modetest|bin/' | head
echo "=== nproc ==="
nproc
