#!/usr/bin/env bash
set -uo pipefail
R="$HOME/rmx3630-arch/rootfs"
ls -la "$R/etc/ld.so.preload" 2>&1
stat "$R/etc/ld.so.preload" 2>&1
echo "=== find unreadable files ==="
find "$R" -xdev \( -type f -o -type l \) ! -readable 2>/dev/null | head -20
echo "=== find files with mode 000 ==="
find "$R" -xdev -type f -perm 000 2>/dev/null | head -20
echo "=== dangling symlinks (sample) ==="
find "$R" -xdev -xtype l 2>/dev/null | head -20
