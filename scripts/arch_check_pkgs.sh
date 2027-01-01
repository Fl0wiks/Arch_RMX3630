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
echo "=== installed packages ==="
run /usr/bin/pacman -Q
echo "=== base deps ==="
run /usr/bin/pacman -Qi base | grep -E 'Depends|Required'
echo "=== sizes ==="
du -sh "$R/usr/lib/modules" "$R/usr/lib/firmware" 2>/dev/null
echo "=== phosh deps ==="
run /usr/bin/pacman -Si phosh | grep -E '^(Depends|OptDepends|Provides)'
echo "=== phoc deps ==="
run /usr/bin/pacman -Si phoc | grep -E '^(Depends|OptDepends)'
echo "=== phosh-osk-provider ==="
run /usr/bin/pacman -Si phosh-osk-provider 2>&1 | grep -E '^(Repository|Version|Depends)'
echo "=== xdg-desktop-portal-phosh ==="
run /usr/bin/pacman -Si xdg-desktop-portal-phosh 2>&1 | grep -E '^(Repository|Version|Depends)'
echo "=== pulseaudio-alsa ==="
run /usr/bin/pacman -Si pulseaudio-alsa 2>&1 | grep -E '^(Repository|Version|Depends)'
echo "=== alsa-ucm-conf ==="
run /usr/bin/pacman -Si alsa-ucm-conf 2>&1 | grep -E '^(Repository|Version)'
echo "=== kmod ==="
run /usr/bin/pacman -Q kmod 2>&1
