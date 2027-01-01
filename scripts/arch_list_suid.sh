#!/usr/bin/env bash
set -uo pipefail
R="$HOME/rmx3630-arch/rootfs"
echo "=== setuid files ==="
find "$R" -xdev -type f -perm -4000 -printf '%m %p\n' 2>/dev/null | sed "s|$R||" | sort
echo "=== setgid files ==="
find "$R" -xdev -type f -perm -2000 -printf '%m %p\n' 2>/dev/null | sed "s|$R||" | sort
echo "=== groups tty/utmp/shadow ==="
grep -E '^(tty|utmp|shadow|wheel|video|render|audio|input):' "$R/etc/group"
