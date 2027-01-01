#!/usr/bin/env bash
set -uo pipefail
R="$HOME/rmx3630-arch/rootfs"
echo "=== who owns etc/ld.so.preload ==="
grep -rl '^etc/ld.so.preload$' "$R/var/lib/pacman/local/"*/files 2>/dev/null | head -5
echo "=== fontconfig conf.default ==="
ls "$R/usr/share/fontconfig/conf.default/" 2>&1 | head -5
echo "=== db.lck ==="
ls -la "$R/var/lib/pacman/db.lck" 2>&1
echo "=== other lock files ==="
find "$R" -xdev -name '*.lck' 2>/dev/null | head -10
echo "=== fix ==="
rm -f "$R/var/lib/pacman/db.lck"
chmod 0644 "$R/etc/ld.so.preload"
ls -la "$R/etc/ld.so.preload"
echo "=== remaining mode 000 ==="
find "$R" -xdev -type f -perm 000 2>/dev/null | head -10
echo "=== done ==="
