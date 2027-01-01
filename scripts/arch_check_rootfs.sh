#!/usr/bin/env bash
set -uo pipefail
R="$HOME/rmx3630-arch/rootfs"
echo "=== rootfs top ==="
ls -la "$R"
echo "=== pacman.conf ==="
cat "$R/etc/pacman.conf" | grep -v '^#' | grep -v '^$'
echo "=== mirrorlist ==="
grep -v '^#' "$R/etc/pacman.d/mirrorlist" | grep -v '^$' | head
echo "=== passwd/group ==="
cat "$R/etc/passwd"
echo "---"
cat "$R/etc/group"
echo "=== pacman version ==="
ls -la "$R/usr/bin/pacman" "$R/usr/bin/zstd" "$R/usr/bin/systemd" 2>&1
echo "=== systemd ==="
ls -la "$R/usr/lib/systemd/systemd" "$R/usr/lib/systemd/systemd-networkd" 2>&1
echo "=== os-release ==="
cat "$R/etc/os-release" 2>/dev/null
echo "=== modules dir ==="
ls "$R/usr/lib/modules" 2>/dev/null
echo "=== fstab ==="
cat "$R/etc/fstab" 2>/dev/null
echo "=== hostname ==="
cat "$R/etc/hostname" 2>/dev/null
echo "=== resolv ==="
ls -la "$R/etc/resolv.conf" 2>/dev/null
echo "=== sizes ==="
du -sh "$R"
