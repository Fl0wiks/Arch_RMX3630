#!/usr/bin/env bash
set -uo pipefail
img="$HOME/rmx3630-arch/out/rootfs.img"
R="$HOME/rmx3630-arch/rootfs"
echo "=== host checks ==="
for f in usr/bin/sudo usr/bin/su usr/bin/passwd usr/lib/modules etc/resolv.conf etc/os-release lib64 sbin/rmx3630-systemd-wrapper usr/bin/rmx3630-systemd-wrapper; do
    ls -ld "$R/$f" 2>&1
done
echo "=== host counts ==="
echo -n "usr/bin entries: "; ls -A "$R/usr/bin" | wc -l
echo -n "usr/lib entries: "; ls -A "$R/usr/lib" | wc -l
echo -n "total files: "; find "$R" -xdev 2>/dev/null | wc -l
echo "=== image checks ==="
echo "--- ls /usr/bin | grep -E 'sudo|^su$|passwd|mount'"
debugfs -R 'ls -l /usr/bin' "$img" 2>&1 | grep -E ' (sudo|su|passwd|mount|umount|newgrp|chsh) ' | head
echo "--- ls /usr/lib | head"
debugfs -R 'ls -l /usr/lib' "$img" 2>&1 | head -30
echo "--- ls /usr/lib/modules"
debugfs -R 'ls -l /usr/lib/modules' "$img" 2>&1 | head
echo "--- stat /usr/bin/sudo"
debugfs -R 'stat /usr/bin/sudo' "$img" 2>&1 | head -8
echo "--- stat /etc/os-release"
debugfs -R 'stat /etc/os-release' "$img" 2>&1 | head -8
echo "--- ls /etc | grep -E 'os-release|resolv|localtime'"
debugfs -R 'ls -l /etc' "$img" 2>&1 | grep -E 'os-release|resolv|localtime' | head
echo "--- ls /sbin"
debugfs -R 'ls -l /sbin' "$img" 2>&1 | head
echo "--- ls /usr/bin | wc"
debugfs -R 'ls -l /usr/bin' "$img" 2>&1 | wc -l
echo "--- ls /usr/lib | wc"
debugfs -R 'ls -l /usr/lib' "$img" 2>&1 | wc -l
