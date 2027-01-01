#!/usr/bin/env bash
set -uo pipefail
R="$HOME/rmx3630-arch/rootfs"
echo "=== home/user ==="
ls -la "$R/home/user" 2>&1
echo "=== run/user ==="
ls -la "$R/run/user" 2>&1
echo "=== modes ==="
stat -c '%a %n' "$R/var/lib/private" "$R/var/log/journal" "$R/var/lib/colord" "$R/var/lib/geoclue" "$R/etc/shadow" "$R/etc/gshadow" "$R/etc/sudoers" "$R/etc/ssl/private" "$R/tmp" "$R/var/tmp" "$R/root" "$R/proc" "$R/sys" 2>&1
echo "=== journal/colord/geoclue ==="
ls -la "$R/var/log/journal" "$R/var/lib/colord" "$R/var/lib/geoclue" 2>&1 | head -20
echo "=== host-rootfs ==="
ls -ld "$R/host-rootfs" 2>&1 || true
echo "=== count ==="
find "$R" -xdev 2>/dev/null | wc -l
